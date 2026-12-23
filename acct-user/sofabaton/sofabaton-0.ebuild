# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit acct-user

DESCRIPTION="User for app-misc/sofabaton-x-server"
# Overlay: allocate the UID dynamically.
ACCT_USER_ID=-1
ACCT_USER_GROUPS=( sofabaton )
# The server's data directory. It holds auth.json (the admin account and
# tokens) and, when set in the panel, mqtt.json with the broker password
# in plain text, so only the service user may read it.
ACCT_USER_HOME=/var/lib/sofabaton-x-server
ACCT_USER_HOME_PERMS=0700

acct-user_add_deps
