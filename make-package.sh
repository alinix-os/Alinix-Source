#!/usr/bin/env bash
# ==============================================================================
#  Alinix — Unified Packaging and Repository System
# ==============================================================================
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
PACKAGES_DIR="$ROOT_DIR/packages"
DIST_DIR="$ROOT_DIR/dist"
REPO_DIR="$ROOT_DIR/repo"

RED='\033[1;31m'; GREEN='\033[1;32m'; YELLOW='\033[1;33m'
BLUE='\033[1;34m'; NC='\033[0m'

log_info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
log_ok()    { echo -e "${GREEN}[OK]${NC} $1"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_err()   { echo -e "${RED}[ERR]${NC} $1"; }

# Setup reprepro repository configuration
init_repo() {
    log_info "Initializing reprepro repository configuration..."
    mkdir -p "$REPO_DIR/conf" "$REPO_DIR/db" "$REPO_DIR/pool/main/a"
    
    cat > "$REPO_DIR/conf/distributions" << 'DIST'
Origin: Alinix
Label: Alinix
Suite: stable
Codename: alinix
Version: 1.0
Architectures: amd64 source
Components: main
Description: Repositório oficial do Alinix OS
DIST

    cat > "$REPO_DIR/conf/options" << OPT
basedir $REPO_DIR
OPT
}

# Helper to read from meta.json
read_meta() {
    local pkg_dir="$1"
    local key="$2"
    python3 -c "
import json, sys
try:
    with open('$pkg_dir/meta.json') as f:
        print(json.load(f).get('$key', ''))
except Exception as e:
    print('', file=sys.stderr)
"
}

# Build a single package
build_package() {
    local pkg_name="$1"
    local pkg_dir="$PACKAGES_DIR/$pkg_name"
    
    if [ ! -d "$pkg_dir" ]; then
        log_err "Package directory does not exist: $pkg_dir"
        return 1
    fi
    
    if [ ! -f "$pkg_dir/meta.json" ]; then
        log_err "meta.json not found in $pkg_dir"
        return 1
    fi
    
    local version=$(read_meta "$pkg_dir" "version")
    local arch=$(read_meta "$pkg_dir" "architecture")
    local desc=$(read_meta "$pkg_dir" "description")
    local depends=$(read_meta "$pkg_dir" "depends")
    local recommends=$(read_meta "$pkg_dir" "recommends")
    local section=$(read_meta "$pkg_dir" "section")
    local priority=$(read_meta "$pkg_dir" "priority")
    local maintainer=$(read_meta "$pkg_dir" "maintainer")
    
    # Defaults
    version="${version:-1.0.0}"
    arch="${arch:-all}"
    desc="${desc:-Alinix Package}"
    section="${section:-utils}"
    priority="${priority:-optional}"
    maintainer="${maintainer:-Alinix OS <dev@alinix.io>}"
    
    log_info "--------------------------------------------------"
    log_info "Building package: $pkg_name (v$version, $arch)"
    log_info "--------------------------------------------------"
    
    # Stage directory
    local stage_dir=$(mktemp -d -t alinix-stage-XXXXXX)
    # We clean up on shell exit
    
    # Create DEBIAN/control
    mkdir -p "$stage_dir/DEBIAN"
    cat > "$stage_dir/DEBIAN/control" << EOF
Package: $pkg_name
Version: $version
Section: $section
Priority: $priority
Architecture: $arch
Maintainer: $maintainer
Description: $desc
EOF

    if [ -n "$depends" ]; then
        echo "Depends: $depends" >> "$stage_dir/DEBIAN/control"
    fi
    if [ -n "$recommends" ]; then
        echo "Recommends: $recommends" >> "$stage_dir/DEBIAN/control"
    fi

    # Copy maintainer scripts (postinst, prerm, etc) if they exist
    if [ -d "$pkg_dir/DEBIAN" ]; then
        for script in "$pkg_dir/DEBIAN"/*; do
            if [ -f "$script" ]; then
                local bname=$(basename "$script")
                cp "$script" "$stage_dir/DEBIAN/$bname"
                chmod 755 "$stage_dir/DEBIAN/$bname"
            fi
        done
    fi
    
    # Run package install.sh
    if [ -f "$pkg_dir/install.sh" ]; then
        log_info "Running installer for $pkg_name..."
        (cd "$pkg_dir" && bash install.sh "$stage_dir")
    else
        log_warn "install.sh not found for $pkg_name, staging files manually..."
        # If no install.sh, copy everything under src/ if it exists
        if [ -d "$pkg_dir/src" ]; then
            cp -r "$pkg_dir/src"/* "$stage_dir/"
        fi
    fi
    
    # Build the .deb
    mkdir -p "$DIST_DIR"
    local deb_file="$DIST_DIR/${pkg_name}_${version}_${arch}.deb"
    
    log_info "Compiling .deb package..."
    fakeroot dpkg-deb --build "$stage_dir" "$deb_file" > /dev/null
    
    log_ok "Successfully built: $(basename "$deb_file") ($(du -h "$deb_file" | cut -f1))"
    
    # Register package in reprepro
    log_info "Publishing to repository..."
    cd "$REPO_DIR"
    
    # Remove older version if present to avoid conflicts
    reprepro -b "$REPO_DIR" remove alinix "$pkg_name" 2>/dev/null || true
    
    # Include the new deb package
    reprepro -b "$REPO_DIR" --ignore=undefinedtarget includedeb alinix "$deb_file" 2>&1
    
    log_ok "Package $pkg_name registered in reprepro."
    
    # Clean up stage_dir
    rm -rf "$stage_dir"
}

# Ensure repository exists
init_repo

# Main CLI parsing
ACTION="${1:-all}"

if [ "$ACTION" = "all" ] || [ "$ACTION" = "package" ]; then
    log_info "Building all packages..."
    # Clear dist folder
    rm -rf "$DIST_DIR" && mkdir -p "$DIST_DIR"
    
    # Order packages to ensure dependency ordering
    PACKAGES=(
        "alinix-backgrounds"
        "alinix-grub-theme"
        "alinix-plymouth"
        "alinix-sddm-theme"
        "alinix-ali"
        "alinix-apparence"
        "alinix-fildem"
        "alinix-jandroid"
        "alinix-jexplorer"
        "alinix-jinstaller"
        "alinix-jwin"
        "alinix-notex"
        "alinix-zip"
        "jeffutils"
        "alinix-desktop"
    )
    
    for pkg in "${PACKAGES[@]}"; do
        if [ -d "$PACKAGES_DIR/$pkg" ]; then
            build_package "$pkg"
        else
            log_warn "Configured package directory not found: $pkg"
        fi
    done
    
    log_ok "All packages processed."
else
    # Build single package
    build_package "$ACTION"
fi

# Print repository summary
log_info "=================================================="
log_info "Debian Repository status:"
log_info "=================================================="
find "$REPO_DIR/pool" -type f -name "*.deb" -exec ls -lh {} \; || true
log_ok "Repository check complete."
