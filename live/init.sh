#!/bin/sh
# init.sh  mfsroot init. Mounts the uzip root read-only at /ro-root and /,
# mounts writable tmpfs overlays without touching read-only media,
# creates the live user, and hands off to /etc/rc.livecd.
set -eu

PATH=/rescue:/sbin:/bin:/usr/sbin:/usr/bin
export PATH

msg() { echo "[parishbsd-init] $*"; }
die() { msg "FATAL: $*"; exec /bin/sh; }

kldload geom_uzip 2>/dev/null || true
kldload tmpfs     2>/dev/null || true

UZIP=""
for _candidate in /cdrom/uzip/root.uzip /uzip/root.uzip; do
    [ -f "$_candidate" ] && UZIP="$_candidate" && break
done
[ -n "$UZIP" ] || die "root.uzip not found"

MD=$(mdconfig -a -t vnode -f "$UZIP") || die "mdconfig failed"

# Two read-only mounts of the same image:
#   /         with writable tmpfs overlays below, this is the running live OS
#   /ro-root  pristine read-only source unpacked to disk by the installers
mkdir -p /ro-root
mount -t cd9660 -o ro "/dev/$MD" /ro-root || die "mount /ro-root failed"
mount -t cd9660 -o ro "/dev/$MD" /        || die "mount / failed"

# Writable tmpfs overlays (all seeded directly from /ro-root).
mount -t tmpfs tmpfs /tmp            || die "tmpfs /tmp failed"
mount -t tmpfs tmpfs /var            || die "tmpfs /var failed"
mount -t tmpfs tmpfs /root           || die "tmpfs /root failed"
mount -t tmpfs tmpfs /home           || die "tmpfs /home failed"
mount -t tmpfs tmpfs /etc            || die "tmpfs /etc failed"
mount -t tmpfs tmpfs /usr/local/etc  || die "tmpfs /usr/local/etc failed"

mkdir -p /var/run /var/tmp /var/log /var/db/parishbsd /var/empty
cp -Rp /ro-root/etc/. /etc/ 2>/dev/null || true
cp -Rp /ro-root/usr/local/etc/. /usr/local/etc/ 2>/dev/null || true
cp -Rp /ro-root/var/db/. /var/db/ 2>/dev/null || true

# Live user for Plasma 6 SDDM autologin.
if ! pw usershow live >/dev/null 2>&1; then
    pw useradd live -u 1000 -c "Live User" -d /home/live -s /bin/sh -m
    pw groupmod video -m live 2>/dev/null || true
    pw groupmod wheel -m live 2>/dev/null || true
    echo "live:live" | pw usermod live -h 0 2>/dev/null || true
fi

msg "starting live environment"
exec /etc/rc.livecd
