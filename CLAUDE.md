# gentoo-nick

Personal Gentoo overlay (repo name `nick`, `masters = gentoo`, thin manifests).
It carries packages that are not in `::gentoo`: MCP servers and their Python
dependencies, a few tools, and firmware and hardware helpers. Everything is
`~amd64` or live. The one eclass, `mcp-server.eclass`, is shared by the MCP
server ebuilds.

The overlay is public. Never put personal names, hostnames, LAN addresses or
IPs, or email addresses (other than the GitHub noreply address) in tracked
files, commit messages or PR text. Use example.com and RFC 5737 addresses
(192.0.2.0/24 and friends) in examples.

## The gate

CI (`.github/workflows/pkgcheck.yml`) runs on every push to `master` and every
pull request, using `pkgcore/pkgcheck-action`. The action syncs `::gentoo` as
the master repo, then runs `pkgcheck ci --exit GentooCI`: results at error level
fail the job, warnings are reported but do not. Locally, from the repo root:

```
pkgcheck ci --exit GentooCI    # what CI fails on
pkgcheck scan                  # full report, including warnings
```

`::gentoo` must be configured locally for either to work. Fix errors; do not
disable a check repo-wide to get a pass. Warnings that are known and accepted
are listed in the PR that introduced the gate, not hidden.

Manifests are thin (DIST lines only). After adding or bumping a package:

```
pkgdev manifest            # from the package directory
ebuild <file> manifest     # alternative, for one ebuild
```

## Conventions

- EAPI 8.
- Header: `# Copyright <year> Nick Andrade` and the GPL-2 line, as in the
  existing ebuilds. Packages taken from another overlay keep their original
  `Gentoo Authors` line (`sys-auth/howdy`, `howdy-models`, `dev-python/elevate`).
- `KEYWORDS="~amd64"`; live (`9999`) ebuilds have no keywords.
- One `metadata.xml` per package.
- MCP servers: `inherit mcp-server`, set `MCP_SERVER_USER` before inheriting,
  and call `mcp-server_add_deps`.
- Each MCP server user comes as an `acct-user/<name>` and `acct-group/<name>`
  pair.

## What changes together

A new or bumped package updates, in the same PR:

- the Manifest;
- the README "Packages" table row;
- the README `package.accept_keywords` lines when a new package or a new
  keyworded dependency is added (including `acct-user`/`acct-group` pairs and
  any `~amd64` Python dependency).
