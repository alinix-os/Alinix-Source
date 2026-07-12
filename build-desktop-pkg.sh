#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
ASSETS_DIR="$ROOT_DIR/assets"
OUT_DIR="$ROOT_DIR/repo/pool/main/a"
PKG_NAME="alinix-desktop"
VERSION="1.0.1"
# Versão exigida dos demais pacotes Alinix (que ainda estão em 1.0.0).
# Mantida separada de VERSION para que um bump só deste metapacote não force
# uma dependência inexistente (>= 1.0.1) sobre alinix-gnome-extensions & cia.
DEPS_VERSION="1.0.0"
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
Depends: jeffutils (>= 1.0.0), dconf-gsettings-backend, gtk2-engines-pixbuf, libgtk-3-0t64 | libgtk-3-0, libgtk-4-1 | libgtk-4-0
Recommends: alinix-ali (>= $DEPS_VERSION), alinix-apparence (>= $DEPS_VERSION), alinix-jexplorer (>= $DEPS_VERSION), alinix-notex (>= $DEPS_VERSION), alinix-fildem (>= $DEPS_VERSION), papirus-icon-theme, fonts-inter, fonts-jetbrains-mono
Description: Alinix Desktop Environment
  Alinix desktop metapackage with GTK themes, shell theme, icons,
  cursors, wallpapers, fonts, and default system settings for Alinix OS.
EOF

# postinst - configura tudo
cat > "$STAGE/DEBIAN/postinst" << 'POST'
#!/bin/sh
set -e

