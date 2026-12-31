# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop linux-info optfeature unpacker xdg

MY_PN="antigravity-app"
# The build id that follows the version in upstream's download path.
MY_BUILD="4643048328658944"
DESCRIPTION="Google's Antigravity agentic desktop app, from Google's .deb"
HOMEPAGE="https://antigravity.google/"
SRC_URI="https://storage.googleapis.com/antigravity-public/antigravity-hub/${PV}-${MY_BUILD}/linux-x64/Antigravity.deb
	-> ${P}_amd64.deb"
S="${WORKDIR}"

LICENSE="all-rights-reserved"
# Bundled Electron (Chromium, Node.js, FFmpeg and their bundled libraries).
LICENSE+=" BSD BSD-2 ISC LGPL-2.1+ MIT MPL-2.0 openssl unicode"
# Bundled chrome-devtools-mcp.
LICENSE+=" Apache-2.0"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="bindist mirror strip"

# The Depends of the .deb, plus what the bundled binaries link against.
RDEPEND="
	!dev-util/antigravity-app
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
	sys-apps/util-linux
	virtual/libudev
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libnotify
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libxkbcommon
	x11-libs/libXrandr
	x11-libs/libXScrnSaver
	x11-libs/libXtst
	x11-libs/pango
	x11-misc/xdg-utils
"

QA_PREBUILT="opt/${MY_PN}/*"

pkg_setup() {
	# chrome-sandbox is not setuid: Chromium uses the namespace sandbox.
	CONFIG_CHECK="~USER_NS"
	linux-info_pkg_setup
}

src_prepare() {
	default

	# Upstream's /opt/Antigravity path; the launcher is in PATH here.
	sed -i -e "s|^Exec=/opt/Antigravity/${MY_PN}|Exec=${MY_PN}|" \
		usr/share/applications/${MY_PN}.desktop || die
	grep -q "^Exec=${MY_PN} " usr/share/applications/${MY_PN}.desktop ||
		die "the Exec line of the desktop file has changed"
}

src_install() {
	local dest=/opt/${MY_PN}

	# cp, not doins: keep the executable bits.
	dodir /opt
	cp -a opt/Antigravity "${ED}${dest}" || die

	# Marks the install as a .deb, so the bundled updater would fetch the
	# next .deb and run dpkg. Upstream's tarball has no such file.
	rm "${ED}${dest}"/resources/package-type || die
	# Only upstream's postinst uses it, and it names upstream's path.
	rm "${ED}${dest}"/resources/apparmor-profile || die

	dosym -r ${dest}/${MY_PN} /usr/bin/${MY_PN}

	domenu usr/share/applications/${MY_PN}.desktop
	insinto /usr/share/icons
	doins -r usr/share/icons/hicolor
}

pkg_postinst() {
	xdg_pkg_postinst

	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Google supports this app on Ubuntu, Debian, Fedora and RHEL only."
		elog "It is not meant to update itself here: new versions come as new"
		elog "ebuilds."
	fi

	optfeature "the tray icon" dev-libs/libayatana-appindicator
}
