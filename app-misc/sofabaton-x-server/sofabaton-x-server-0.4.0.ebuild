# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{12..15} )
inherit distutils-r1 pypi

DESCRIPTION="Hub management, web remote and local API for Sofabaton X1, X1S and X2 hubs"
HOMEPAGE="
	https://github.com/m3tac0de/home-assistant-sofabaton-x1s
	https://pypi.org/project/sofabaton-x-server/
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

# Apple Home (upstream's "homekit" extra) is left out: it needs HAP-python,
# which ::gentoo does not carry. The server runs without it and says so.
#
# uvicorn[standard]: httptools, uvloop and websockets are what the server
# uses at run time; watchfiles, python-dotenv and pyyaml only serve
# uvicorn's own --reload and --env-file options.
RDEPEND="
	acct-group/sofabaton
	acct-user/sofabaton
	>=dev-python/fastapi-0.115[${PYTHON_USEDEP}]
	>=dev-python/sofabaton-x-0.2.9[${PYTHON_USEDEP}]
	<dev-python/sofabaton-x-0.3[${PYTHON_USEDEP}]
	>=dev-python/uvicorn-0.47[${PYTHON_USEDEP}]
	dev-python/httptools[${PYTHON_USEDEP}]
	dev-python/uvloop[${PYTHON_USEDEP}]
	>=dev-python/websockets-12[${PYTHON_USEDEP}]
"
# The tests also need httpx, for FastAPI's TestClient; starlette depends
# on it already.
EPYTEST_PLUGINS=()
distutils_enable_tests pytest

EPYTEST_IGNORE=(
	# Apple Home: needs HAP-python (see above).
	tests/test_homekit.py
	tests/test_homekit_buttons.py
	# Reads fixtures from the repository's top-level tests/, not in the sdist.
	tests/test_harmony_routes.py
)
EPYTEST_DESELECT=(
	# Expect the Apple Home listeners.
	tests/test_discovery.py::test_browser_feeds_the_table_and_events_and_own_proxies_are_dropped
	tests/test_settings_routes.py::test_the_apple_home_port_is_editable_and_the_view_says_who_holds_which
	# Looks for openapi.json beside the source tree, not the installed copy.
	tests/test_openapi.py::test_every_422_is_a_problem
)

python_test() {
	# conftest.py loads the library from the repository's Home Assistant
	# tree, which the sdist does not ship, unless told to use the
	# installed one.
	local -x SOFABATON_SERVER_TESTS_USE_INSTALLED=1
	epytest
}

python_install_all() {
	distutils-r1_python_install_all

	newinitd "${FILESDIR}"/${PN}.initd ${PN}
	newconfd "${FILESDIR}"/${PN}.confd ${PN}
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Fully close the official Sofabaton app before adding a hub, then:"
		elog "  rc-service ${PN} start && rc-update add ${PN} default"
		elog "and open http://<this host>:8480/ to add hubs and set up access."
		elog
		elog "Until access is set up (Server settings -> Access), anyone on the"
		elog "network can change your hubs. The server needs TCP 8480 (API),"
		elog "TCP 8200 (hub dial-back), UDP 8102 (app discovery) and UDP 5353"
		elog "(mDNS) on the LAN interface; settings are in /etc/conf.d/${PN}."
	fi
}
