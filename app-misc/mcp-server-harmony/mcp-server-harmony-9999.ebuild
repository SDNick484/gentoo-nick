# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MCP_SERVER_USER=mcp-harmony
inherit mcp-server

DESCRIPTION="MCP server for the Logitech Harmony Hub (local websocket API)"
# Live ebuild: no KEYWORDS. Accept it with ** in package.accept_keywords.

RDEPEND="
	>=dev-python/aioharmony-1.0.11[${PYTHON_USEDEP}]
	<dev-python/aioharmony-2[${PYTHON_USEDEP}]
	>=dev-python/aiohttp-3.14.4[${PYTHON_USEDEP}]
	>=dev-python/pyjwt-2.15.0[${PYTHON_USEDEP}]
"
mcp-server_add_deps
