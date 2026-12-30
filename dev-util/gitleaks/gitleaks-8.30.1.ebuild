# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module shell-completion

DESCRIPTION="Find secrets in git repositories, files and stdin"
HOMEPAGE="https://gitleaks.io/ https://github.com/gitleaks/gitleaks"
SRC_URI="
	https://github.com/gitleaks/gitleaks/archive/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/SDNick484/gentoo-nick/releases/download/${P}/${P}-deps.tar.xz
"

LICENSE="MIT"
# Go dependencies: regenerate with dev-go/go-licenses when bumping
# (see scripts/make-gitleaks-deps.sh in this overlay).
LICENSE+=" Apache-2.0 BSD BSD-2 CC0-1.0 MIT MPL-2.0"
SLOT="0"
KEYWORDS="~amd64"

BDEPEND=">=dev-lang/go-1.24.11:="
# Only needed by the test suite, which runs git against fixture repositories.
BDEPEND+=" test? ( dev-vcs/git )"
# "gitleaks git" (the default scan mode) shells out to git log.
RDEPEND="dev-vcs/git"

IUSE="test"
RESTRICT="!test? ( test )"

DOCS=( README.md )

# Upstream's release builds use the RE2 engine (wasilibs/go-re2, pure Go
# through wazero), not the stdlib regexp.
GITLEAKS_TAGS="gore2regex"

src_compile() {
	ego build -tags "${GITLEAKS_TAGS}" \
		-ldflags "-X=github.com/zricethezav/gitleaks/v8/version.Version=${PV}" \
		-o gitleaks .

	local sh
	for sh in bash zsh fish; do
		./gitleaks completion ${sh} > gitleaks.${sh} || die
	done
}

src_test() {
	# As upstream runs it: the rule generator under cmd/generate only
	# compiles against the stdlib engine.
	ego test ./...
	# Then the packages that go into the binary, with the engine it ships.
	ego test -tags "${GITLEAKS_TAGS}" ./config ./detect/... ./report ./sources
}

src_install() {
	dobin gitleaks
	einstalldocs

	newbashcomp gitleaks.bash gitleaks
	newzshcomp gitleaks.zsh _gitleaks
	dofishcomp gitleaks.fish
}
