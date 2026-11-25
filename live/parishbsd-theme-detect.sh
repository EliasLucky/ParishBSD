#!/bin/sh
# parishbsd-theme-detect.sh  configure KDE Plasma 6 desktop & SDDM wallpapers
# from parishbsd-backgrounds (midnight-palm for desktop, data_stream_blue for SDDM).
set -eu

ROOT="/"
if [ "${1:-}" = "--root" ]; then
    ROOT="${2:-/}"
fi
[ "$ROOT" != "/" ] && ROOT="${ROOT%/}"

BG_DIR="${ROOT%/}/usr/local/share/backgrounds/parishbsd"
PLASMA_JS="${ROOT%/}/usr/local/share/plasma/shells/org.kde.plasma.desktop/contents/updates/00-parishbsd-wallpaper.js"
SDDM_USER_CONF="${ROOT%/}/usr/local/share/sddm/themes/breeze/theme.conf.user"

pick_wallpaper() {
    _stem="$1"
    for _ext in png jpg jpeg webp; do
        if [ -f "$BG_DIR/${_stem}.${_ext}" ]; then
            printf '/usr/local/share/backgrounds/parishbsd/%s.%s' "$_stem" "$_ext"
            return 0
        fi
    done
    # Fallback to first image in BG_DIR if exact filename differs
    for _any in "$BG_DIR"/*.png "$BG_DIR"/*.jpg "$BG_DIR"/*.jpeg; do
        [ -f "$_any" ] || continue
        printf '/usr/local/share/backgrounds/parishbsd/%s' "$(basename "$_any")"
        return 0
    done
    return 1
}

DESKTOP_WP=$(pick_wallpaper "midnight-palm" || true)
LOGIN_WP=$(pick_wallpaper "data_stream_blue" || true)

if [ -n "$DESKTOP_WP" ]; then
    mkdir -p "$(dirname "$PLASMA_JS")"
    cat > "$PLASMA_JS" <<EOF
// Sets ParishBSD default Plasma 6 desktop wallpaper for new user sessions.
var wallpaperPath = "${DESKTOP_WP}";
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file://" + wallpaperPath);
}
EOF
fi

if [ -n "$LOGIN_WP" ]; then
    mkdir -p "$(dirname "$SDDM_USER_CONF")"
    cat > "$SDDM_USER_CONF" <<EOF
[General]
type=image
background=${LOGIN_WP}
EOF
fi

echo "theme-detect: plasma=${DESKTOP_WP:-default} sddm=${LOGIN_WP:-default}"
