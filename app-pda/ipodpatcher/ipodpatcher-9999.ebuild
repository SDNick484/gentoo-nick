# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit toolchain-funcs

DESCRIPTION="Install, remove, and back up bootloaders on an iPod's firmware partition"
HOMEPAGE="https://github.com/ssarkisy/RockWheel https://www.rockbox.org/wiki/IpodPatcher"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/ssarkisy/RockWheel.git"
	S="${WORKDIR}/${P}/utils/ipodpatcher"
else
	SRC_URI="https://github.com/ssarkisy/RockWheel/archive/refs/tags/v${PV}.tar.gz -> rockwheel-${PV}.tar.gz"
	S="${WORKDIR}/RockWheel-${PV}/utils/ipodpatcher"
	KEYWORDS="~amd64"
fi

LICENSE="GPL-2+"
SLOT="0"

src_compile() {
	# libtools.make sets CC := gcc, hides its commands behind SILENT, and
	# stamps the build date into the version when APPVERSION is not given
	emake CC="$(tc-getCC)" AR="$(tc-getAR)" SILENT= APPVERSION="${PV}" \
		CFLAGS="${CFLAGS} ${CPPFLAGS}" LDFLAGS="${LDFLAGS}"
}

src_install() {
	dobin ipodpatcher
}
