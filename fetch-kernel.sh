#!/bin/bash
set -euo pipefail

# Fetch kernel RPMs from a mecha-org/linux GitHub Actions run into
# mkosi.packages/, where mkosi installs them from. The canary repo's own
# kernel is excluded in mkosi.sandbox/. Usage:
#   ./fetch-kernel.sh <run-id> [fedora-release]    (default release: 45)

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
    echo "usage: $0 <run-id> [fedora-release]" >&2
    exit 1
fi

run_id="$1"
release="${2:-45}"
dest=mkosi.packages

cd "$(dirname "$0")"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "==> Downloading kernel-packages-rpm-fc$release from run $run_id…"
gh run download "$run_id" --repo mecha-org/linux \
    --name "kernel-packages-rpm-fc$release" --dir "$tmp"

mapfile -t rpms < <(find "$tmp" -name 'kernel*.rpm')
if [ "${#rpms[@]}" -eq 0 ]; then
    echo "no kernel RPMs in the artifact" >&2
    exit 1
fi

# Only one kernel at a time, otherwise dnf picks the newest.
mkdir -p "$dest"
rm -f "$dest"/kernel*.rpm
mv "${rpms[@]}" "$dest"/

echo "==> Kernel RPMs in $dest/:"
ls "$dest"