# Compilar schemas GLib
if command -v glib-compile-schemas >/dev/null 2>&1; then
    for d in /usr/share/glib-2.0/schemas /usr/share/gnome-shell/extensions/*/schemas; do
        [ -d "$d" ] && glib-compile-schemas "$d" 2>/dev/null || true
    done
fi

# Atualizar cache de fontes
if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f 2>/dev/null || true
fi

# Configurar wallpapers
if command -v gsettings >/dev/null 2>&1; then
    # GDM
    if [ -d /var/lib/gdm3 ]; then
        gsettings set org.gnome.desktop.background picture-uri 'file:///usr/share/backgrounds/alinix/Alinix.png' 2>/dev/null || true
    fi
fi

exit 0
POST
chmod 755 "$STAGE/DEBIAN/postinst"

preinst_fixer() {
mkdir -p "$1/usr/share"
}

# ============== WALLPAPERS ==============
echo "  Instalando wallpapers..."
mkdir -p "$STAGE/usr/share/backgrounds/alinix"
if [ -d "$ASSETS_DIR/backgrounds" ]; then
    cp "$ASSETS_DIR/backgrounds"/*.jpg "$STAGE/usr/share/backgrounds/alinix/" 2>/dev/null || true
    cp "$ASSETS_DIR/backgrounds"/*.png "$STAGE/usr/share/backgrounds/alinix/" 2>/dev/null || true
    # XML de wallpapers
    if [ -f "$ASSETS_DIR/backgrounds/alinix-wallpapers.xml" ]; then
        mkdir -p "$STAGE/usr/share/gnome-background-properties"
        cp "$ASSETS_DIR/backgrounds/alinix-wallpapers.xml" \
            "$STAGE/usr/share/gnome-background-properties/"
    fi
fi

# ============== THEMES ==============
echo "  Instalando temas GTK/Shell..."
if [ -d "$ASSETS_DIR/themes" ]; then
    for theme in "$ASSETS_DIR/themes"/*/; do
        name=$(basename "$theme")
        [ "$name" = "*" ] && continue
        mkdir -p "$STAGE/usr/share/themes/$name"
        cp -r "$theme"/* "$STAGE/usr/share/themes/$name/"
    done
fi

# ============== ICONS ==============
echo "  Instalando ícones..."
if [ -d "$ASSETS_DIR/icons" ]; then
    for icon_dir in "$ASSETS_DIR/icons"/*/; do
        name=$(basename "$icon_dir")
        [ "$name" = "*" ] && continue
        # Ignorar Bibata (cursor) - será tratado separadamente
        [[ "$name" == Bibata* ]] && continue
        mkdir -p "$STAGE/usr/share/icons/$name"
        cp -r "$icon_dir"/* "$STAGE/usr/share/icons/$name/"
    done
fi

# ============== CURSORS ==============
echo "  Instalando cursores..."
if [ -d "$ASSETS_DIR/icons/Bibata-Modern-Ice" ]; then
    mkdir -p "$STAGE/usr/share/icons/Bibata-Modern-Ice"
    cp -r "$ASSETS_DIR/icons/Bibata-Modern-Ice"/* "$STAGE/usr/share/icons/Bibata-Modern-Ice/"
    # Criar link default
    mkdir -p "$STAGE/usr/share/icons/default"
    echo "[Icon Theme]" > "$STAGE/usr/share/icons/default/index.theme"
    echo "Inherits=Bibata-Modern-Ice" >> "$STAGE/usr/share/icons/default/index.theme"
fi

# ============== FONTS ==============
echo "  Instalando fontes..."
# Fonte logo
if [ -f "$ASSETS_DIR/AlinixLogo-Regular.otf" ]; then
    mkdir -p "$STAGE/usr/share/fonts/alinix"
    cp "$ASSETS_DIR/AlinixLogo-Regular.otf" "$STAGE/usr/share/fonts/alinix/"
fi

# ============== SCHEMAS ==============
echo "  Instalando schemas..."
mkdir -p "$STAGE/usr/share/glib-2.0/schemas"
# Schema do alinix-desktop
cat > "$STAGE/usr/share/glib-2.0/schemas/org.alinix.desktop.gschema.xml" << 'SCHEMA'
<?xml version="1.0" encoding="UTF-8"?>
<schemalist>
  <schema id="org.alinix.desktop" path="/org/alinix/desktop/">
    <key name="accent-color" type="s">
      <default>'purple'</default>
      <summary>Accent color</summary>
      <description>System accent color</description>
    </key>
    <key name="theme-mode" type="s">
      <default>'dark'</default>
      <summary>Theme mode</summary>
      <description>Dark or light theme mode</description>
    </key>
    <key name="enable-blur" type="b">
      <default>true</default>
      <summary>Enable blur</summary>
      <description>Enable glassmorphism blur effects</description>
    </key>
    <key name="show-dock" type="b">
      <default>true</default>
      <summary>Show dock</summary>
      <description>Show the dock on the desktop</description>
    </key>
  </schema>
</schemalist>
SCHEMA

# ============== GLib configurações padrão ==============
echo "  Instalando configurações GLib..."
mkdir -p "$STAGE/usr/share/glib-2.0/schemas"
cat > "$STAGE/usr/share/glib-2.0/schemas/90_alinix-defaults.gschema.override" << 'OVERRIDE'
[org.gnome.desktop.interface]
gtk-theme='Alinix-Dark'
icon-theme='Papirus-Dark'
cursor-theme='Bibata-Modern-Ice'
font-name='Inter 11'
document-font-name='Inter 11'
monospace-font-name='JetBrains Mono 11'

[org.gnome.desktop.wm.preferences]
theme='Alinix-Dark'
titlebar-font='Inter 11'

[org.gnome.shell]
enabled-extensions=['dash-to-dock@alinix', 'desktop-icons@alinix.com', 'genio-lamp@alinix.com', 'gtk-theme-force@alinix.com', 'menu-global@alinix.osx', 'menu-global-gtk4@alinix.osx', 'notification@alinix', 'panel@alinix', 'spotlight@alinix', 'tiling-assistant@alinix', 'window-switcher@alinix', 'window-top-theme@alinix.com', 'wobbly-windows@alinix']

[org.gnome.desktop.background]
picture-uri='file:///usr/share/backgrounds/alinix/Alinix.png'
picture-uri-dark='file:///usr/share/backgrounds/alinix/Alinix.png'

[org.gnome.desktop.screensaver]
picture-uri='file:///usr/share/backgrounds/alinix/Alinix.png'

[org.gnome.shell.extensions.dash-to-dock]
dock-position='BOTTOM'
dash-max-icon-size=48
intellihide=false

[org.gnome.desktop.peripherals.touchpad]
tap-to-click=true
two-finger-scrolling-enabled=true

[org.gnome.desktop.interface]
show-battery-percentage=true
clock-show-seconds=false
clock-show-weekday=true

[org.gnome.mutter]
center-new-windows=true
edge-tiling=true
dynamic-workspaces=true
workspaces-only-on-primary=true
OVERRIDE

# ============== LOGOS ==============
echo "  Instalando branding..."
if [ -f "$ASSETS_DIR/logo-horizontal.svg" ]; then
    mkdir -p "$STAGE/usr/share/alinix"
    cp "$ASSETS_DIR/logo-horizontal.svg" "$STAGE/usr/share/alinix/"
    cp "$ASSETS_DIR/logo.svg" "$STAGE/usr/share/alinix/" 2>/dev/null || true
    cp "$ASSETS_DIR/logo-colorize.svg" "$STAGE/usr/share/alinix/" 2>/dev/null || true
    cp "$ASSETS_DIR/Alinix-logo.png" "$STAGE/usr/share/alinix/" 2>/dev/null || true
fi

# ============== GERAR .deb ==============
echo ">> Gerando pacote..."
mkdir -p "$OUT_DIR"
fakeroot dpkg-deb --build "$STAGE" "$OUT_DIR/${PKG_NAME}_${VERSION}_all.deb"
echo ">> OK: $OUT_DIR/${PKG_NAME}_${VERSION}_all.deb"
