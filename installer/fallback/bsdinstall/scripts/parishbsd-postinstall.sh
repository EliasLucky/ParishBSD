#!/bin/sh
# parishbsd-postinstall.sh  runs inside the target chroot during install.
# Shared by Calamares (shellprocess.conf) and parishbsd-tui-install / bsdinstall.
set -eu
PATH=/sbin:/bin:/usr/sbin:/usr/bin:/usr/local/sbin:/usr/local/bin
export PATH

# ---- enforce ZFS root filesystem ------------------------------------------
_rootfs=$(df -T / 2>/dev/null | awk 'NR==2 {print $2}')
if [ "$_rootfs" != "zfs" ]; then
    cat >&2 <<EOF
ERROR: ParishBSD requires the ZFS filesystem on the root partition.
Detected root filesystem: ${_rootfs:-unknown}
UFS and other non-ZFS filesystems cannot host isolated ZFS compartments or
encrypted vaults. Please re-run installation using Guided Auto-ZFS or a ZFS
root dataset layout.
EOF
    exit 1
fi

# ---- replace ISO bootloader config with installed system loader.conf ------
_splash_lines=""
if [ -f /boot/images/parishbsd-logo.png ]; then
    _splash_lines='splash="/boot/images/parishbsd-logo.png"
shutdown_splash="/boot/images/parishbsd-logo.png"
'
fi
cat > /boot/loader.conf <<EOF
# ParishBSD installed host bootloader configuration.
zfs_load="YES"
cryptodev_load="YES"
if_bridge_load="YES"
if_epair_load="YES"
pf_load="YES"
autoboot_delay="3"
beastie_disable="YES"
${_splash_lines}
EOF
chmod 0644 /boot/loader.conf

# ---- remove any live-ISO-only artifacts from installed system -------------
if pw usershow live >/dev/null 2>&1; then
    pw userdel live -r 2>/dev/null || true
fi
rm -rf \
    /init \
    /etc/rc.livecd \
    /boot/mfsroot.gz \
    /usr/local/etc/calamares \
    /usr/local/etc/installerconfig \
    /usr/local/etc/sddm.conf.d/live-autologin.conf \
    /usr/local/etc/sudoers.d/live \
    /usr/local/etc/xdg/autostart/parishbsd-installer.desktop \
    /usr/local/share/applications/parishbsd-install-fallback.desktop \
    /usr/local/sbin/parishbsd-tui-install

# ---- core ParishBSD & host services ---------------------------------------
sysrc zfs_enable=YES
sysrc jail_enable=YES
sysrc gateway_enable=YES
sysrc 'cloned_interfaces+=bridge0'
sysrc 'ifconfig_bridge0=inet 10.0.0.1/24 up'
sysrc parishbsd_network_enable=YES
sysrc 'parishnet_ignore_interfaces=epair* bridge* pflog* pfsync* lo* enc* tun* tap* wg* ng* gre* gif* vxlan*'
sysrc parish_compartments_enable=YES
sysrc parishbsd_upgrade_finish_enable=YES
sysrc parishbsd_firstboot_enable=YES
sysrc dbus_enable=YES
sysrc pf_enable=YES
sysrc pflog_enable=YES
sysrc devfs_enable=YES

# Ensure host mount and policy directories exist cleanly
mkdir -p /usr/local/jails/templates \
         /usr/local/jails/app \
         /usr/local/jails/vault \
         /usr/local/jails/containers \
         /var/db/parishbsd/net \
         /var/db/parishbsd/net-links \
         /var/log/parishbsd \
         /var/cache/parishbsd
chown root:wheel /usr/local/jails 2>/dev/null || true

