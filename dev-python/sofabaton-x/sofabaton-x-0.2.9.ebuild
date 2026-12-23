# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{12..15} )
inherit distutils-r1 pypi

DESCRIPTION="Unofficial protocol library and proxy for Sofabaton X1, X1S and X2 hubs"
HOMEPAGE="
	https://github.com/m3tac0de/home-assistant-sofabaton-x1s
	https://pypi.org/project/sofabaton-x/
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-python/ifaddr-0.2[${PYTHON_USEDEP}]
	>=dev-python/zeroconf-0.131[${PYTHON_USEDEP}]
"

# The sdist ships no tests: upstream's suite lives in the repository and
# loads the library from the Home Assistant integration's tree.
