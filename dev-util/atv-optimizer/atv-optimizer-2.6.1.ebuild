# Copyright 2026 Nick Andrade
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	adler2@2.0.1
	aead@0.5.2
	aes-gcm@0.10.3
	aes@0.8.4
	aho-corasick@1.1.4
	alloc-no-stdlib@2.0.4
	alloc-stdlib@0.2.2
	android_system_properties@0.1.5
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	anyhow@1.0.102
	arbitrary@1.4.2
	asn1-rs-derive@0.6.0
	asn1-rs-impl@0.2.0
	asn1-rs@0.7.2
	async-broadcast@0.7.2
	async-channel@2.5.0
	async-executor@1.14.0
	async-io@2.6.0
	async-lock@3.4.2
	async-process@2.5.0
	async-recursion@1.1.1
	async-signal@0.2.14
	async-task@4.7.1
	async-trait@0.1.89
	atk-sys@0.18.2
	atk@0.18.2
	atomic-waker@1.1.2
	autocfg@1.5.1
	axmldecoder@0.5.0
	base64@0.21.7
	base64@0.22.1
	base64ct@1.8.3
	bit-set@0.8.0
	bit-vec@0.8.0
	bit-vec@0.9.1
	bitflags@1.3.2
	bitflags@2.11.1
	bitvec@1.0.1
	block-buffer@0.10.4
	block2@0.6.2
	blocking@1.6.2
	brotli-decompressor@5.0.0
	brotli@8.0.2
	bs58@0.5.1
	bumpalo@3.20.3
	bytemuck@1.25.0
	byteorder-lite@0.1.0
	byteorder@1.5.0
	bytes@1.11.1
	cairo-rs@0.18.5
	cairo-sys-rs@0.18.2
	camino@1.2.2
	cargo-platform@0.1.9
	cargo_metadata@0.19.2
	cargo_toml@0.22.3
	cc@1.2.62
	cesu8@1.1.0
	cfb@0.7.3
	cfg-expr@0.15.8
	cfg-if@1.0.4
	cfg_aliases@0.2.1
	chacha20@0.10.1
	chrono@0.4.44
	cipher@0.4.4
	clap@4.6.6
	clap_builder@4.6.6
	clap_derive@4.6.4
	clap_lex@1.1.0
	colorchoice@1.0.5
	combine@4.6.7
	concurrent-queue@2.5.0
	const-oid@0.9.6
	cookie@0.18.1
	core-foundation-sys@0.8.7
	core-foundation@0.10.1
	core-graphics-types@0.2.0
	core-graphics@0.25.0
	cpufeatures@0.2.17
	cpufeatures@0.3.0
	crc32fast@1.5.0
	crossbeam-channel@0.5.15
	crossbeam-utils@0.8.21
	crypto-common@0.1.7
	cssparser-macros@0.6.1
	cssparser@0.36.0
	ctor-proc-macro@0.0.7
	ctor@0.8.0
	ctr@0.9.2
	curve25519-dalek-derive@0.1.1
	curve25519-dalek@4.1.3
	darling@0.14.4
	darling@0.23.0
	darling_core@0.14.4
	darling_core@0.23.0
	darling_macro@0.14.4
	darling_macro@0.23.0
	data-encoding@2.11.0
	dbus@0.9.11
	deku@0.16.0
	deku_derive@0.16.0
	der-parser@10.0.0
	der@0.7.10
	deranged@0.5.8
	derive_arbitrary@1.4.2
	derive_more-impl@2.1.1
	derive_more@2.1.1
	diff@0.1.13
	digest@0.10.7
	dirs-sys@0.4.1
	dirs-sys@0.5.0
	dirs@5.0.1
	dirs@6.0.0
	dispatch2@0.3.1
	displaydoc@0.2.6
	dlopen2@0.8.2
	dlopen2_derive@0.4.3
	dom_query@0.27.0
	dpi@0.1.2
	dtoa-short@0.3.5
	dtoa@1.0.11
	dtor-proc-macro@0.0.6
	dtor@0.3.0
	dunce@1.0.5
	dyn-clone@1.0.20
	ed25519-dalek@2.2.0
	ed25519@2.2.3
	embed-resource@3.0.9
	embed_plist@1.2.2
	endi@1.1.1
	enumflags2@0.7.12
	enumflags2_derive@0.7.12
	equivalent@1.0.2
	erased-serde@0.4.10
	errno@0.3.14
	event-listener-strategy@0.5.4
	event-listener@5.4.1
	fastrand@2.4.1
	fdeflate@0.3.7
	fiat-crypto@0.2.9
	field-offset@0.3.6
	filetime@0.2.29
	find-msvc-tools@0.1.9
	flate2@1.1.9
	flume@0.11.1
	fnv@1.0.7
	foldhash@0.1.5
	foldhash@0.2.0
	foreign-types-macros@0.2.3
	foreign-types-shared@0.3.1
	foreign-types@0.5.0
	form_urlencoded@1.2.2
	funty@2.0.0
	futures-channel@0.3.32
	futures-core@0.3.32
	futures-executor@0.3.32
	futures-io@0.3.32
	futures-lite@2.6.1
	futures-macro@0.3.32
	futures-sink@0.3.32
	futures-task@0.3.32
	futures-util@0.3.32
	gdk-pixbuf-sys@0.18.0
	gdk-pixbuf@0.18.5
	gdk-sys@0.18.2
	gdk@0.18.2
	gdkwayland-sys@0.18.2
	gdkx11-sys@0.18.2
	gdkx11@0.18.2
	generic-array@0.14.7
	getrandom@0.2.17
	getrandom@0.3.4
	getrandom@0.4.2
	ghash@0.5.1
	gio-sys@0.18.1
	gio@0.18.4
	glib-macros@0.18.5
	glib-sys@0.18.1
	glib@0.18.5
	glob@0.3.3
	gobject-sys@0.18.0
	gtk-sys@0.18.2
	gtk3-macros@0.18.2
	gtk@0.18.2
	hashbrown@0.12.3
	hashbrown@0.15.5
	hashbrown@0.17.1
	heck@0.4.1
	heck@0.5.0
	hermit-abi@0.5.2
	hex@0.4.3
	hkdf@0.12.4
	hmac@0.12.1
	html5ever@0.38.0
	http-body-util@0.1.3
	http-body@1.0.1
	http@1.4.1
	httparse@1.10.1
	hyper-rustls@0.27.9
	hyper-util@0.1.20
	hyper@1.10.0
	iana-time-zone-haiku@0.1.2
	iana-time-zone@0.1.65
	ico@0.5.0
	icu_collections@2.2.0
	icu_locale_core@2.2.0
	icu_normalizer@2.2.0
	icu_normalizer_data@2.2.0
	icu_properties@2.2.0
	icu_properties_data@2.2.0
	icu_provider@2.2.0
	id-arena@2.3.0
	ident_case@1.0.1
	idna@1.1.0
	idna_adapter@1.2.2
	if-addrs@0.15.0
	image@0.25.10
	indexmap@1.9.3
	indexmap@2.14.0
	infer@0.19.0
	inout@0.1.4
	ipnet@2.12.0
	is-docker@0.2.0
	is-wsl@0.4.0
	is_terminal_polyfill@1.70.2
	itoa@1.0.18
	javascriptcore-rs-sys@1.1.1
	javascriptcore-rs@1.1.2
	jni-macros@0.22.4
	jni-sys-macros@0.4.1
	jni-sys@0.3.1
	jni-sys@0.4.1
	jni@0.21.1
	jni@0.22.4
	js-sys@0.3.99
	json-patch@3.0.1
	jsonptr@0.6.3
	keyboard-types@0.7.0
	lazy_static@1.5.0
	leb128fmt@0.1.0
	libappindicator-sys@0.9.0
	libappindicator@0.9.0
	libc@0.2.186
	libdbus-sys@0.2.7
	libloading@0.7.4
	libm@0.2.16
	libredox@0.1.17
	linux-raw-sys@0.12.1
	litemap@0.8.2
	lock_api@0.4.14
	log@0.4.30
	lru-slab@0.1.2
	markup5ever@0.38.0
	matchers@0.2.0
	mdns-sd@0.19.2
	memchr@2.8.1
	memoffset@0.9.1
	mime@0.3.17
	minimal-lexical@0.2.1
	minisign-verify@0.2.5
	miniz_oxide@0.8.9
	mio@1.2.0
	moxcms@0.8.1
	muda@0.19.2
	ndk-sys@0.6.0+11769913
	ndk@0.9.0
	new_debug_unreachable@1.0.6
	nom@7.1.3
	nu-ansi-term@0.50.3
	num-bigint-dig@0.8.6
	num-bigint@0.4.8
	num-conv@0.2.2
	num-integer@0.1.46
	num-iter@0.1.45
	num-traits@0.2.19
	num_enum@0.7.6
	num_enum_derive@0.7.6
	objc2-app-kit@0.3.2
	objc2-cloud-kit@0.3.2
	objc2-core-data@0.3.2
	objc2-core-foundation@0.3.2
	objc2-core-graphics@0.3.2
	objc2-core-image@0.3.2
	objc2-core-location@0.3.2
	objc2-core-text@0.3.2
	objc2-encode@4.1.0
	objc2-exception-helper@0.1.1
	objc2-foundation@0.3.2
	objc2-io-surface@0.3.2
	objc2-osa-kit@0.3.2
	objc2-quartz-core@0.3.2
	objc2-ui-kit@0.3.2
	objc2-user-notifications@0.3.2
	objc2-web-kit@0.3.2
	objc2@0.6.4
	oid-registry@0.8.1
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	opaque-debug@0.3.1
	open@5.3.5
	openssl-probe@0.2.1
	option-ext@0.2.0
	ordered-stream@0.2.0
	osakit@0.3.1
	pango-sys@0.18.0
	pango@0.18.3
	parking@2.2.1
	parking_lot@0.12.5
	parking_lot_core@0.9.12
	pathdiff@0.2.3
	pem-rfc7468@0.7.0
	pem@3.0.6
	percent-encoding@2.3.2
	phf@0.13.1
	phf_codegen@0.13.1
	phf_generator@0.13.1
	phf_macros@0.13.1
	phf_shared@0.13.1
	pin-project-lite@0.2.17
	piper@0.2.5
	pkcs1@0.7.5
	pkcs8@0.10.2
	pkg-config@0.3.33
	plist@1.9.0
	png@0.17.16
	png@0.18.1
	polling@3.11.0
	polyval@0.6.2
	potential_utf@0.1.5
	powerfmt@0.2.0
	ppv-lite86@0.2.21
	precomputed-hash@0.1.1
	pretty_assertions@1.4.1
	prettyplease@0.2.37
	proc-macro-crate@1.3.1
	proc-macro-crate@2.0.2
	proc-macro-crate@3.5.0
	proc-macro-error-attr@1.0.4
	proc-macro-error@1.0.4
	proc-macro2@1.0.106
	pxfm@0.1.29
	quick-protobuf@0.8.1
	quick-xml@0.39.4
	quinn-proto@0.11.14
	quinn-udp@0.5.14
	quinn@0.11.9
	quote@1.0.45
	r-efi@5.3.0
	r-efi@6.0.0
	radium@0.7.0
	rand@0.10.2
	rand@0.8.6
	rand@0.9.4
	rand_chacha@0.3.1
	rand_chacha@0.9.0
	rand_core@0.10.1
	rand_core@0.6.4
	rand_core@0.9.5
	raw-window-handle@0.6.2
	rcgen@0.14.8
	redox_syscall@0.5.18
	redox_users@0.4.6
	redox_users@0.5.2
	ref-cast-impl@1.0.25
	ref-cast@1.0.25
	regex-automata@0.4.14
	regex-syntax@0.8.10
	regex@1.12.3
	reqwest@0.12.28
	reqwest@0.13.4
	rfd@0.16.0
	ring@0.17.14
	rsa@0.9.10
	rustc-hash@2.1.2
	rustc_version@0.4.1
	rusticata-macros@4.1.0
	rustix@1.1.4
	rustls-native-certs@0.8.4
	rustls-pki-types@1.14.1
	rustls-platform-verifier-android@0.1.1
	rustls-platform-verifier@0.7.0
	rustls-webpki@0.103.13
	rustls@0.23.40
	rustversion@1.0.22
	ryu@1.0.23
	same-file@1.0.6
	schannel@0.1.29
	schemars@0.8.22
	schemars@0.9.0
	schemars@1.2.1
	schemars_derive@0.8.22
	scopeguard@1.2.0
	security-framework-sys@2.17.0
	security-framework@3.7.0
	selectors@0.36.1
	semver@1.0.28
	serde-untagged@0.1.9
	serde@1.0.228
	serde_core@1.0.228
	serde_derive@1.0.228
	serde_derive_internals@0.29.1
	serde_json@1.0.150
	serde_repr@0.1.20
	serde_spanned@0.6.9
	serde_spanned@1.1.1
	serde_urlencoded@0.7.1
	serde_with@3.20.0
	serde_with_macros@3.20.0
	serialize-to-javascript-impl@0.1.2
	serialize-to-javascript@0.1.2
	servo_arc@0.4.3
	sha1@0.10.6
	sha2@0.10.9
	sharded-slab@0.1.7
	shlex@1.3.0
	signal-hook-registry@1.4.8
	signature@2.2.0
	simd-adler32@0.3.9
	simd_cesu8@1.1.1
	simdutf8@0.1.5
	siphasher@1.0.3
	slab@0.4.12
	smallvec@1.15.1
	socket-pktinfo@0.3.2
	socket2@0.6.3
	softbuffer@0.4.8
	soup3-sys@0.5.0
	soup3@0.5.0
	spin@0.9.8
	spki@0.7.3
	stable_deref_trait@1.2.1
	string_cache@0.9.0
	string_cache_codegen@0.6.1
	strsim@0.10.0
	strsim@0.11.1
	subtle@2.6.1
	swift-rs@1.0.7
	symlink@0.1.0
	syn@1.0.109
	syn@2.0.117
	syn@3.0.4
	sync_wrapper@1.0.2
	synstructure@0.13.2
	system-deps@6.2.2
	tao-macros@0.1.3
	tao@0.35.3
	tap@1.0.1
	tar@0.4.46
	target-lexicon@0.12.16
	tauri-build@2.6.2
	tauri-codegen@2.6.2
	tauri-macros@2.6.2
	tauri-plugin-dialog@2.7.1
	tauri-plugin-fs@2.5.1
	tauri-plugin-opener@2.5.4
	tauri-plugin-process@2.3.1
	tauri-plugin-updater@2.10.1
	tauri-plugin-window-state@2.4.1
	tauri-plugin@2.6.2
	tauri-runtime-wry@2.11.2
	tauri-runtime@2.11.2
	tauri-utils@2.9.2
	tauri-winres@0.3.6
	tauri@2.11.2
	tempfile@3.27.0
	tendril@0.5.0
	thiserror-impl@1.0.69
	thiserror-impl@2.0.18
	thiserror@1.0.69
	thiserror@2.0.18
	thread_local@1.1.9
	time-core@0.1.8
	time-macros@0.2.27
	time@0.3.47
	tinystr@0.8.3
	tinyvec@1.11.0
	tinyvec_macros@0.1.1
	tokio-macros@2.7.0
	tokio-rustls@0.26.4
	tokio-util@0.7.18
	tokio@1.52.3
	toml@0.8.2
	toml@0.9.12+spec-1.1.0
	toml@1.1.2+spec-1.1.0
	toml_datetime@0.6.3
	toml_datetime@0.7.5+spec-1.1.0
	toml_datetime@1.1.1+spec-1.1.0
	toml_edit@0.19.15
	toml_edit@0.20.2
	toml_edit@0.25.12+spec-1.1.0
	toml_parser@1.1.2+spec-1.1.0
	toml_writer@1.1.1+spec-1.1.0
	tower-http@0.6.11
	tower-layer@0.3.3
	tower-service@0.3.3
	tower@0.5.3
	tracing-appender@0.2.5
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing-log@0.2.0
	tracing-subscriber@0.3.23
	tracing@0.1.44
	tray-icon@0.23.1
	try-lock@0.2.5
	typeid@1.0.3
	typenum@1.20.0
	uds_windows@1.2.1
	unic-char-property@0.9.0
	unic-char-range@0.9.0
	unic-common@0.9.0
	unic-ucd-ident@0.9.0
	unic-ucd-version@0.9.0
	unicode-ident@1.0.24
	unicode-segmentation@1.13.2
	unicode-xid@0.2.6
	universal-hash@0.5.1
	untrusted@0.9.0
	url@2.5.8
	urlpattern@0.3.0
	utf-8@0.7.6
	utf8_iter@1.0.4
	utf8parse@0.2.2
	uuid@1.23.1
	valuable@0.1.1
	version-compare@0.2.1
	version_check@0.9.5
	vswhom-sys@0.1.3
	vswhom@0.1.0
	walkdir@2.5.0
	want@0.3.1
	wasi@0.11.1+wasi-snapshot-preview1
	wasip2@1.0.3+wasi-0.2.9
	wasip3@0.4.0+wasi-0.3.0-rc-2026-01-06
	wasm-bindgen-futures@0.4.72
	wasm-bindgen-macro-support@0.2.122
	wasm-bindgen-macro@0.2.122
	wasm-bindgen-shared@0.2.122
	wasm-bindgen@0.2.122
	wasm-encoder@0.244.0
	wasm-metadata@0.244.0
	wasm-streams@0.4.2
	wasm-streams@0.5.0
	wasmparser@0.244.0
	web-sys@0.3.99
	web-time@1.1.0
	web_atoms@0.2.4
	webkit2gtk-sys@2.0.2
	webkit2gtk@2.0.2
	webpki-root-certs@1.0.7
	webpki-roots@1.0.7
	webview2-com-macros@0.8.1
	webview2-com-sys@0.38.2
	webview2-com@0.38.2
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-util@0.1.11
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	window-vibrancy@0.6.0
	windows-collections@0.2.0
	windows-core@0.61.2
	windows-core@0.62.2
	windows-future@0.2.1
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.1.3
	windows-link@0.2.1
	windows-numerics@0.2.0
	windows-result@0.3.4
	windows-result@0.4.1
	windows-strings@0.4.2
	windows-strings@0.5.1
	windows-sys@0.45.0
	windows-sys@0.48.0
	windows-sys@0.52.0
	windows-sys@0.59.0
	windows-sys@0.60.2
	windows-sys@0.61.2
	windows-targets@0.42.2
	windows-targets@0.48.5
	windows-targets@0.52.6
	windows-targets@0.53.5
	windows-threading@0.1.0
	windows-version@0.1.7
	windows@0.61.3
	windows_aarch64_gnullvm@0.42.2
	windows_aarch64_gnullvm@0.48.5
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_gnullvm@0.53.1
	windows_aarch64_msvc@0.42.2
	windows_aarch64_msvc@0.48.5
	windows_aarch64_msvc@0.52.6
	windows_aarch64_msvc@0.53.1
	windows_i686_gnu@0.42.2
	windows_i686_gnu@0.48.5
	windows_i686_gnu@0.52.6
	windows_i686_gnu@0.53.1
	windows_i686_gnullvm@0.52.6
	windows_i686_gnullvm@0.53.1
	windows_i686_msvc@0.42.2
	windows_i686_msvc@0.48.5
	windows_i686_msvc@0.52.6
	windows_i686_msvc@0.53.1
	windows_x86_64_gnu@0.42.2
	windows_x86_64_gnu@0.48.5
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnu@0.53.1
	windows_x86_64_gnullvm@0.42.2
	windows_x86_64_gnullvm@0.48.5
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_gnullvm@0.53.1
	windows_x86_64_msvc@0.42.2
	windows_x86_64_msvc@0.48.5
	windows_x86_64_msvc@0.52.6
	windows_x86_64_msvc@0.53.1
	winnow@0.5.40
	winnow@0.7.15
	winnow@1.0.3
	winreg@0.55.0
	wit-bindgen-core@0.51.0
	wit-bindgen-rust-macro@0.51.0
	wit-bindgen-rust@0.51.0
	wit-bindgen@0.51.0
	wit-bindgen@0.57.1
	wit-component@0.244.0
	wit-parser@0.244.0
	writeable@0.6.3
	wry@0.55.1
	wyz@0.5.1
	x11-dl@2.21.0
	x11@2.21.0
	x509-parser@0.18.1
	xattr@1.6.1
	yansi@1.0.1
	yasna@0.6.0
	yoke-derive@0.8.2
	yoke@0.8.2
	zbus@5.15.0
	zbus_macros@5.15.0
	zbus_names@4.3.2
	zerocopy-derive@0.8.49
	zerocopy@0.8.49
	zerofrom-derive@0.1.7
	zerofrom@0.1.8
	zeroize@1.8.2
	zerotrie@0.2.4
	zerovec-derive@0.11.3
	zerovec@0.11.6
	zip@2.4.2
	zip@4.6.1
	zmij@1.0.21
	zopfli@0.8.3
	zvariant@5.11.0
	zvariant_derive@5.11.0
	zvariant_utils@3.3.1