# Ensure ZFS datasets exist if pool zroot is mounted
if command -v zfs >/dev/null 2>&1 && zfs list -H -o name zroot >/dev/null 2>&1; then
    zfs list -H -o name zroot/jails >/dev/null 2>&1 || zfs create -o mountpoint=/usr/local/jails zroot/jails || true
    zfs list -H -o name zroot/jails/templates >/dev/null 2>&1 || zfs create zroot/jails/templates || true
    zfs list -H -o name zroot/jails/app >/dev/null 2>&1 || zfs create zroot/jails/app || true
    zfs list -H -o name zroot/jails/vault >/dev/null 2>&1 || zfs create zroot/jails/vault || true
    zfs list -H -o name zroot/jails/containers >/dev/null 2>&1 || zfs create zroot/jails/containers || true
    zfs list -H -o name zroot/vault-data >/dev/null 2>&1 || zfs create -o mountpoint=/var/db/parishbsd/vault-data zroot/vault-data || true
fi

# Mark first boot so parishbsd_firstboot builds compartment templates safely
touch /var/db/parishbsd/firstboot-pending

# ---- Desktop Environment selection parity (Calamares & bsdinstall TUI) -----
PROFILE_DIR="/usr/local/share/parishbsd/de-profiles"
STATE_FILE="/var/db/parishbsd/selected-de"
SELECTED_DE=""

if [ -f "$STATE_FILE" ]; then
    SELECTED_DE=$(tr -d '[:space:]' < "$STATE_FILE" 2>/dev/null || true)
fi

choose_de_tui() {
    _dlg=""
    if command -v bsddialog >/dev/null 2>&1; then
        _dlg="bsddialog"
    elif command -v dialog >/dev/null 2>&1; then
        _dlg="dialog"
    else
        return 1
    fi

    _items_desc=""
    _default_id="kde-plasma6"

    for _pf in "$PROFILE_DIR"/*.profile; do
        [ -f "$_pf" ] || continue
        DE_ID=""
        DE_NAME=""
        DE_DEFAULT="no"
        DE_DESCRIPTION=""
        DE_MIN_SPECS=""
        # shellcheck disable=SC1090
        . "$_pf"
        [ -n "$DE_ID" ] || continue
        [ "$DE_DEFAULT" = "yes" ] && _default_id="$DE_ID"
        _items_desc="${_items_desc}
- ${DE_NAME}:
  ${DE_DESCRIPTION}
  ${DE_MIN_SPECS}
"
    done

    _prompt="Choose how you want to use this ParishBSD system:
${_items_desc}
Select an option below:"

    set --
    for _pf in "$PROFILE_DIR"/*.profile; do
        [ -f "$_pf" ] || continue
        DE_ID=""
        DE_NAME=""
        DE_DEFAULT="no"
        # shellcheck disable=SC1090
        . "$_pf"
        [ -n "$DE_ID" ] || continue
        _status="off"
        [ "$DE_ID" = "$_default_id" ] && _status="on"
        set -- "$@" "$DE_ID" "$DE_NAME" "$_status"
    done

    [ "$#" -gt 0 ] || return 1

    _choice=$("$_dlg" --title "ParishBSD Desktop Environment" \
        --radiolist "$_prompt" 22 76 6 "$@" 3>&1 1>&2 2>&3 || true)
    if [ -n "$_choice" ]; then
        SELECTED_DE="$_choice"
        return 0
    fi
    return 1
}

if [ -z "$SELECTED_DE" ]; then
    if [ -t 0 ] && [ -t 1 ] && [ -d "$PROFILE_DIR" ]; then
        choose_de_tui || true
    fi
fi
[ -z "$SELECTED_DE" ] && SELECTED_DE="kde-plasma6"

if [ -x /usr/local/bin/parishbsd-apply-de ]; then
    /usr/local/bin/parishbsd-apply-de --root / --profile "$SELECTED_DE" || \
        echo "parishbsd-postinstall: failed applying DE profile '$SELECTED_DE'" >&2
else
    sysrc sddm_enable=YES
fi

echo "ParishBSD post-install complete (desktop profile: $SELECTED_DE)."