#!/bin/sh
# 03-packages.sh - build parishbsd-* from parishbsd-ports, install
# everything into the chroot, sign build repo, and configure clean runtime
# Codeberg pkg repos (never leaking file:// build paths).
set -eu
. "$REPO/scripts/lib.sh"
require_root
require_cmd openssl

_abi="FreeBSD:$(echo "$FREEBSD_VERSION" | sed 's/-RELEASE//'):amd64"

# ---- DNS + repo config for the chroot -----------------------------------
mkdir -p "$ROOT/etc"
cp /etc/resolv.conf "$ROOT/etc/resolv.conf" || \
    die "cannot copy /etc/resolv.conf into chroot; DNS will fail"

mkdir -p "$ROOT/etc/pkg"
if [ ! -f "$ROOT/etc/pkg/FreeBSD.conf" ]; then
    cat > "$ROOT/etc/pkg/FreeBSD.conf" <<EOF
FreeBSD: {
  url: "pkg+https://pkg.FreeBSD.org/\${ABI}/quarterly",
  mirror_type: "srv",
  signature_type: "fingerprints",
  fingerprints: "/usr/share/keys/pkg",
  enabled: yes
}
EOF
fi

cat > "$ROOT/etc/pkg/FreeBSD-kmods.conf" <<EOF
FreeBSD-kmods: {
  url: "pkg+https://pkg.FreeBSD.org/\${ABI}/kmods_quarterly_\${VERSION_MINOR}",
  mirror_type: "srv",
  signature_type: "fingerprints",
  fingerprints: "/usr/share/keys/pkg",
  enabled: no
}
EOF

# ---- mount devfs so pkg can open /dev/null ------------------------------
mkdir -p "$ROOT/dev"
if ! mount | grep -q "on $ROOT/dev "; then
    mount -t devfs devfs "$ROOT/dev" || \
        die "cannot mount devfs on $ROOT/dev; is the host's devfs available?"
    _devfs_mounted=1
else
    _devfs_mounted=0
fi

trap 'if [ "${_devfs_mounted:-0}" -eq 1 ]; then umount "$ROOT/dev" 2>/dev/null || true; fi' EXIT INT TERM

# ---- bootstrap pkg in the target ----------------------------------------
if [ ! -x "$ROOT/usr/local/sbin/pkg-static" ]; then
    log "bootstrapping pkg in $ROOT"
    pkg -c "$ROOT" bootstrap -f || die "pkg bootstrap failed"
fi

# ---- build parishbsd-* packages (unless a build-time remote repo is set) -
_build_repo_url=""
_sig_type="pubkey"
_pubkey_path="/usr/local/etc/pkg/parishbsd.pub"

_valid_pubkey() {
    [ -f "$1" ] && grep -q 'BEGIN PUBLIC KEY' "$1" 2>/dev/null
}

if [ -n "$PARISHBSD_PKG_REPO" ]; then
    log "using remote build pkg repo: $PARISHBSD_PKG_REPO"
    _build_repo_url="$PARISHBSD_PKG_REPO"
    _valid_pubkey "$REPO/keys/pkg.pub" || \
        die "remote repo configured but keys/pkg.pub is missing or still a placeholder (generate with parishbsd-pkg-repo/scripts/keygen.sh)"
    _pkg_pub="$REPO/keys/pkg.pub"
