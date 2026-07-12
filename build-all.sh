#!/usr/bin/env bash
# ==============================================================================
#  Alinix — Build All Packages & Repository
# ==============================================================================
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
RED='\033[1;31m'; GREEN='\033[1;32m'; YELLOW='\033[1;33m'
BLUE='\033[1;34m'; NC='\033[0m'

log_info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
log_ok()    { echo -e "${GREEN}[OK]${NC} $1"; }
log_err()   { echo -e "${RED}[ERR]${NC} $1"; }

# Limpar artefatos anteriores
rm -rf "$ROOT_DIR/repo/pool" "$ROOT_DIR/repo/dists" "$ROOT_DIR/repo/db"
mkdir -p "$ROOT_DIR/repo/pool/main/a"

# ==============================================================================
# 1. Rebuild app .debs
# ==============================================================================
log_info "=== Rebuild app packages ==="
cd "$ROOT_DIR/apps"
bash made-pkg.sh --deb 2>&1 | grep -E "(OK|ERR|Falha)"

# Copiar para o repositório
log_info "Copiando app packages para repo/pool/..."
cp "$ROOT_DIR/apps/dist/alinix-ali_"*.deb "$ROOT_DIR/repo/pool/main/a/"
cp "$ROOT_DIR/apps/dist/alinix-apparence_"*.deb "$ROOT_DIR/repo/pool/main/a/"
cp "$ROOT_DIR/apps/dist/alinix-fildem_"*.deb "$ROOT_DIR/repo/pool/main/a/"
cp "$ROOT_DIR/apps/dist/alinix-jandroid_"*.deb "$ROOT_DIR/repo/pool/main/a/"
cp "$ROOT_DIR/apps/dist/alinix-jexplorer_"*.deb "$ROOT_DIR/repo/pool/main/a/"
cp "$ROOT_DIR/apps/dist/alinix-jinstaller_"*.deb "$ROOT_DIR/repo/pool/main/a/"
cp "$ROOT_DIR/apps/dist/alinix-jwin_"*.deb "$ROOT_DIR/repo/pool/main/a/"
cp "$ROOT_DIR/apps/dist/alinix-notex_"*.deb "$ROOT_DIR/repo/pool/main/a/"
cp "$ROOT_DIR/apps/dist/alinix-zip_"*.deb "$ROOT_DIR/repo/pool/main/a/"

# ==============================================================================
# 2. Build JeffUtils .deb (repackage from existing binary)
# ==============================================================================
log_info "=== Build jeffutils .deb ==="
JDIST="$ROOT_DIR/JUtils/dist"
rm -rf /tmp/jeffutils-stage
mkdir -p /tmp/jeffutils-stage/DEBIAN
dpkg-deb -x "$JDIST/jeffutils_0.1.0_amd64.deb" /tmp/jeffutils-stage 2>/dev/null

cat > /tmp/jeffutils-stage/DEBIAN/control << 'CTRL'
Package: jeffutils
Version: 1.0.0
Section: utils
Priority: optional
Architecture: amd64
Maintainer: Alinix OS <dev@alinix.io>
Installed-Size: 32320
Description: JeffUtils - suite of command-line utilities for Alinix OS
 Includes the jsh shell, JSH Mono font, and system tools.
Homepage: https://github.com/jefferson-it/jeffutils
CTRL

cat > /tmp/jeffutils-stage/DEBIAN/postinst << 'POST'
#!/usr/bin/env bash
set -e
if command -v fc-cache >/dev/null 2>&1; then
  fc-cache -f /usr/share/fonts/jsh-mono >/dev/null 2>&1 || true
fi
echo "jeffutils 1.0.0 installed."
POST
chmod 755 /tmp/jeffutils-stage/DEBIAN/postinst
rm -f /tmp/jeffutils-stage/DEBIAN/md5sums
dpkg-deb --build /tmp/jeffutils-stage "$ROOT_DIR/repo/pool/main/a/jeffutils_1.0.0_amd64.deb"
rm -rf /tmp/jeffutils-stage
log_ok "jeffutils_1.0.0_amd64.deb"

# ==============================================================================
# 3. Build alinix-gnome-extensions
# ==============================================================================
log_info "=== Build alinix-gnome-extensions .deb ==="
bash "$ROOT_DIR/build-extensions-pkg.sh" 2>&1 | grep -E "(OK|ERR)"

# ==============================================================================
# 4. Build alinix-desktop
# ==============================================================================
log_info "=== Build alinix-desktop .deb ==="
bash "$ROOT_DIR/build-desktop-pkg.sh" 2>&1 | grep -E "(OK|ERR)"

# ==============================================================================
# 5. Setup reprepro repository
# ==============================================================================
log_info "=== Setting up reprepro repository ==="
bash "$ROOT_DIR/build-repo.sh"

log_ok "=== Build complete! ==="
log_info "Packages in: $ROOT_DIR/repo/pool/main/"
echo ""
find "$ROOT_DIR/repo/pool/main/" -name "*.deb" -exec ls -lh {} \;
