# gentoo-nick

Nick Andrade's personal Gentoo overlay (repo name `nick`).

## Use it

As root, with `app-eselect/eselect-repository` installed:

```
eselect repository add nick git https://github.com/SDNick484/gentoo-nick.git
emaint sync -r nick
```

Everything here is `~arch` or live. Accept keywords as needed (as root, with
`/etc/portage/package.accept_keywords` as a directory). `xrdome` is a live
ebuild with no keywords, so it needs `**`; `~amd64` is not enough. `azahar-xr` and
`monado` are live too and need `**` the same way. `vigil` has a release and a live
ebuild; to follow its `main`, accept `=dev-util/vigil-9999 **` instead. `howdy`
pulls in `howdy-models` and `elevate`, which are `~amd64` too:

```
echo 'media-video/xrdome **' >> /etc/portage/package.accept_keywords/xrdome
echo 'dev-util/vigil ~amd64' >> /etc/portage/package.accept_keywords/vigil
echo 'games-emulation/azahar-xr **' >> /etc/portage/package.accept_keywords/azahar-xr
echo 'media-libs/monado **' >> /etc/portage/package.accept_keywords/monado
echo 'media-libs/openxr-loader ~amd64' >> /etc/portage/package.accept_keywords/monado
echo 'sys-auth/howdy ~amd64' >> /etc/portage/package.accept_keywords/howdy
echo 'sys-auth/howdy-models ~amd64' >> /etc/portage/package.accept_keywords/howdy
echo 'dev-python/elevate ~amd64' >> /etc/portage/package.accept_keywords/howdy
echo 'app-misc/go-hass-agent ~amd64' >> /etc/portage/package.accept_keywords/go-hass-agent
echo 'app-misc/melodious ~amd64' >> /etc/portage/package.accept_keywords/melodious
echo 'app-misc/harmony-ng-tools ~amd64' >> /etc/portage/package.accept_keywords/harmony-ng-tools
echo 'sys-firmware/rockwheel ~amd64' >> /etc/portage/package.accept_keywords/rockwheel
echo 'app-pda/ipodpatcher ~amd64' >> /etc/portage/package.accept_keywords/rockwheel
echo 'dev-util/rockbox-arm-toolchain ~amd64' >> /etc/portage/package.accept_keywords/rockwheel
echo 'media-sound/soranix-bin ~amd64' >> /etc/portage/package.accept_keywords/soranix-bin
echo 'dev-util/claude-desktop-bin ~amd64' >> /etc/portage/package.accept_keywords/claude-desktop-bin
echo 'dev-util/antigravity-app-bin ~amd64' >> /etc/portage/package.accept_keywords/antigravity-app-bin
echo 'dev-util/atv-optimizer ~amd64' >> /etc/portage/package.accept_keywords/atv-optimizer
echo 'dev-util/antigravity-ide-bin ~amd64' >> /etc/portage/package.accept_keywords/antigravity-ide-bin
echo 'dev-util/antigravity-cli-bin ~amd64' >> /etc/portage/package.accept_keywords/antigravity-cli-bin
echo 'app-misc/sofabaton-x-server ~amd64' >> /etc/portage/package.accept_keywords/sofabaton-x-server
echo 'dev-python/sofabaton-x ~amd64' >> /etc/portage/package.accept_keywords/sofabaton-x-server
echo 'acct-user/sofabaton ~amd64' >> /etc/portage/package.accept_keywords/sofabaton-x-server
echo 'acct-group/sofabaton ~amd64' >> /etc/portage/package.accept_keywords/sofabaton-x-server
echo 'dev-util/gitleaks ~amd64' >> /etc/portage/package.accept_keywords/gitleaks
```

`dev-util/atv-optimizer` also needs its licence accepted:

```
mkdir -p /etc/portage/package.license
echo 'dev-util/atv-optimizer ATV-Optimizer' >> /etc/portage/package.license/atv-optimizer
```

