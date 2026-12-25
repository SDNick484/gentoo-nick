# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..15} )
inherit git-r3 python-single-r1

DESCRIPTION="Stereo 3D launcher for the Azahar 3DS emulator on XR glasses"
HOMEPAGE="https://github.com/SDNick484/azahar-xr"
EGIT_REPO_URI="https://github.com/SDNick484/azahar-xr.git"

LICENSE="GPL-2"
SLOT="0"
# Live ebuild: no KEYWORDS. Accept it with ** in package.accept_keywords.
IUSE="test"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="!test? ( test )"

# The launcher is one standard-library script. It runs xrandr to find the
# glasses and loads libX11 through ctypes to move the game's window to them.
# Azahar itself is found at run time (PATH, $AZAHAR or --azahar), so that an
# AppImage or a build from another overlay works too.
RDEPEND="
	${PYTHON_DEPS}
	x11-apps/xrandr
	x11-libs/libX11
"
BDEPEND="
	${PYTHON_DEPS}
	test? (
		$(python_gen_cond_dep '
			dev-python/pytest[${PYTHON_USEDEP}]
		')
	)
"

src_test() {
	epytest
}

src_install() {
	python_doscript azahar-xr
	einstalldocs
}

pkg_postinst() {
	elog "azahar-xr starts an Azahar you install yourself: games-emulation/azahar"
	elog "from the guru overlay, or an AppImage passed with --azahar."
	elog "To have the glasses switched to side by side mode for you, run"
	elog "XRLinuxDriver (https://github.com/wheaney/XRLinuxDriver)."
}
