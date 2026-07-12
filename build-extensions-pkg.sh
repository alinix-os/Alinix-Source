#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
EXT_DIR="$ROOT_DIR/gnome-extensions"
OUT_DIR="$ROOT_DIR/repo/pool/main/a"
PKG_NAME="alinix-gnome-extensions"
VERSION="1.0.0"
MAINTAINER="Alinix OS <dev@alinix.io>"

STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT

echo ">> Criando pacote $PKG_NAME..."

# Control file
mkdir -p "$STAGE/DEBIAN"
cat > "$STAGE/DEBIAN/control" << EOF
Package: $PKG_NAME
Version: $VERSION
Section: gnome
Priority: optional
Architecture: all
Maintainer: $MAINTAINER
Depends: gnome-shell (>= 45), dconf-gsettings-backend
Description: Alinix GNOME Shell Extensions
 Collection of official Alinix GNOME Shell extensions:
  - Dash to Dock, Desktop Icons, Genie Lamp, Global Menu,
    Notifications, Panel, Spotlight, Tiling Assistant,
    Window Switcher, Window Top Theme, Wobbly Windows,
    GTK Theme Force, Global Menu GTK4
EOF

# postinst - compila schemas e habilita extensões
cat > "$STAGE/DEBIAN/postinst" << 'POST'
#!/bin/sh
set -e

# Compilar schemas GLib
if command -v glib-compile-schemas >/dev/null 2>&1; then
    for d in /usr/share/gnome-shell/extensions/*/schemas; do
        [ -d "$d" ] && glib-compile-schemas "$d" 2>/dev/null || true
    done
fi

# Habilitar extensões via gnome-extensions (user atual)
if command -v gnome-extensions >/dev/null 2>&1; then
    for ext in /usr/share/gnome-shell/extensions/*; do
        [ -d "$ext" ] && gnome-extensions enable "$(basename "$ext")" 2>/dev/null || true
    done
fi

# Migrate dconf para novos schemas
if command -v dconf >/dev/null 2>&1; then
    dconf update 2>/dev/null || true
fi

exit 0
POST
chmod 755 "$STAGE/DEBIAN/postinst"

# Instalar cada extensão no local system
INSTALL_COUNT=0
for ext_dir in "$EXT_DIR"/*/; do
    name=$(basename "$ext_dir")

    # Pular o diretório appearance/ (não é extensão)
    [ "$name" = "appearance" ] && continue

    echo "  Empacotando: $name"

    # Detectar se metadata.json está em subdiretório UUID
    if ls "$ext_dir"/*/metadata.json >/dev/null 2>&1; then
        for sub in "$ext_dir"/*/; do
            [ -f "$sub/metadata.json" ] || continue
            uuid=$(basename "$sub")
            target="$STAGE/usr/share/gnome-shell/extensions/$uuid"
            mkdir -p "$target"
            cp -r "$sub"/* "$target/"
            INSTALL_COUNT=$((INSTALL_COUNT + 1))
        done
    elif [ -f "$ext_dir/metadata.json" ]; then
        uuid=$(grep -m1 '"uuid"' "$ext_dir/metadata.json" | sed 's/.*"uuid"[[:space:]]*:[[:space:]]*"\(.*\)".*/\1/')
        target="$STAGE/usr/share/gnome-shell/extensions/$uuid"
        mkdir -p "$target"
        cp -r "$ext_dir"/* "$target/"
        INSTALL_COUNT=$((INSTALL_COUNT + 1))
    else
        echo "  Aviso: $name não contém metadata.json"
    fi
done

echo ">> $INSTALL_COUNT extensões empacotadas"

# Gerar .deb
mkdir -p "$OUT_DIR"
fakeroot dpkg-deb --build "$STAGE" "$OUT_DIR/${PKG_NAME}_${VERSION}_all.deb"
echo ">> OK: $OUT_DIR/${PKG_NAME}_${VERSION}_all.deb"