The MCP servers and their dependencies (see [MCP servers](#mcp-servers) below)
are `~amd64` too; the dependencies keyworded here are `dev-python/mcp`,
`mcp-types`, `sse-starlette`, `aioharmony`, `androidtvremote2`, `aiomqtt`,
`aiowebostv`, `adb-shell` and `asusrouter`, plus the `acct-user`/`acct-group` pairs:

```
cat >> /etc/portage/package.accept_keywords/mcp <<'EOF'
app-misc/mcp-server-* ~amd64
dev-python/mcp ~amd64
dev-python/mcp-types ~amd64
dev-python/sse-starlette ~amd64
dev-python/aioharmony ~amd64
dev-python/androidtvremote2 ~amd64
dev-python/aiomqtt ~amd64
dev-python/aiowebostv ~amd64
dev-python/adb-shell ~amd64
dev-python/asusrouter ~amd64
EOF
```

A few `::gentoo` dependencies are `~amd64` only too (`dev-python/pydantic`,
`zeroconf`, `paho-mqtt` at the time of writing); on a stable system, emerge
lists what else to accept.

## Packages

| Package | Notes |
|---|---|
| `media-video/xrdome` | Live ebuild for [SDNick484/xrdome](https://github.com/SDNick484/xrdome). Same file as `packaging/gentoo/` upstream. |
| `games-emulation/azahar-xr` | Live ebuild for [SDNick484/azahar-xr](https://github.com/SDNick484/azahar-xr), which plays 3DS games in stereo 3D on XR glasses. Azahar itself comes from the guru overlay or an AppImage. |
| `media-libs/monado` | Live ebuild for [SDNick484/monado](https://github.com/SDNick484/monado), the Monado OpenXR runtime with the `sbs_glasses` driver for side by side XR glasses. The OpenXR loader that games use, `media-libs/openxr-loader`, comes from the guru overlay. GURU has a `monado-9999` of its own, so name the repo: `emerge =media-libs/monado-9999::nick`. |
| `dev-util/vigil` | [SDNick484/vigil](https://github.com/SDNick484/vigil), as a release and as a live ebuild. It indexes and resumes Claude Code sessions. Same files as `packaging/gentoo/` upstream. Nothing is enabled at install; each user runs `vigil setup`. |
| `sys-auth/howdy` | 3.0.2. Needs the two packages below. The global `gtk` flag adds the `howdy-gtk` GUI. |
| `sys-auth/howdy-models` | The three dlib face models howdy loads. |
| `dev-python/elevate` | `howdy-gtk` dependency. |
| `app-misc/mcp-server-*` | Eleven [MCP servers](#mcp-servers): onkyo, shieldtv, harmony, sofabaton, webos, batocera, pixelcade, misterfpga, omv, steam-backlog, asusrouter. |
| `dev-python/mcp`, `dev-python/mcp-types` | The MCP Python SDK 2.x (GURU has only 1.x). |
| `dev-python/sse-starlette`, `aioharmony`, `androidtvremote2`, `aiomqtt`, `aiowebostv`, `adb-shell`, `asusrouter` | MCP server dependencies missing from `::gentoo`. |
| `app-misc/go-hass-agent` | [Go Hass Agent](https://github.com/joshuar/go-hass-agent), the Home Assistant desktop agent, with an OpenRC user service instead of upstream's systemd unit. |
| `app-misc/melodious` | [Melodious](https://github.com/schlambos/harmony-hub-control) 2.6.0, local setup and control of Logitech Harmony Hubs: the desktop app on a prebuilt Electron (`gui`), the hub installer (`melodious-install`), the root tool (`melodious-hub-root`) and, with `web-gateway`, the optional browser remote as an OpenRC service (`melodious-web-gateway`; it needs `python_single_target_python3_15`). Part of it is `all-rights-reserved`, so it needs that licence accepted and is `bindist`-restricted. Same files as `packaging/gentoo/` upstream. |
| `app-misc/harmony-ng-tools` | The host-side tools of [Harmony-NG](https://github.com/Harmony-NG/harmony-ng) 4.1.3, a replacement system for Logitech Harmony Hubs: root a stock hub over USB, install Harmony-NG, roll back and restore stock, as `harmony-ng-<tool>` commands. Backups go to `${XDG_STATE_HOME:-~/.local/state}/harmony-ng/backups` (or `$HNG_BACKUP_DIR`), not under `/usr/share`. Installs upstream's release bundle, which includes BTstack (free for non-commercial use only), so it needs the `free-noncomm` and `linux-fw-redistributable` licences accepted and is `bindist`-restricted. |
| `sys-firmware/rockwheel` | [RockWheel](#rockwheel), a Rockbox fork for the iPod Video, built from source, with a `rockwheel-install` command. |
| `app-pda/ipodpatcher` | RockWheel's copy of Rockbox's `ipodpatcher`, which reads and writes an iPod's firmware partition. |
| `dev-util/rockbox-arm-toolchain` | GCC 9.5.0 and binutils 2.38 for `arm-elf-eabi`, as Rockbox's `tools/rockboxdev.sh` builds them. Installed under `/usr/lib/rockbox-arm-toolchain`, off `PATH`. |
| `media-sound/soranix-bin` | [Soranix](https://github.com/mixooo/Soranix), a music player for Spotify, YouTube Music and SoundCloud, on castLabs' prebuilt Electron (with Widevine). Its self-updater is switched off. Two bundled skins are `all-rights-reserved`, so it needs that licence accepted and is `bindist`-restricted. |
| `dev-util/claude-desktop-bin` | Anthropic's [Claude desktop app](https://code.claude.com/docs/en/desktop-linux) (chat, Cowork and Claude Code), repackaged from the `.deb` that Anthropic publishes for Ubuntu and Debian, into `/opt/claude-desktop`. Anthropic does not support it on Gentoo, and it does not update itself: a new version is a new ebuild. Proprietary, so it needs the `all-rights-reserved` licence accepted and is `mirror`- and `bindist`-restricted. `USE=cowork` adds QEMU, virtiofsd and the UEFI firmware for Cowork's virtual machine, which also needs `CONFIG_VHOST_VSOCK` and your user in the `kvm` group; that part is untested. |
| `dev-util/antigravity-app-bin` | Google's [Antigravity App](https://antigravity.google/) (the agentic desktop app, not the Antigravity IDE), repackaged from the `.deb` that Google publishes, into `/opt/antigravity-app`. Google does not support it on Gentoo, and it is not meant to update itself: a new version is a new ebuild. Proprietary, so it needs the `all-rights-reserved` licence accepted and is `mirror`- and `bindist`-restricted. It blocks GURU's `dev-util/antigravity-app`, which installs the same launcher. |
| `dev-util/atv-optimizer` | [ATV Optimizer](https://github.com/bryanroscoe/shield_optimizer) 2.6.1, a desktop app that debloats and tunes Android TV devices over ADB, built from source (Rust, Tauri and SvelteKit). Its licence is all-rights-reserved with a grant for Gentoo source builds, so it needs the `ATV-Optimizer` licence accepted and is `mirror`- and `bindist`-restricted. `USE=-telemetry` leaves upstream's anonymous reporting endpoint out of the binary. |
| `dev-util/antigravity-ide-bin` | Google's [Antigravity IDE](https://antigravity.google/) (the VS Code fork, not the Antigravity App), repackaged from the tarball that Google publishes, into `/opt/antigravity-ide`, with desktop entries, the `antigravity-ide://` URL handler and shell completions. Google does not support it on Gentoo; a new version is a new ebuild. Proprietary, so it needs the `all-rights-reserved` licence accepted and is `mirror`- and `bindist`-restricted. `USE=webkit` keeps the bundled Microsoft authentication extension, which needs WebKitGTK. It blocks GURU's `dev-util/antigravity-ide`, which installs the same launcher. |
| `dev-util/antigravity-cli-bin` | Google's [Antigravity CLI](https://antigravity.google/) (`agy`, the terminal agent), repackaged from the tarball that Google publishes: one binary, into `/opt/antigravity-cli`, with `/usr/bin/agy` pointing at it. It does not update itself here (`AGY_CLI_DISABLE_AUTO_UPDATE` is set in `/etc/env.d`); a new version is a new ebuild. Proprietary, so it needs the `all-rights-reserved` licence accepted and is `mirror`- and `bindist`-restricted. It blocks GURU's `dev-util/antigravity-cli`, which installs the same command. |
| `app-misc/sofabaton-x-server` | [Sofabaton X Server](https://github.com/m3tac0de/home-assistant-sofabaton-x1s/tree/main/sofabaton-x-server) 0.4.0, hub management, a web remote and a local API for Sofabaton X1, X1S and X2 hubs, as an OpenRC service (`sofabaton-x-server`, user `sofabaton`, data in `/var/lib/sofabaton-x-server`). It is what `mcp-server-sofabaton` talks to for any hub model. Apple Home (upstream's `homekit` extra) is left out: HAP-python is not in `::gentoo`. |
| `dev-python/sofabaton-x` | 0.2.9, the protocol library under it, with a `sofabaton` command-line tool. |
| `dev-util/gitleaks` | [Gitleaks](https://github.com/gitleaks/gitleaks) 8.30.1, a secret scanner for git repositories, files and stdin, built with upstream's RE2 regex engine. See [gitleaks](#gitleaks). |

`sys-auth/howdy`, `sys-auth/howdy-models` and `dev-python/elevate` started from
[kcning/gentoo-overlay](https://github.com/kcning/gentoo-overlay); the original
copyright headers are kept, but all three have been changed here:

- `howdy` (3.0.2) installs the PAM module to `/$(get_libdir)/security`,
  always installs `config.ini`, declares the PAM module's build deps, uses
  `python-single-r1`, and uses the global `gtk` flag instead of `gtk3`/`qt6`
  (opencv may have either highgui backend). With `gtk` it also installs the polkit
  action `howdy-gtk` needs to open its window through `pkexec`.
- `howdy-models` downloads only the three models howdy uses (~28 MB) instead of
  the whole `dlib-models` tag (~200 MB). The installed files are the same.
- `elevate` adds Python 3.15.

`howdy` also needs `>=sci-libs/dlib-19.24.3[python]`, which is in `::gentoo`.

The howdy ebuild does not touch `/etc/pam.d`; enabling it for login is up to you.

howdy opens the camera with `cv2.VideoCapture`, and `media-libs/opencv` only
builds that (its `videoio` module) with `USE=ffmpeg` or `USE=gstreamer`; `v4l`
alone is not enough. `opencv-4.14.0` caps `media-video/ffmpeg` below 9 when
`USE=ffmpeg` (Gentoo bug 980612), so with ffmpeg 9 installed use gstreamer:

```
echo 'media-libs/opencv python gstreamer -ffmpeg' >> /etc/portage/package.use/howdy
```

## RockWheel

[RockWheel](https://github.com/ssarkisy/RockWheel) is a Rockbox fork for the iPod
Video (5th and 5.5th generation). `sys-firmware/rockwheel` cross-compiles it and
installs the result under `/usr/share/rockwheel/ipodvideo/`: `rockbox.zip`, the
linker map, the bootloader, and with `USE=games` the archive of extra games.

| Version | What it builds |
|---|---|
| `2.2.1` | Upstream's release tag, with two patches (`install.sh` and a build fix). Its `rockbox.ipod` is byte for byte the release's. |
| `2.2.1_p20261208` | Tag `v2.2.1-sdn1` of [SDNick484/RockWheel](https://github.com/SDNick484/RockWheel): upstream `main` with the fork's fixes merged. No patches. |
| `9999` | The fork's `integration` branch. Needs `**`. |

The bootloader is not built. It is Rockbox's own for the iPod Video, built by
Rockbox in 2010, which RockWheel ships unchanged and its installer checks by
SHA-256.

The compiler is `dev-util/rockbox-arm-toolchain`, not a `crossdev` toolchain.
`crossdev -t arm-none-eabi` (GCC 16) also builds the tree with `-fpermissive`,
but the result is another binary that has not run on an iPod. The toolchain
takes about ten minutes and 2.7 GiB of build space, and installs 500 MB.

To install on a connected iPod Video, as your own user:

```
rockwheel-install --dry-run
rockwheel-install --backup ~/ipod-backups
```

`rockwheel-install` runs upstream's `install.sh` on the packaged files with
`/usr/bin/ipodpatcher`. It asks for root through `sudo` only to read and write
the iPod's disk. `--backup` saves the firmware partition first;
`ipodpatcher /dev/sdX --write-partition <file>` puts it back. `sys-fs/udisks`
is optional. The iPod has to be FAT32 already: on Linux the installer neither
converts nor formats.

## go-hass-agent

Go ebuilds can't download modules at build time, and upstream builds its web UI
with npm. Both are bundled into `go-hass-agent-<ver>-deps.tar.xz`, a release
asset on this repo. To build it for a new version (needs network, Go, and npm):

```
scripts/make-go-hass-agent-deps.sh 14.19.1
gh release create go-hass-agent-14.19.1 go-hass-agent-14.19.1-deps.tar.xz
ebuild app-misc/go-hass-agent/go-hass-agent-14.19.1.ebuild manifest
```

The script also prints the dependency licenses (with `dev-go/go-licenses`
installed) for the ebuild's `LICENSE` line.

Start the agent with `rc-update --user add go-hass-agent default` (OpenRC 0.60+
user services), or copy `start-go-hass-agent.desktop` into `~/.config/autostart`
if your session bus isn't the dbus user service. Upstream's file capabilities are
not applied; the post-install message has the `setcap` line if you want them.

## gitleaks

Upstream does not vendor its Go modules, so they come from
`gitleaks-<ver>-deps.tar.xz`, a release asset on this repo. To build it for a
new version (needs network and Go):

```
scripts/make-gitleaks-deps.sh 8.30.1
gh release create gitleaks-8.30.1 gitleaks-8.30.1-deps.tar.xz
ebuild dev-util/gitleaks/gitleaks-8.30.1.ebuild manifest
```

## MCP servers

One package per `SDNick484/mcp-server-*` repository (`mcp-server-shared` is not
a package: each server carries a synced copy of it). Each has the tagged
release and a `-9999` live ebuild; `steam-backlog` has no tag yet, so it is
live only and needs `**`. The common code is in `eclass/mcp-server.eclass`.

| Package | Service user | Init scripts |
|---|---|---|
| `app-misc/mcp-server-onkyo` | `mcp-onkyo` | `mcp-server-onkyo` |
| `app-misc/mcp-server-shieldtv` | `mcp-shieldtv` | `mcp-server-shieldtv` |
| `app-misc/mcp-server-harmony` | `mcp-harmony` | `mcp-server-harmony` |
| `app-misc/mcp-server-sofabaton` | `mcp-sofabaton` | `mcp-server-sofabaton` |
| `app-misc/mcp-server-webos` | `mcp-webos` | `mcp-server-webos` |
| `app-misc/mcp-server-batocera` | `mcp-batocera` | `mcp-server-batocera` |
| `app-misc/mcp-server-pixelcade` | `mcp-pixelcade` | `mcp-server-pixelcade` |
| `app-misc/mcp-server-misterfpga` | `mcp-mister` | `mcp-server-misterfpga`, `mcp-server-misterfpga-track` |
| `app-misc/mcp-server-omv` | `mcp-omv` | `mcp-server-omv` |
| `app-misc/mcp-server-steam-backlog` | `mcp-steam-backlog` | `mcp-server-steam-backlog` |
| `app-misc/mcp-server-asusrouter` | `mcp-asusrouter` | `mcp-server-asusrouter` |

For an MCP client on the same machine (Claude Code, Claude Desktop), nothing
else is needed: point the client at `mcp-server-<name> serve` (stdio).

As a service, each package installs the upstream Alpine deployment with its
paths moved from the `/opt` virtualenv to `/usr`:

- `/etc/init.d/mcp-server-<name>`: the upstream OpenRC script
  (`supervise-daemon`, `retry="SIGTERM/15/SIGKILL/5"`), run as the service user.
- `/usr/libexec/mcp-server-<name>/run.sh`: loads the env file and execs
  `mcp-server-<name> serve --http`.
- `/etc/mcp-server-<name>/env` (`root:<user>`, 0640, config-protected): bind
  address, port, path and Cloudflare Access, from upstream's `env.example`.
- State in `/var/lib/mcp-server-<name>`, logs in `/var/log/mcp-server-<name>`.
- `/usr/share/mcp-server-<name>/COMMIT`: the installed commit and repository,
  which `/healthz` reports on servers that have the feature (every `main`, so
  the `-9999` ebuilds, and releases tagged from it; the current tags predate
  it and ignore the file). `run.sh` points `MCP_COMMIT_FILE` at it unless the env file
  sets it. Live ebuilds stamp the commit they built; releases stamp the commit
  recorded in the tag tarball's header, so there is nothing to update per
  release.

```
vim /etc/mcp-server-onkyo/env
rc-update add mcp-server-onkyo default
rc-service mcp-server-onkyo start
```

`mcp-server-batocera` also installs the cabinet's play tracker in
`/usr/share/mcp-server-batocera/playtracker`, to copy to the Batocera machine.

The users and groups get dynamic IDs (`ACCT_USER_ID=-1`). To pin one, set e.g.
`ACCT_USER_MCP_ONKYO_ID=…` in `make.conf`.

Release tarballs are GitHub tag archives. To add a release after tagging
`vX.Y.Z` upstream, copy the previous ebuild to the new version and run
`ebuild <file> manifest`. If GURU is also enabled, its `dev-python/mcp` (1.x)
and `dev-python/adb-shell` overlap with this overlay's; the servers need
`>=dev-python/mcp-2.3`.
