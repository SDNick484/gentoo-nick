# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..15} )

inherit python-single-r1 udev

DESCRIPTION="Host-side tools to root a Logitech Harmony Hub and install Harmony-NG on it"
HOMEPAGE="https://github.com/Harmony-NG/harmony-ng"
# The release bundle has no top-level directory (built with "tar -C staging_hub .").
SRC_URI="https://github.com/Harmony-NG/harmony-ng/releases/download/v${PV}/harmony-hub-v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${P}"

# Harmony-NG itself, BearSSL and Dropbear: MIT. The parts taken from
# harmony-hub-control and harmony-hub-root: 0BSD. The bundle's MIPS payload also
# holds BusyBox, the Linux kernel and wolfSSL (GPL-2), uClibc-ng (LGPL-2.1),
# wpa_supplicant (BSD), wireless-regdb (ISC), the Wi-Fi adapters' firmware
# (linux-fw-redistributable), the curated CA bundle (MPL-2.0) and BlueKitchen
# BTstack (free for non-commercial use). See "Third-Party Components" in the
# upstream README.
LICENSE="MIT 0BSD BSD GPL-2 ISC LGPL-2.1 MPL-2.0 free-noncomm linux-fw-redistributable"
SLOT="0"
# The Python tools do not depend on the architecture, but the package has only
# been tried on amd64, and the payload is MIPS data for the hub either way.
KEYWORDS="-* ~amd64"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
# bindist: BTstack is free for non-commercial use only.
# strip: the payload is prebuilt MIPS binaries for the hub, not for this host.
RESTRICT="bindist strip"

RDEPEND="
	${PYTHON_DEPS}
	virtual/openssh
"

QA_PREBUILT="usr/share/harmony-ng/*"
# The payload is MIPS code for the hub's uClibc; it is not linked on this host.
PROVIDES_EXCLUDE="/usr/share/harmony-ng/*"
REQUIRES_EXCLUDE="/usr/share/harmony-ng/*"

src_unpack() {
	mkdir "${S}" || die
	cd "${S}" || die
	unpack ${P}.tar.gz
}

src_install() {
	local dest=/usr/share/harmony-ng

	# The tools find the payload relative to themselves (tools/.., bin/, www/,
	# kernel6/ ...), so keep the bundle's layout.
	# cp, not doins: keep the executable bits of the hub-side scripts and
	# binaries, which the tools push to the hub as they are.
	dodir ${dest}
	cp -a --no-preserve=ownership bin config kernel6 scripts tools www VERSION \
		deploy_hub.py "${ED}${dest}"/ || die

	python_fix_shebang -q "${ED}${dest}"/deploy_hub.py "${ED}${dest}"/tools
	fperms +x ${dest}/deploy_hub.py
	python_optimize "${ED}${dest}"

	# tools/backup_location.py takes a folder with deploy_hub.py in it for an
	# extracted release bundle and keeps the backups beside the scripts, which
	# is read-only here. With its PORTABLE marker (the installer app's own) the
	# backups go to ${XDG_STATE_HOME:-~/.local/state}/harmony-ng/backups.
	insinto ${dest}
	newins - PORTABLE <<-EOF
		This copy was installed by a package manager. Its backups go to
		\$HNG_BACKUP_DIR, or \${XDG_STATE_HOME:-~/.local/state}/harmony-ng/backups.
	EOF

	# Thin wrappers. No "hng": upstream's own CLI will use that name.
	local -A tools=(
		[deploy-hub]=deploy_hub.py
		[root-hub-usb]=tools/root_hub_usb.py
		[install-kernel6]=tools/install_kernel6.py
		[rollback-kernel6]=tools/rollback_kernel6.py
		[backup-hub]=tools/backup_hub.py
		[restore-stock]=tools/restore_stock.py
		[factory-reset]=tools/factory_reset.py
		[migrate-hub-configs]=tools/migrate_hub_configs.py
		[diagnose]=tools/diagnose.py
		[stock-config-import]=tools/stock_config_import.py
		[stock-bt-import]=tools/stock_bt_import.py
	)
	local name
	for name in "${!tools[@]}"; do
		newbin - harmony-ng-${name} <<-EOF
			#!/bin/sh
			exec "${PYTHON}" "${EPREFIX}${dest}/${tools[${name}]}" "\$@"
		EOF
	done

	# The hub's USB IDs, from docs/FIRST_INSTALL_HUB.md. The kernel binds no
	# driver to them, so the tools open /dev/bus/usb/<bus>/<device> directly.
	# app-misc/melodious installs its own 70-melodious-harmony-hub.rules; the
	# two rules do not conflict (both only add the uaccess tag).
	udev_newrules - 70-harmony-ng-hub.rules <<-EOF
		SUBSYSTEM=="usb", ATTR{idVendor}=="046d", ATTR{idProduct}=="c129|c12b|c132", TAG+="uaccess"
	EOF
}

pkg_postinst() {
	udev_reload

	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "Commands (run them as your own user, not root):"
		elog "  harmony-ng-root-hub-usb       root a stock hub over USB, then back it up"
		elog "  harmony-ng-install-kernel6    install or update the Linux 6.18 system"
		elog "  harmony-ng-rollback-kernel6   go back to the system before an install"
		elog "  harmony-ng-deploy-hub         install or update Harmony-NG on the hub"
		elog "  harmony-ng-backup-hub         back up a hub's configuration"
		elog "  harmony-ng-restore-stock      put the stock firmware back"
		elog "  harmony-ng-diagnose           check the way to a hub (read-only)"
		elog "  harmony-ng-stock-config-import, harmony-ng-stock-bt-import"
		elog "                                bring the stock setup or Bluetooth pairings"
		elog "                                back from a stock partition backup"
		elog "  harmony-ng-factory-reset, harmony-ng-migrate-hub-configs"
		elog
		elog "Backups go to \${XDG_STATE_HOME:-~/.local/state}/harmony-ng/backups, or to"
		elog "\$HNG_BACKUP_DIR when it is set. Run the tools as the user who will"
		elog "need the backups: under sudo that is root's home, not yours."
		elog
		elog "Keep the stock backup (golden_hub_backup*.tar, stock_hub_backup_*.tar) in"
		elog "a safe place of its own as well. It is the only way back to the stock"
		elog "firmware."
		elog
		elog "Run harmony-ng-install-kernel6 only with the hub on a power source that"
		elog "cannot fail (a battery-backed one). A power cut while the hub writes its"
		elog "kernel or root file system can brick it."
		elog
		elog "For USB access, connect the hub again so the new udev rule gives your"
		elog "login session access to it. Without a desktop login see the udev section"
		elog "of the install guide."
		elog
		elog "Install guide: https://github.com/Harmony-NG/harmony-ng/blob/v${PV}/docs/FIRST_INSTALL_HUB.md"
	fi
}

pkg_postrm() {
	udev_reload
}
