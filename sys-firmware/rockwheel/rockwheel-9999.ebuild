# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit toolchain-funcs

# Rockbox's iPod Video bootloader as Rockbox Utility installs it, built by
# Rockbox on this date. RockWheel ships it unchanged and install.sh refuses
# any other, by its SHA-256, so it is not rebuilt here.
BOOTLOADER_DATE="20100421"
# A tag of the fork's integration branch: upstream's main with the fixes of
# its other branches merged, each of which is offered upstream on its own.
FORK_TAG="2.2.1-sdn1"
# The tagged commit's time, for a build that comes out the same each time
BUILD_EPOCH="1796753013"

DESCRIPTION="Rockbox fork for the iPod Video with an iPod-style interface (firmware)"
HOMEPAGE="https://github.com/SDNick484/RockWheel https://github.com/ssarkisy/RockWheel"
SRC_URI="https://download.rockbox.org/bootloader/ipod/bootloader-ipodvideo.ipod
		-> rockbox-bootloader-ipodvideo-${BOOTLOADER_DATE}.ipod"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/SDNick484/RockWheel.git"
	EGIT_BRANCH="integration"
else
	SRC_URI+=" https://github.com/SDNick484/RockWheel/archive/refs/tags/v${FORK_TAG}.tar.gz -> ${PN}-${FORK_TAG}.tar.gz"
	S="${WORKDIR}/RockWheel-${FORK_TAG}"
	KEYWORDS="~amd64"
fi

# docs/LICENSES in the tree carries the texts of the imported code
LICENSE="GPL-2+ LGPL-2.1+ BSD BSD-2 MIT ZLIB"
SLOT="0"
IUSE="games"
# The firmware's own tests want AddressSanitizer and a macOS-style host
# compiler. The installed files are ARM images inside zip archives.
RESTRICT="test"

BDEPEND="
	app-arch/zip
	dev-lang/perl
	dev-util/rockbox-arm-toolchain
"
RDEPEND="
	app-arch/unzip
	>=app-pda/ipodpatcher-2.2.1
	sys-apps/util-linux
"

src_configure() {
	# Rockbox's own compiler, the one tools/configure asks for and releases
	# are built with. crossdev's arm-none-eabi (GCC 16) also builds this
	# tree, with --compiler-prefix=arm-none-eabi- and -fpermissive, but the
	# result is another binary that has not run on an iPod.
	export PATH="${BROOT}/usr/lib/rockbox-arm-toolchain/bin:${PATH}"
	einfo "ARM toolchain: $(arm-elf-eabi-gcc --version | head -n 1)"

	mkdir "${WORKDIR}"/build || die
	cd "${WORKDIR}"/build || die
	# The host's CFLAGS (-march=native and the like) are for the tools that
	# run here; configure passes its own to the ARM compiler.
	HOSTCC="$(tc-getBUILD_CC)" HOSTAR="$(tc-getBUILD_AR)" \
		"${S}"/tools/configure \
			--target=ipodvideo \
			--type=n \
			--no-ccache || die "configure failed"
}

src_compile() {
	# version.sh takes VERSION from the environment; without it and without
	# .git the build calls itself by the date alone.
	if [[ ${PV} != 9999 ]]; then
		local -x VERSION=${PV}
		local -x SOURCE_DATE_EPOCH=${BUILD_EPOCH}
	fi

	emake -C "${WORKDIR}"/build V=1
	emake -C "${WORKDIR}"/build V=1 zip
	use games && emake -C "${WORKDIR}"/build V=1 gameszip
}

src_install() {
	# buildzip.pl puts the linker map in the archive, and releases leave it
	# out: it goes beside the archive, for the tree's tools/crash_symbols.py
	zip -q -d "${WORKDIR}"/build/rockbox.zip '.rockbox/debug/*' || die

	insinto /usr/share/${PN}/ipodvideo
	doins "${WORKDIR}"/build/rockbox.zip "${WORKDIR}"/build/rockbox.map
	newins "${DISTDIR}"/rockbox-bootloader-ipodvideo-${BOOTLOADER_DATE}.ipod \
		bootloader-ipodvideo.ipod
	use games && doins "${WORKDIR}"/build/rockbox-games.zip

	exeinto /usr/share/${PN}
	doexe install.sh
	dobin "${FILESDIR}"/rockwheel-install

	dodoc README.md docs/advanced.md docs/performance.md
}

pkg_postinst() {
	elog "Connect the iPod Video and run, as your own user:"
	elog "  rockwheel-install --dry-run"
	elog "  rockwheel-install --backup ~/ipod-backups"
	elog "It asks for root through sudo only to read and write the iPod's disk."
	elog "sys-fs/udisks is optional: without it the music partition is mounted"
	elog "with mount(8) as your user."
}
