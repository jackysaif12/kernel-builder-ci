#!/usr/bin/env bash
# Droidspaces support for a 5.15 GKI kernel.
#   droidspaces.sh apply <kernel-dir>    run after cloning, before "make ... gki_defconfig"
#   droidspaces.sh check <out/.config>   run after the config step
set -euo pipefail

OPTS="SYSVIPC POSIX_MQUEUE IPC_NS PID_NS DEVTMPFS NETFILTER_XT_MATCH_ADDRTYPE
USER_NS IP6_NF_NAT IP6_NF_TARGET_MASQUERADE MACVLAN
IP_NF_TARGET_REJECT IP6_NF_TARGET_REJECT NETFILTER_XT_TARGET_LOG NETFILTER_XT_MATCH_RECENT
IP_SET IP_SET_HASH_IP IP_SET_HASH_NET NETFILTER_XT_SET TMPFS_POSIX_ACL TMPFS_XATTR"
# CFS_BANDWIDTH and CGROUP_PIDS are left out on purpose: they break the module ABI.

case "${1:-}" in
  apply)
    tmp=$(mktemp -d)
    git clone --depth 1 https://github.com/ravindu644/Droidspaces-OSS "$tmp"
    cd "${2:?kernel dir}"
    patch -p1 --forward < "$tmp/Documentation/resources/kernel-patches/GKI/below-kernel-6.12/001.GKI-below-6.12-fix_sysvipc_kabi_6_7_8.patch"
    cfg=arch/arm64/configs/gki_defconfig
    echo >> "$cfg"
    for o in $OPTS; do
      sed -i "/^CONFIG_$o=/d; /^# CONFIG_$o is not set$/d" "$cfg"
      echo "CONFIG_$o=y" >> "$cfg"
    done
    ;;
  check)
    missing=0
    for o in $OPTS; do
      grep -q "^CONFIG_$o=y$" "${2:?.config path}" || { echo "MISSING CONFIG_$o"; missing=1; }
    done
    exit $missing
    ;;
  *) echo "usage: $0 apply <kernel-dir> | check <.config>"; exit 2 ;;
esac
