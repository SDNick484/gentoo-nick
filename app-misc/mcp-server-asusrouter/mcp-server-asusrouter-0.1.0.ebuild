# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MCP_SERVER_USER=mcp-asusrouter
inherit mcp-server

DESCRIPTION="Read-only MCP server for a stock ASUSWRT router and its AiMesh nodes"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-python/aiohttp-3.10[${PYTHON_USEDEP}]
	<dev-python/aiohttp-4[${PYTHON_USEDEP}]
	>=dev-python/asusrouter-1.21.3[${PYTHON_USEDEP}]
	<dev-python/asusrouter-1.22[${PYTHON_USEDEP}]
"
mcp-server_add_deps
