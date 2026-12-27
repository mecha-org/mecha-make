#!/bin/bash
set -euo pipefail

# mkosi sync script for the comet profile. The canary repo's kernel is excluded
# on this branch, so without these RPMs dnf would silently install Fedora's
# stock kernel, which has no Comet device tree.

for pkg in kernel-core kernel-modules kernel-modules-core kernel-modules-extra; do
    if ! compgen -G "$SRCDIR/mkosi.packages/$pkg-[0-9]*.fc$RELEASE.aarch64.rpm" >/dev/null; then
        echo "$pkg for Fedora $RELEASE not found in mkosi.packages/." >&2
        echo "Run ./fetch-kernel.sh <run-id> $RELEASE first (see README.md, \"Kernel\")." >&2
        exit 1
    fi
done
