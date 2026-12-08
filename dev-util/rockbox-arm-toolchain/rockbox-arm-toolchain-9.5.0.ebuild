# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit edo flag-o-matic toolchain-funcs

BINUTILS_PV="2.38"

DESCRIPTION="GCC and binutils for arm-elf-eabi, as Rockbox's rockboxdev.sh builds them"
HOMEPAGE="https://www.rockbox.org/wiki/CrossCompiler"
SRC_URI="
	mirror://gnu/gcc/gcc-${PV}/gcc-${PV}.tar.xz
	mirror://gnu/binutils/binutils-${BINUTILS_PV}.tar.xz
"
S="${WORKDIR}"

LICENSE="GPL-3+ LGPL-3+ || ( GPL-3+ libgcc libstdc++ gcc-runtime-library-exception-3.1 ) FDL-1.3+"
SLOT="0"
# Like dev-util/mingw64-toolchain: a compiler for another machine, built here
KEYWORDS="-* ~amd64"

RDEPEND="
	dev-libs/gmp:=
	dev-libs/mpc:=
	dev-libs/mpfr:=
	virtual/zlib:=
"
DEPEND="${RDEPEND}"

# configure tests of the bare-metal target libraries, which have no libc
QA_CONFIG_IMPL_DECL_SKIP=( '*' )
# libgcc and the multilibs are ARM objects, without a GNU-stack note
QA_EXECSTACK="usr/lib/${PN}/lib/gcc/*"

CTARGET_RB="arm-elf-eabi"

src_prepare() {
	# Rockbox's patch: multilibs without interworking, and no unwinder
	# pulled in by 64-bit division
	pushd gcc-${PV} >/dev/null || die
	eapply "${FILESDIR}"/${P}-multilibs-noexceptions.patch
	popd >/dev/null || die
	eapply_user
}

src_compile() {
	local prefix="${EPREFIX}/usr/lib/${PN}"
	local stage="${T}/stage"

	# An old compiler built by a new one: rockboxdev.sh's flags
	strip-flags
	filter-lto
	append-cflags -U_FORTIFY_SOURCE -fgnu89-inline -fcommon
	append-cxxflags -std=gnu++03
	tc-export CC CXX AR

	local common=(
		--target=${CTARGET_RB}
		--prefix="${prefix}"
		--disable-docs
		--disable-nls
		--disable-werror
		--with-system-zlib
		MAKEINFO=true
	)

	mkdir build-binutils build-gcc || die

	cd "${S}"/build-binutils || die
	edo ../binutils-${BINUTILS_PV}/configure "${common[@]}"
	emake
	emake DESTDIR="${stage}" install

	cd "${S}"/build-gcc || die
	edo ../gcc-${PV}/configure "${common[@]}" \
		--enable-languages=c \
		--disable-libssp \
		--with-multilib-list=rmprofile \
		--without-isl \
		--with-build-time-tools="${stage}${prefix}/${CTARGET_RB}/bin"
	emake
}

src_install() {
	emake -C build-binutils DESTDIR="${D}" install
	emake -C build-gcc DESTDIR="${D}" install

	# of use to nobody here, and info/dir would collide
	rm -r "${ED}"/usr/lib/${PN}/share || die
	find "${ED}" -type f -name '*.la' -delete || die

	# libgcc and the multilibs are ARM objects: not for the host's strip
	dostrip -x /usr/lib/${PN}/lib/gcc/${CTARGET_RB} /usr/lib/${PN}/${CTARGET_RB}/lib
}

pkg_postinst() {
	elog "The compiler is ${EROOT}/usr/lib/${PN}/bin/${CTARGET_RB}-gcc."
	elog "To build Rockbox by hand, put that bin folder first on PATH."
}
