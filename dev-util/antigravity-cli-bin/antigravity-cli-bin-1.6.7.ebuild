# Copyright 2027 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit optfeature

MY_PN="antigravity-cli"
# The build id that follows the version in upstream's download path.
MY_BUILD="6098544143237120"
DESCRIPTION="Google's Antigravity CLI (agy), a terminal coding agent, from Google's tarball"
HOMEPAGE="https://antigravity.google/"
SRC_URI="https://storage.googleapis.com/antigravity-public/antigravity-cli/${PV}-${MY_BUILD}/linux-x64/cli_linux_x64.tar.gz
	-> ${P}_amd64.tar.gz"
S="${WORKDIR}"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS="-* ~amd64"
RESTRICT="bindist mirror strip"

# The tarball is one binary, which links against glibc only.
RDEPEND="!dev-util/antigravity-cli"

QA_PREBUILT="opt/${MY_PN}/*"

src_install() {
	local dest=/opt/${MY_PN}

	exeinto ${dest}
	doexe antigravity
	dosym -r ${dest}/antigravity /usr/bin/agy

	# The bundled updater replaces the binary in place. It cannot here, and
	# would say so in the log on every start.
	newenvd - 60${MY_PN} <<-EOF
		AGY_CLI_DISABLE_AUTO_UPDATE=true
	EOF
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "The command is agy. It does not update itself here: new versions"
		elog "come as new ebuilds. AGY_CLI_DISABLE_AUTO_UPDATE is set in"
		elog "/etc/env.d, so run env-update and log in again, or source"
		elog "/etc/profile, before the first start."
		elog
		elog "The sign-in is kept in the desktop keyring (Secret Service), or in"
		elog "a file under ~/.gemini/antigravity-cli when there is none."
	fi

	optfeature "keeping the sign-in in a keyring" virtual/secret-service
	optfeature "pasting images from the clipboard" x11-misc/xclip gui-apps/wl-clipboard
}
