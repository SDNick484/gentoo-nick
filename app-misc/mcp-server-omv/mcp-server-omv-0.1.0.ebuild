# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MCP_SERVER_USER=mcp-omv
inherit mcp-server

DESCRIPTION="MCP server for OpenMediaVault NAS devices (omv-rpc over SSH)"
KEYWORDS="~amd64"

# The server runs the system ssh client; it uses no Python SSH library.
RDEPEND="
	virtual/openssh
"
mcp-server_add_deps
