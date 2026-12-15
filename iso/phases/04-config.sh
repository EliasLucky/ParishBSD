#!/bin/sh
# 04-config.sh - apply the overlay, KDE Plasma 6 hardening, Calamares +
# bsdinstall dual-installer parity, and first-boot initialization files.
set -eu
. "$REPO/scripts/lib.sh"
require_root

# ---- overlay files (preserving executable scripts/rc.d/sbin modes) ------
_overlay="$REPO/iso/overlay"
if [ -d "$_overlay" ]; then
    ( cd "$_overlay" && find . -type f -print ) | while IFS= read -r _rel; do
        _clean_rel="${_rel#./}"
        _src="$_overlay/$_clean_rel"
        _dst="$ROOT/$_clean_rel"
        mkdir -p "$(dirname "$_dst")"
        _mode=0644
        case "$_clean_rel" in
            usr/local/bin/*|usr/local/sbin/*|usr/local/etc/rc.d/*|usr/local/libexec/*)
                _mode=0755
                ;;
            *)
                [ -x "$_src" ] && _mode=0755
                ;;
        esac
        atomic_install "$_src" "$_dst" "$_mode"
    done
fi

# ---- OS branding (/etc/os-release and /etc/parishbsd-release) -----------
_parish_ver="${VERSION:-15.1.0}"
_freebsd_ver="${FREEBSD_VERSION:-15.1-RELEASE}"
mkdir -p "$ROOT/etc"

if [ ! -f "$ROOT/etc/os-release" ] || ! grep -q '^ID=parishbsd$' "$ROOT/etc/os-release" 2>/dev/null; then
    _osr_tmp="$ROOT/etc/.os-release.tmp.$$"
    cat > "$_osr_tmp" <<EOF
NAME="ParishBSD"
VERSION="${_parish_ver}"
ID=parishbsd
ID_LIKE=freebsd
VERSION_ID="${_parish_ver}"
PRETTY_NAME="ParishBSD ${_parish_ver} (FreeBSD ${_freebsd_ver})"
HOME_URL="https://eliaslucky.codeberg.page/"
EOF
    chmod 0644 "$_osr_tmp"
    mv -f "$_osr_tmp" "$ROOT/etc/os-release"
fi

if [ ! -f "$ROOT/etc/parishbsd-release" ]; then
    _pr_tmp="$ROOT/etc/.parishbsd-release.tmp.$$"
    cat > "$_pr_tmp" <<EOF
PARISHBSD_VERSION="${_parish_ver}"
FREEBSD_BASE_VERSION="${_freebsd_ver}"
EOF
    chmod 0644 "$_pr_tmp"
    mv -f "$_pr_tmp" "$ROOT/etc/parishbsd-release"
fi

# ---- assert OS branding is present -------------------------------------
[ -f "$ROOT/etc/os-release" ] || \
    die "/etc/os-release missing; branding generation failed"
grep -q '^ID=parishbsd$' "$ROOT/etc/os-release" || \
    die "/etc/os-release does not identify as parishbsd"
[ -f "$ROOT/etc/parishbsd-release" ] || \
    die "/etc/parishbsd-release missing"

# ---- Calamares (primary installer) -------------------------------------
_cal="$REPO/installer/calamares"
if [ -d "$_cal" ]; then
    mkdir -p "$ROOT/usr/local/etc/calamares/modules"
    mkdir -p "$ROOT/usr/local/share/calamares/branding/parishbsd"

    atomic_install "$_cal/settings.conf" \
        "$ROOT/usr/local/etc/calamares/settings.conf" 0644

    for _mod in "$_cal"/modules/*.conf; do
        [ -f "$_mod" ] || continue
        atomic_install "$_mod" \
            "$ROOT/usr/local/etc/calamares/modules/$(basename "$_mod")" 0644
    done

    for _f in "$_cal"/branding/parishbsd/branding.desc \
              "$_cal"/branding/parishbsd/logo.png \
              "$_cal"/branding/parishbsd/wallpaper.png; do
        [ -f "$_f" ] || continue
        atomic_install "$_f" \
            "$ROOT/usr/local/share/calamares/branding/parishbsd/$(basename "$_f")" 0644
    done

    _qss_out="$ROOT/usr/local/share/calamares/branding/parishbsd/stylesheet.qss"
    _template="$REPO/installer/calamares/branding/parishbsd/stylesheet.qss.in"

    if [ -f "$_template" ]; then
        log "generating Calamares Cobalt QSS"
        python3 "$REPO/scripts/generate-calamares-qss.py" \
            --template "$_template" \
            --output "$_qss_out" \
            --runtime-prefix /usr/local || \
            die "QSS generation failed"
        _size=$(wc -c < "$_qss_out" | tr -d ' ')
        [ "$_size" -gt 200 ] || die "generated QSS is too small ($_size bytes)"
    fi
fi

# ---- bsdinstall + parishbsd-tui-install (fallback TUI) -----------------
_fb="$REPO/installer/fallback/bsdinstall"
if [ -d "$_fb" ]; then
    mkdir -p "$ROOT/usr/local/etc/scripts"
    atomic_install "$_fb/installerconfig" \
        "$ROOT/usr/local/etc/installerconfig" 0644
    if [ -d "$_fb/scripts" ]; then
        for _f in "$_fb"/scripts/*; do
            [ -f "$_f" ] || continue
            atomic_install "$_f" \
                "$ROOT/usr/local/etc/scripts/$(basename "$_f")" 0755
        done
    fi
fi

mkdir -p "$ROOT/usr/local/sbin" "$ROOT/usr/local/bin"
if [ -f "$REPO/live/parishbsd-tui-install" ]; then
    atomic_install "$REPO/live/parishbsd-tui-install" \
        "$ROOT/usr/local/sbin/parishbsd-tui-install" 0755
fi

# ---- KDE Plasma 6 + SDDM wallpaper & theme setup -----------------------
atomic_install "$REPO/live/parishbsd-theme-detect.sh" \
    "$ROOT/usr/local/bin/parishbsd-theme-detect" 0755

if [ -x "$ROOT/usr/local/bin/parishbsd-theme-detect" ]; then
    chroot_run /usr/local/bin/parishbsd-theme-detect --root / || true
fi

# ---- live launchers ----------------------------------------------------
for _d in \
    "$REPO/live/parishbsd-installer.desktop:/usr/local/etc/xdg/autostart" \
    "$REPO/live/parishbsd-install-fallback.desktop:/usr/local/share/applications"
do
    _src=${_d%:*}; _dst=${_d#*:}
    [ -f "$_src" ] || continue
    mkdir -p "$ROOT$_dst"
    atomic_install "$_src" "$ROOT$_dst/$(basename "$_src")" 0644
done

# ---- live init and rc --------------------------------------------------
atomic_install "$REPO/live/init.sh"    "$ROOT/init"           0755
atomic_install "$REPO/live/livecd-rc"  "$ROOT/etc/rc.livecd"  0755

log "configuration applied"