# Copyright 2025-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..14} )
inherit meson pam python-single-r1

DESCRIPTION="Windows Hello style facial authentication for Linux"
HOMEPAGE="https://github.com/boltgolt/howdy"

SRC_URI="https://github.com/boltgolt/howdy/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE="gtk"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

PATCHES=(
	"${FILESDIR}/${P}-fix-dlib-data.patch"
	# howdy-gtk has no python_path option and bakes the build-time python
	# wrapper from ${T} into /usr/bin/howdy-gtk and its polkit action.
	"${FILESDIR}/${P}-gtk-python-path.patch"
)

# The PAM module (C++) links these.
DEPEND="
	dev-libs/inih
	dev-libs/libevdev
	sys-libs/pam
"
# NOTE: dlib version < 19.24.3 does not work with numpy 2.0
# opencv only builds videoio (cv2.VideoCapture, which howdy opens the
# camera with) when ffmpeg or gstreamer is enabled; v4l alone is not
# enough. "howdy test" opens a cv2 window, so opencv also needs a highgui
# backend; either one will do. Snapshots read png and write jpeg.
# elevate and pygobject are only used by howdy-gtk, which elevates
# itself with pkexec.
RDEPEND="
	${DEPEND}
	${PYTHON_DEPS}
	$(python_gen_cond_dep '
		>=dev-python/numpy-2.0.0[${PYTHON_USEDEP}]
		dev-python/python-pam[${PYTHON_USEDEP}]
		>=sci-libs/dlib-19.24.3[python,${PYTHON_USEDEP}]
		|| (
			media-libs/opencv[gstreamer,gtk3,jpeg,png,python,v4l,${PYTHON_USEDEP}]
			media-libs/opencv[gstreamer,qt6,jpeg,png,python,v4l,${PYTHON_USEDEP}]
			media-libs/opencv[ffmpeg,gtk3,jpeg,png,python,v4l,${PYTHON_USEDEP}]
			media-libs/opencv[ffmpeg,qt6,jpeg,png,python,v4l,${PYTHON_USEDEP}]
		)
		gtk? (
			dev-python/elevate[${PYTHON_USEDEP}]
			dev-python/pygobject:3[${PYTHON_USEDEP}]
		)
	')
	gtk? (
		sys-auth/polkit
		x11-libs/gtk+:3[introspection]
	)
	sys-auth/howdy-models
"
BDEPEND="
	sys-devel/gettext
	virtual/pkgconfig
"

src_prepare() {
	default

	# Upstream skips config.ini when the build host already has one, which
	# makes the image depend on the host. Always install it; CONFIG_PROTECT
	# keeps local edits.
	sed -i "s/^if get_option('install_config') and not fs.exists(config_path)$/if get_option('install_config')/" \
		howdy/src/meson.build || die
	grep -q "^if get_option('install_config')$" howdy/src/meson.build ||
		die "the config.ini condition in howdy/src/meson.build has changed"
}

# howdy and howdy-gtk are two meson projects since 3.0.1. Runs a command
# once for each, with ${project} set.
_howdy_foreach_project() {
	local project
	for project in howdy $(usev gtk howdy-gtk); do
		local EMESON_SOURCE="${S}/${project}"
		local BUILD_DIR="${WORKDIR}/${project}-build"
		"$@"
	done
}

_howdy_configure() {
	local emesonargs=( -Dpython_path="${PYTHON}" )
	if [[ ${project} == howdy ]]; then
		# Upstream defaults to ${libdir}/security, which libpam does not
		# search on split-usr systems.
		emesonargs+=( -Dpam_dir="$(getpam_mod_dir)" )
	else
		# The polkit action lets pkexec keep DISPLAY for howdy-gtk.
		emesonargs+=( -Dwith_polkit=true )
	fi
	meson_src_configure
}

src_configure() {
	_howdy_foreach_project _howdy_configure
}

src_compile() {
	_howdy_foreach_project meson_src_compile
}

src_test() {
	_howdy_foreach_project meson_src_test
}

src_install() {
	_howdy_foreach_project meson_src_install
	# Upstream installs it rwxr--r--.
	fperms 0644 /etc/howdy/config.ini
	python_optimize "${ED}"/usr/$(get_libdir)/howdy
	if use gtk; then
		python_optimize "${ED}"/usr/$(get_libdir)/howdy-gtk
	fi
}

pkg_postinst() {
	if [[ -z ${REPLACING_VERSIONS} ]]; then
		elog "This package does not change your PAM configuration. To try howdy,"
		elog "add a face model with 'howdy add' (as root), check it with"
		elog "'howdy test', and then add a line such as"
		elog "    auth sufficient pam_howdy.so"
		elog "above the password line of the service you want in /etc/pam.d."
		elog "Keep a root shell open while you test it."
	fi
}
