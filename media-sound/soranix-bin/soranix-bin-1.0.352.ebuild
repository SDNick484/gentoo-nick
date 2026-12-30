# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# castLabs' Electron with Widevine; src_prepare checks it against package.json.
ELECTRON_PV="45.2.1+wvcus"

CHROMIUM_LANGS="
	af am ar bg bn ca cs da de el en-GB es es-419 et fa fi fil fr gu he hi hr hu
	id it ja kn ko lt lv ml mr ms nb nl pl pt-BR pt-PT ro ru sk sl sr sv sw ta te
	th tr uk ur vi zh-CN zh-TW
"

inherit chromium-2 desktop optfeature xdg

MY_PN="Soranix"
DESCRIPTION="Classic-style desktop player for Spotify, YouTube Music and SoundCloud"
HOMEPAGE="https://github.com/mixooo/Soranix"
SRC_URI="
	https://github.com/mixooo/${MY_PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/castlabs/electron-releases/releases/download/v${ELECTRON_PV/+/%2B}/electron-v${ELECTRON_PV/+/%2B}-linux-x64.zip
		-> castlabs-electron-v${ELECTRON_PV}-linux-x64.zip
"
S="${WORKDIR}/${MY_PN}-${PV}"

# Soranix, butterchurn and milkdrop-preset-converter (MIT), hls.js
# (Apache-2.0), the bundled fonts in vendor/ (OFL-1.1).
LICENSE="MIT Apache-2.0 OFL-1.1"
# Two of the bundled Winamp skins (skins/CREDITS.txt).
LICENSE+=" all-rights-reserved"
# Prebuilt Electron (Chromium, Node.js, FFmpeg and their bundled libraries).
LICENSE+=" BSD BSD-2 ISC LGPL-2.1+ MPL-2.0 openssl unicode"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="bindist mirror strip test"

RDEPEND="
	>=app-accessibility/at-spi2-core-2.46.0:2
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/libglvnd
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
	x11-libs/libXrandr
	x11-libs/libXScrnSaver
	x11-libs/pango
	x11-misc/xdg-utils
"
BDEPEND="app-arch/unzip"

QA_PREBUILT="opt/soranix/*"

src_unpack() {
	unpack ${P}.tar.gz
	mkdir electron || die
	cd electron || die
	unpack castlabs-electron-v${ELECTRON_PV}-linux-x64.zip
}

src_prepare() {
	default

	grep -qF "castlabs/electron-releases#v${ELECTRON_PV}\"" package.json ||
		die "package.json wants another Electron than ${ELECTRON_PV}"

	cd "${WORKDIR}"/electron/locales || die
	chromium_remove_language_paks
}

src_configure() {
	default
	chromium_suid_sandbox_check_kernel_config
}

src_install() {
	local dest=/opt/soranix

	# cp, not doins: keep the executable bits.
	dodir ${dest}
	cp -a "${WORKDIR}"/electron/. "${ED}${dest}/" || die
	rm "${ED}${dest}"/resources/default_app.asar || die
	# app.isPackaged is false while the binary is called "electron".
	mv "${ED}${dest}"/{electron,soranix} || die
	fperms 4711 ${dest}/chrome-sandbox

	# The Linux part of "files:" in electron-builder.yml.
	rm build.js || die
	insinto ${dest}/resources/app
	doins *.js index.html style.css manifest.json package.json
	doins -r locales skins vendor
	# Upstream's switch for a copy that a package manager updates: with this
	# file beside main.js it neither checks GitHub for a new version nor
	# installs one (outside an AppImage that is "pkexec apt-get install").
	touch "${ED}${dest}"/resources/app/package-manager || die
	insinto ${dest}/resources/app/icons
	doins icons/*.png

	newbin - soranix <<-EOF
		#!/bin/sh
		exec "${EPREFIX}${dest}/soranix" --ozone-platform=x11 "\$@"
	EOF

	local size
	for size in 32 64 192 512; do
		newicon -s ${size} icons/icon-${size}.png soranix.png
	done
	domenu "${FILESDIR}"/soranix.desktop

	dodoc README.md
}

pkg_postinst() {
	xdg_pkg_postinst

	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Spotify needs a Premium account and your own free Spotify developer app"
		elog "(https://developer.spotify.com/dashboard) with this redirect URI:"
		elog "  http://127.0.0.1:8888/"
		elog
		elog "The Widevine CDM, which Spotify playback needs, is downloaded to"
		elog "~/.config/soranix on the first start."
	fi

	optfeature "lowering the music while someone talks (pactl, parec)" media-libs/libpulse
	optfeature "downloading songs (or Soranix fetches its own copy)" media-video/ffmpeg
}
