# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop linux-info optfeature unpacker xdg

MY_PN="claude-desktop"
DESCRIPTION="Claude desktop app (chat, Cowork and Claude Code), from Anthropic's .deb"
HOMEPAGE="
	https://claude.com/download
	https://code.claude.com/docs/en/desktop-linux
"
SRC_URI="https://downloads.claude.ai/${MY_PN}/apt/stable/pool/main/c/${MY_PN}/${MY_PN}_${PV}_amd64.deb"
S="${WORKDIR}"

LICENSE="all-rights-reserved"
# Bundled Electron (Chromium, Node.js, FFmpeg and their bundled libraries).
LICENSE+=" BSD BSD-2 ISC LGPL-2.1+ MIT MPL-2.0 openssl unicode"
# Bundled virtiofsd.
LICENSE+=" Apache-2.0"
SLOT="0"
KEYWORDS="-* ~amd64"
IUSE="cowork"
RESTRICT="bindist mirror strip"

# The Depends of the .deb, plus what the bundled binaries link against.
RDEPEND="
	>=app-accessibility/at-spi2-core-2.46.0:2
	app-crypt/libsecret
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa[gbm(+)]
	media-video/pipewire
	net-print/cups
	sys-apps/dbus
	sys-apps/util-linux
	sys-apps/xdg-desktop-portal
	>=sys-libs/glibc-2.34
	sys-libs/libcap-ng
	sys-libs/libseccomp
	virtual/libudev
	virtual/secret-service
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libdrm
	x11-libs/libnotify
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libxkbcommon
	x11-libs/libXrandr
	x11-libs/libXtst
	x11-libs/pango
	x11-misc/xdg-utils
	|| (
		sys-apps/xdg-desktop-portal-gtk
		sys-apps/xdg-desktop-portal-gnome
		kde-plasma/xdg-desktop-portal-kde
	)
	cowork? (
		app-emulation/qemu[qemu_softmmu_targets_x86_64]
		app-emulation/virtiofsd
		|| (
			sys-firmware/edk2-bin[qemu_softmmu_targets_x86_64(+)]
			sys-firmware/edk2
		)
	)
"

QA_PREBUILT="opt/${MY_PN}/*"

pkg_setup() {
	# chrome-sandbox is not setuid: Chromium uses the namespace sandbox.
	CONFIG_CHECK="~USER_NS"
	use cowork && CONFIG_CHECK+=" ~KVM ~VHOST_VSOCK"
	linux-info_pkg_setup
}

src_install() {
	local dest=/opt/${MY_PN}

	# Not upstream's /usr/lib/claude-desktop: 64-bit objects there fail
	# FEATURES=multilib-strict. cp, not doins: keep the executable bits.
	dodir /opt
	cp -a usr/lib/${MY_PN} "${ED}${dest}" || die

	# Only upstream's postinst uses these, for GNOME Shell and its own path.
	rm -r "${ED}${dest}"/resources/gnome-search-provider || die

	dosym -r ${dest}/${MY_PN} /usr/bin/${MY_PN}

	domenu usr/share/applications/com.anthropic.Claude.desktop
	insinto /usr/share/icons
	doins -r usr/share/icons/hicolor
	doicon usr/share/pixmaps/${MY_PN}.png

	# The .mcpb, .dxt and .skill types, which upstream's postinst copies.
	insinto /usr/share/mime/packages
	doins usr/lib/${MY_PN}/resources/linux-mime/com.anthropic.Claude.xml

	if use cowork; then
		# The app only looks for the firmware where Debian has it, and takes
		# OVMF_VARS from next to OVMF_CODE. These are the raw 2M images; the
		# 4M ones are qcow2 here.
		dosym -r /usr/share/edk2/OvmfX64/OVMF_CODE.fd /usr/share/OVMF/OVMF_CODE.fd
		dosym -r /usr/share/edk2/OvmfX64/OVMF_VARS.fd /usr/share/OVMF/OVMF_VARS.fd
	fi
}

pkg_postinst() {
	xdg_pkg_postinst

	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Anthropic supports this app on Ubuntu and Debian only. It does not"
		elog "update itself: new versions come as new ebuilds."
		elog
		elog "The sign-in is kept in the desktop keyring (Secret Service). If it"
		elog "is not saved, check that the keyring is running and unlocked."

		if use cowork; then
			elog
			elog "Cowork runs its tasks in a QEMU/KVM virtual machine. It needs your"
			elog "user in the kvm group, and the vhost_vsock module loaded:"
			elog "  usermod -aG kvm <user>"
			elog "  echo vhost_vsock > /etc/modules-load.d/vhost_vsock.conf"
			elog "The Cowork side of this package is untested."
		fi
	fi

	optfeature "sandboxing what Claude Code sessions run" "sys-apps/bubblewrap net-misc/socat"
	optfeature "Claude Code sessions on remote machines" net-misc/openssh
	optfeature "the tray icon" dev-libs/libayatana-appindicator
}