"

# The workspace declares rust-version 1.81, but the locked crates the
# desktop application builds (time, image, plist, darling) need 1.88.
RUST_MIN_VER="1.88.0"

inherit cargo desktop optfeature xdg

DESCRIPTION="Debloat and tune Android TV devices over ADB"
HOMEPAGE="https://github.com/bryanroscoe/shield_optimizer"
# Upstream's licence allows building only from its unmodified tagged release
# source, fetched from its own repository: no patches, no live ebuild, and
# no mirroring. The second archive holds nothing of upstream's: it is an npm
# cache of the third-party packages in v2/package-lock.json, for linux-x64
# with glibc, so that "npm ci" runs offline.
SRC_URI="
	https://github.com/bryanroscoe/shield_optimizer/archive/refs/tags/v2-${PV}.tar.gz
		-> ${P}.tar.gz
	https://github.com/SDNick484/gentoo-nick/releases/download/${P}/${P}-npm-cache.tar.xz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/shield_optimizer-2-${PV}/v2"

# ATV-Optimizer: the application. Apache-2.0: the bundled scrcpy-server.
# MIT: the adb_client fork under vendor/.
LICENSE="ATV-Optimizer Apache-2.0 MIT"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD CDLA-Permissive-2.0
	ISC MIT MPL-2.0 Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+telemetry"
