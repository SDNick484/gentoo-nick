# Copyright 2020-2025 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..15} )
inherit cmake flag-o-matic git-r3 python-any-r1

DESCRIPTION="The open source OpenXR runtime, with a driver for side by side XR glasses"
HOMEPAGE="https://monado.dev https://github.com/SDNick484/monado"
EGIT_REPO_URI="https://github.com/SDNick484/monado.git"
EGIT_BRANCH="main"

LICENSE="Boost-1.0"
SLOT="0"
# Live ebuild: no KEYWORDS. Accept it with ** in package.accept_keywords.
IUSE="dbus gstreamer opencv +opengl psvr sdl systemd uvc vive +vulkan wayland +X"
# Without Vulkan there is no compositor, so CMake silently leaves out the
# OpenXR runtime and monado-service. CMake refuses SDL without OpenGL.
REQUIRED_USE="
	vulkan
	sdl? ( opengl )
"

# TODO: OpenHMD, percetto?, libsurvive?
DEPEND="
	media-libs/mesa[egl(+)]
	media-libs/libjpeg-turbo:=
	dev-cpp/eigen:3
	virtual/libusb:=
	virtual/libudev
	media-libs/libv4l
	dev-libs/libbsd
	dev-libs/cJSON
	wayland? (
		dev-libs/wayland
		dev-libs/wayland-protocols
		x11-libs/libdrm
	)
	X? (
		x11-libs/libX11
		x11-libs/libXrandr
		x11-libs/libxcb
	)
	vulkan? (
		media-libs/vulkan-loader
		dev-util/vulkan-headers
	)
	opengl? ( virtual/opengl[X?] )
	opencv? ( media-libs/opencv:= )
	dbus? ( sys-apps/dbus )
	systemd? ( sys-apps/systemd:= )
	uvc? ( media-libs/libuvc )
	sdl? ( media-libs/libsdl2 )
	gstreamer? (
		media-libs/gstreamer
		media-libs/gst-plugins-base
	)
	psvr? ( dev-libs/hidapi )
	vive? ( virtual/zlib:= )
"
RDEPEND="${DEPEND}"
# glslangValidator compiles the compositor's shaders, and Python generates
# sources at build time.
BDEPEND="
	${PYTHON_DEPS}
	dev-util/glslang
	virtual/pkgconfig
	wayland? ( dev-util/wayland-scanner )
"

src_configure() {
	local mycmakeargs=(
		-DPython3_EXECUTABLE="${PYTHON}"

		-DXRT_HAVE_WAYLAND=$(usex wayland)
		-DXRT_HAVE_XLIB=$(usex X)
		-DXRT_HAVE_XRANDR=$(usex X)
		-DXRT_HAVE_XCB=$(usex X)

		-DXRT_HAVE_VULKAN=$(usex vulkan)
		-DXRT_HAVE_OPENGL=$(usex opengl)
		-DXRT_HAVE_OPENGLES=$(usex opengl)
		# GLX needs Xlib. With USE=X, CMake enables it by itself.
		$(usev !X -DXRT_HAVE_OPENGL_GLX=OFF)
		-DXRT_HAVE_EGL=$(usex opengl)
		-DXRT_HAVE_LIBBSD=ON
		-DXRT_HAVE_SYSTEMD=$(usex systemd)
		-DXRT_INSTALL_SYSTEMD_UNIT_FILES=$(usex systemd)

		-DXRT_HAVE_LIBUSB=ON
		-DXRT_HAVE_JPEG=ON
		-DXRT_HAVE_OPENCV=$(usex opencv)
		-DXRT_HAVE_LIBUVC=$(usex uvc)
		-DXRT_HAVE_SDL2=$(usex sdl)
		-DXRT_HAVE_SYSTEM_CJSON=ON
		-DXRT_HAVE_GST=$(usex gstreamer)
		-DXRT_HAVE_PERCETTO=OFF
		# Hand tracking needs onnxruntime, which ::gentoo does not have.
		-DXRT_HAVE_ONNXRUNTIME=OFF

		-DXRT_BUILD_DRIVER_SBS_GLASSES=ON
		-DXRT_BUILD_DRIVER_PSVR=$(usex psvr)
		-DXRT_BUILD_DRIVER_VIVE=$(usex vive)
		-DXRT_BUILD_DRIVER_OHMD=OFF
		-DXRT_BUILD_DRIVER_HANDTRACKING=OFF
		-DXRT_BUILD_DRIVER_DAYDREAM=$(usex dbus)
		-DXRT_BUILD_DRIVER_ARDUINO=$(usex dbus)
		-DXRT_BUILD_DRIVER_ILLIXR=OFF
		-DXRT_BUILD_DRIVER_ULV2=OFF

		-DXRT_BUILD_DRIVER_SURVIVE=OFF
		-DXRT_BUILD_DRIVER_QWERTY=$(usex sdl)
	)

	# Causes Werror-incompatible-pointer-types-discards-qualifiers
	# with some string literals used in struct initialization
	filter-flags -Wwrite-strings

	cmake_src_configure
}

pkg_postinst() {
	elog "Games reach Monado through an OpenXR loader: media-libs/openxr-loader"
	elog "from the guru overlay. The runtime manifest to give them is"
	elog "${EROOT}/usr/share/openxr/1/openxr_monado.json"
}
