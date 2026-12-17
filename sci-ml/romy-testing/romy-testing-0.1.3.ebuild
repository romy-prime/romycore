# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake git-r3 go-module systemd tmpfiles xdg

DESCRIPTION="Romy unified AI application core and Qt 6 Manager (local hive agent validation build)"
HOMEPAGE="https://github.com/romy-prime/romy"

EGIT_REPO_URI="https://github.com/romy-prime/romy.git"
EGIT_BRANCH="feature/agent-truth-status-face"
EGIT_COMMIT="eb4643f0a4156b76442795cb844e21e8627d58b6"
EGIT_MIN_CLONE_TYPE="single"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

IUSE="+cinema +gui +systemd +test"

# The testing build installs the same files as sci-ml/romy.
RDEPEND="
	!sci-ml/romy
	dev-db/sqlite:3
	cinema? (
		app-accessibility/espeak-ng
		media-libs/rubberband
		media-sound/sox
		media-video/ffmpeg
		net-misc/yt-dlp
	)
	gui? (
		>=dev-qt/qtbase-6.4:6[gui,network,widgets]
	)
	systemd? (
		sys-apps/systemd
	)
"
DEPEND="${RDEPEND}"
BDEPEND="
	>=dev-lang/go-1.23
	gui? (
		>=dev-build/cmake-3.21
	)
"

CMAKE_USE_DIR="${S}/manager"

src_unpack() {
	git-r3_src_unpack
}

src_prepare() {
	if use gui; then
		cmake_src_prepare
	else
		default
	fi
}

src_configure() {
	if use gui; then
		local mycmakeargs=(
			-DROMY_MANAGER_BUILD_TESTS=OFF
		)
		cmake_src_configure
	fi
}

src_compile() {
	# The dedicated testing package runs the complete Go suite when test is enabled.
	# It also builds the same Core, CLI and local code-agent binaries as production.
	if use test; then
		# Export explicitly so the Go test process and child processes inherit this.
		# Hardware inventory still reads PCI/DRM sysfs; vendor utilities stay sandboxed.
		export ROMY_SKIP_HARDWARE_RUNTIME_PROBES=1
		ego test ./... || die "Romy Go test suite failed"
		unset ROMY_SKIP_HARDWARE_RUNTIME_PROBES
	fi

	ego build -trimpath -o "${T}/romy-core" ./cmd/romy
	ego build -trimpath -o "${T}/romyctl" ./cmd/romyctl
	ego build -trimpath -o "${T}/romy-live-dub" ./cmd/romy-live-dub
	ego build -trimpath -o "${T}/romy-store-migrate" ./cmd/romy-store-migrate
	ego build -trimpath -o "${T}/romy-provision" ./cmd/romy-provision
	ego build -trimpath -o "${T}/romy-code-agent" ./cmd/romy-code-agent

	if use gui; then
		cmake_src_compile
	fi
}

src_install() {
	dobin "${T}/romy-core"
	dobin "${T}/romyctl"
	dobin "${T}/romy-live-dub"
	dobin "${T}/romy-store-migrate"
	dobin "${T}/romy-provision"
	dobin "${T}/romy-code-agent"

	insinto /usr/share/polkit-1/actions
	doins packaging/polkit/org.romyprime.provision.policy

	if use gui; then
		cmake_src_install
	fi

	if use systemd; then
		systemd_dounit packaging/systemd/romy.service

		insinto /usr/lib/sysusers.d
		doins packaging/systemd/sysusers.d/romycore.conf

		newtmpfiles packaging/systemd/tmpfiles.d/romycore.conf romycore-testing.conf
	fi

	dodoc README.md api/openapi.yaml
	dodoc -r docs
}

pkg_postinst() {
	xdg_pkg_postinst

	if use systemd; then
		tmpfiles_process romycore-testing.conf
	fi

	einfo "Romy testing build installed from agent-validation commit ${EGIT_COMMIT}."
	einfo "Romy-Face reports executed tool events, pending approvals and server-verified work states."
	einfo "The build includes durable agent jobs, workspace execution and multi-GPU VRAM accounting."
	einfo "Live GPU runtime probes are skipped during package tests only; installed Romy probes normally."
	einfo "Default loopback listener: http://127.0.0.1:8092/ (Romy-Face at /, API at /api/v1)."
}