# mirror and bindist are conditions of the licence. test: "cargo test" covers
# the whole workspace, including members the licence does not let us build.
RESTRICT="mirror bindist test"

# gtk+[X,wayland]: tao links both GDK backends unconditionally
# (gdkx11-sys and gdkwayland-sys); without wayland the final link fails on
# gdk_wayland_display_get_wl_display. No Wayland session is needed to run.
RDEPEND="
	dev-libs/glib:2
	net-libs/libsoup:3.0
	net-libs/webkit-gtk:4.1
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3[X,wayland]
"
DEPEND="${RDEPEND}"
BDEPEND="
	>=net-libs/nodejs-22[npm]
	virtual/pkgconfig
"

# The endpoint of upstream's own release builds.
TELEMETRY_URL="https://atv-optimizer-telemetry.bryanroscoe.workers.dev"

src_configure() {
	# The endpoint is read at compile time. Without it the telemetry code
	# has nowhere to send to and never opens a connection.
	if use telemetry; then
		export ATVOPT_TELEMETRY_URL="${TELEMETRY_URL}"
	else
		unset ATVOPT_TELEMETRY_URL
	fi
	# Marks an upstream CI test build.
	unset ATVOPT_TEST_BUILD

	# What "tauri build" adds: serve the embedded frontend.
	local myfeatures=( tauri/custom-protocol )
	cargo_src_configure
}