else
    [ -n "$PARISHBSD_PORTS_DIR" ] || die "PARISHBSD_PORTS_DIR is not set"
    [ -d "$PARISHBSD_PORTS_DIR" ] || die "ports dir missing: $PARISHBSD_PORTS_DIR"

    _pkg_repo_dir="$BUILD_DIR/pkg-repo"
    mkdir -p "$_pkg_repo_dir"

    if [ -f "$REPO/keys/pkg.sec" ] && _valid_pubkey "$REPO/keys/pkg.pub"; then
        _pkg_key="$REPO/keys/pkg.sec"
        _pkg_pub="$REPO/keys/pkg.pub"
        log "using committed pkg signing key"
    else
        _pkg_key="$BUILD_DIR/pkg-key.sec"
        _pkg_pub="$BUILD_DIR/pkg-key.pub"
        if [ ! -f "$_pkg_key" ]; then
            warn "no valid keys/pkg.sec + keys/pkg.pub pair; generating throwaway dev key"
            warn "this ISO is NOT release-signed; do not distribute it"
            openssl genrsa -out "$_pkg_key" 4096 2>/dev/null || \
                die "openssl genrsa failed"
            openssl rsa -in "$_pkg_key" -pubout -out "$_pkg_pub" 2>/dev/null || \
                die "openssl rsa -pubout failed"
            chmod 600 "$_pkg_key"
        fi
    fi

    _list="$REPO/iso/packages/parishbsd.txt"
    [ -f "$_list" ] || die "missing port list: $_list"

    while IFS= read -r _port; do
        case "$_port" in ''|\#*) continue ;; esac
        _dir="$PARISHBSD_PORTS_DIR/$_port"
        [ -d "$_dir" ] || die "port not found: $_dir"
        log "building $_port"
        ( cd "$_dir" && \
          env WRKDIRPREFIX="$BUILD_DIR/obj" \
              PACKAGES="$_pkg_repo_dir" \
              BATCH=yes \
              make package ) || die "make package failed: $_port"
    done < "$_list"

    log "signing local build repo with $(basename "$_pkg_key")"
    pkg repo "$_pkg_repo_dir" "$_pkg_key" || die "pkg repo sign failed"

    _build_repo_url="file://$_pkg_repo_dir"
    cp "$_pkg_pub" "$OUT/pkg-key.pub" 2>/dev/null || true
fi

# Install public verification key into the target
mkdir -p "$ROOT/usr/local/etc/pkg" "$ROOT/etc/pkg"
atomic_install "$_pkg_pub" "$ROOT/usr/local/etc/pkg/parishbsd.pub" 0644
atomic_install "$_pkg_pub" "$ROOT/etc/pkg/parishbsd.pub" 0644

# ---- temporary build-time repo configuration -----------------------------
mkdir -p "$ROOT/usr/local/etc/pkg/repos"

cat > "$ROOT/usr/local/etc/pkg/repos/FreeBSD.conf" <<EOF
FreeBSD: {
  url: "pkg+https://pkg.FreeBSD.org/\${ABI}/quarterly",
  mirror_type: "srv",
  signature_type: "fingerprints",
  fingerprints: "/usr/share/keys/pkg",
  enabled: yes
}
EOF

cat > "$ROOT/usr/local/etc/pkg/repos/ParishBSD.conf" <<EOF
ParishBSD: {
  url: "${_build_repo_url}",
  mirror_type: "none",
  signature_type: "${_sig_type}",
  pubkey: "${_pubkey_path}",
  enabled: yes
}
EOF

# ---- install package lists ----------------------------------------------
for _list in base extras live; do
    _file="$REPO/iso/packages/${_list}.txt"
    [ -f "$_file" ] || continue
    _pkgs=$(grep -v '^#' "$_file" | grep -v '^[[:space:]]*$' || true)
    [ -n "$_pkgs" ] || continue
    log "installing package list: $_list"
    # shellcheck disable=SC2086
    pkg -c "$ROOT" install -y -r ParishBSD -r FreeBSD $_pkgs || \
        die "pkg install failed for $_list"
done

# ---- sanitize ParishBSD.conf for shipped ISO & installed systems --------
# Never leave builder file:// paths in the target OS image; point to the
# Codeberg-hosted parishbsd-ports pkg repository.
_runtime_url="${PARISHBSD_RUNTIME_PKG_REPO:-https://eliaslucky.codeberg.page/pkg-repo/\${ABI}}"
cat > "$ROOT/usr/local/etc/pkg/repos/ParishBSD.conf" <<EOF
ParishBSD: {
  url: "${_runtime_url}",
  mirror_type: "none",
  signature_type: "pubkey",
  pubkey: "/usr/local/etc/pkg/parishbsd.pub",
  enabled: yes,
  priority: 10
}
EOF

log "packages installed and runtime Codeberg repo configured"