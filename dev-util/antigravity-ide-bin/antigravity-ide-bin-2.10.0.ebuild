# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop linux-info optfeature shell-completion xdg

MY_PN="antigravity-ide"
# The build id that follows the version in upstream's download path.
MY_BUILD="5643617398816768"
DESCRIPTION="Google's Antigravity IDE, a VS Code fork, from Google's tarball"
HOMEPAGE="https://antigravity.google/"
SRC_URI="https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/${PV}-${MY_BUILD}/linux-x64/Antigravity%20IDE.tar.gz
	-> ${P}_amd64.tar.gz"
S="${WORKDIR}/Antigravity IDE"

LICENSE="all-rights-reserved"
# Bundled Electron (Chromium, Node.js, FFmpeg and their bundled libraries)
# and VS Code.
LICENSE+=" BSD BSD-2 ISC LGPL-2.1+ MIT MPL-2.0 openssl unicode"
SLOT="0"
KEYWORDS="-* ~amd64"
IUSE="webkit"
RESTRICT="bindist mirror strip"

# What the bundled binaries link against. There is no .deb to take a
# Depends from.
RDEPEND="
	!dev-util/antigravity-ide
	>=app-accessibility/at-spi2-core-2.46.0:2
	app-crypt/libsecret
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa[gbm(+)]
	net-print/cups
	sys-apps/dbus
	virtual/libudev
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libxkbcommon
	x11-libs/libxkbfile
	x11-libs/libXrandr
	x11-libs/pango
	x11-misc/xdg-utils
	webkit? (
		dev-libs/openssl:0/3
		net-libs/libsoup:3.0
		net-libs/webkit-gtk:4.1
		net-misc/curl
		sys-apps/util-linux
	)
"

QA_PREBUILT="opt/${MY_PN}/*"

pkg_setup() {
	# chrome-sandbox is not setuid: Chromium uses the namespace sandbox.
	CONFIG_CHECK="~USER_NS"
	linux-info_pkg_setup
}

src_prepare() {
	default

	# The tarball's name and path carry no version to check PV against.
	grep -qF "\"ideVersion\": \"${PV}\"" resources/app/product.json ||
		die "product.json is not version ${PV}"

	if ! use webkit; then
		# Its libmsalruntime.so links against WebKitGTK.
		rm -r resources/app/extensions/microsoft-authentication || die
	fi
}

src_install() {
	local dest=/opt/${MY_PN}

	# cp, not doins: keep the executable bits.
	dodir /opt
	cp -a "${S}" "${ED}${dest}" || die

	dosym -r ${dest}/bin/${MY_PN} /usr/bin/${MY_PN}

	# The tarball has no desktop files or MIME type, unlike a VS Code .deb.
	domenu "${FILESDIR}"/${MY_PN}.desktop
	domenu "${FILESDIR}"/${MY_PN}-url-handler.desktop
	newicon -s 1024 resources/app/resources/linux/code.png ${MY_PN}.png
	insinto /usr/share/mime/packages
	doins "${FILESDIR}"/${MY_PN}-workspace.xml

	newbashcomp resources/completions/bash/${MY_PN} ${MY_PN}
	newzshcomp resources/completions/zsh/_${MY_PN} _${MY_PN}
}

pkg_postinst() {
	xdg_pkg_postinst

	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "New versions come as new ebuilds."
		elog
		elog "The sign-in is kept in the desktop keyring (Secret Service). If it"
		elog "is not saved, check that the keyring is running and unlocked."
	fi

	optfeature "keeping the sign-in in a keyring" virtual/secret-service
	optfeature "desktop notifications" x11-libs/libnotify
	optfeature "Kerberos authentication" app-crypt/mit-krb5
}
