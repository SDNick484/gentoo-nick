#!/bin/bash
# Build the deps tarball for dev-util/gitleaks:
#   go-mod/   Go module cache (GOMODCACHE layout expected by go-module.eclass)
# and print the dependency licenses for the ebuild's LICENSE line.
#
# Needs network, dev-lang/go, and optionally dev-go/go-licenses.
#
# Usage: make-gitleaks-deps.sh 8.30.1
set -euo pipefail

pv=${1:?usage: $0 <version>}
p=gitleaks-${pv}
work=$(mktemp -d)
trap 'rm -rf "${work}"' EXIT

curl -fsSL "https://github.com/gitleaks/gitleaks/archive/v${pv}.tar.gz" \
	| tar -xz -C "${work}"
src=${work}/${p}

export GOMODCACHE=${work}/go-mod GOTOOLCHAIN=local GOFLAGS=-modcacherw
( cd "${src}" && go mod download )
find "${GOMODCACHE}/cache/download" -type f -name '*.zip' -delete

XZ_OPT='-T0 -9' tar --owner 0 --group 0 --posix -C "${work}" \
	-acf "${PWD}/${p}-deps.tar.xz" go-mod
echo "Wrote ${PWD}/${p}-deps.tar.xz"

if command -v go-licenses >/dev/null; then
	echo "Dependency licenses:"
	( cd "${src}" && go-licenses report . 2>/dev/null ) | awk -F, '{print $3}' | sort -u
else
	echo "Install dev-go/go-licenses to list dependency licenses."
fi
