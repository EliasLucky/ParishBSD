#!/bin/sh
# 07-ramdisk.sh  build the mfsroot that mounts the uzip root and
# starts the live environment or the installer.
set -eu
. "$REPO/scripts/lib.sh"
require_root

_rd="$BUILD_DIR/mfsroot"
rm -rf "$_rd"
mkdir -p "$_rd/rescue" "$_rd/sbin" "$_rd/bin" "$_rd/etc" "$_rd/uzip" \
         "$_rd/dev" "$_rd/ro-root" "$_rd/tmp" "$_rd/var" "$_rd/root" "$_rd/home" \
         "$_rd/usr/local/etc"

# The init script is the only thing that must run before the uzip mounts.
atomic_install "$REPO/live/init.sh" "$_rd/init" 0755

# Use FreeBSD's statically linked crunched /rescue binary from $ROOT (or host)
# so mfsroot tools execute cleanly without needing /libexec/ld-elf.so.1.
_rescue_src=""
if [ -x "$ROOT/rescue/rescue" ]; then
    _rescue_src="$ROOT/rescue/rescue"
elif [ -x /rescue/rescue ]; then
    _rescue_src="/rescue/rescue"
fi

if [ -n "$_rescue_src" ]; then
    cp -p "$_rescue_src" "$_rd/rescue/rescue"
    chmod 0555 "$_rd/rescue/rescue"
    for _cmd in sh mkdir cp rm chmod chown sleep echo cat ln test '['; do
        ln -f "$_rd/rescue/rescue" "$_rd/bin/$_cmd"
        ln -f "$_rd/rescue/rescue" "$_rd/rescue/$_cmd"
    done
    for _cmd in mount mount_cd9660 umount mdconfig kldload pw; do
        ln -f "$_rd/rescue/rescue" "$_rd/sbin/$_cmd"
        ln -f "$_rd/rescue/rescue" "$_rd/rescue/$_cmd"
    done
else
    warn "ramdisk: /rescue/rescue not found; falling back to host binaries"
    for _bin in sh mkdir cp rm chmod chown sleep echo cat ln test \
                mount mount_cd9660 umount mdconfig kldload pw; do
        _path=$(command -v "$_bin" 2>/dev/null || true)
        if [ -n "$_path" ]; then
            case "$_path" in
                */sbin/*) cp -p "$_path" "$_rd/sbin/$_bin" ;;
                *)        cp -p "$_path" "$_rd/bin/$_bin" ;;
            esac
        else
            warn "ramdisk: $_bin not found"
        fi
    done
fi

makefs -t ffs -s "$MFSROOT_SIZE" -o version=2 \
    "$BUILD_DIR/mfsroot.ufs" "$_rd" || die "mfsroot makefs failed"
# mfsroot must be compressed with gzip for loader's mfsroot_type.
gzip -9 -c "$BUILD_DIR/mfsroot.ufs" > "$BUILD_DIR/mfsroot.gz" || \
    die "mfsroot gzip failed"

log "ramdisk built"