src_compile() {
	local -x npm_config_cache="${WORKDIR}/npm-cache"
	local -x npm_config_update_notifier=false

	npm ci --offline --no-audit --no-fund || die
	npm run build || die

	cargo_src_compile -p atv-optimizer
}

src_install() {
	dobin "$(cargo_target_dir)/atv-optimizer"

	# Tauri looks for bundle.resources (src-tauri/tauri.conf.json) in
	# <exe>/../lib/<productName>/, whatever the libdir.
	insinto "/usr/lib/ATV Optimizer/resources"
	doins src-tauri/resources/scrcpy-server-v3.1
	doins src-tauri/resources/direct-adb-MIT-LICENSE.txt
	doins src-tauri/resources/native-discovery-MIT-LICENSES.txt

	newicon -s 32 src-tauri/icons/32x32.png ${PN}.png
	newicon -s 64 src-tauri/icons/64x64.png ${PN}.png
	newicon -s 128 src-tauri/icons/128x128.png ${PN}.png
	newicon -s 256 src-tauri/icons/128x128@2x.png ${PN}.png
	newicon -s 512 src-tauri/icons/icon.png ${PN}.png
	newicon -s scalable src-tauri/icons/source.svg ${PN}.svg

	make_desktop_entry --eapi9 ${PN} -n "ATV Optimizer" -i ${PN} \
		-c "Utility" -e "StartupWMClass=${PN}"

	dodoc src-tauri/resources/direct-adb-MIT-LICENSE.txt
	dodoc src-tauri/resources/native-discovery-MIT-LICENSES.txt
}

pkg_postinst() {
	xdg_pkg_postinst

	if use telemetry; then
		elog "USE=telemetry: this build can send anonymous device and error"
		elog "reports to upstream, as upstream's own builds do. Turn them off"
		elog "under Settings in the app, or build with USE=-telemetry to leave"
		elog "the reporting endpoint out of the binary."
	else
		elog "USE=-telemetry: this build has no reporting endpoint and sends"
		elog "no reports. The switch under Settings has no effect."
	fi
	elog
	elog "ADB over USB needs udev rules that let your user open the device,"
	elog "for example from dev-util/android-udev-rules, and that user in the"
	elog "group those rules name. ADB over the network needs neither."
	elog
	elog "Updates come through Portage. Do not use the updater in the app:"
	elog "it cannot replace a file under /usr."

	optfeature "ADB over USB with Google's platform-tools" dev-util/android-tools
}
