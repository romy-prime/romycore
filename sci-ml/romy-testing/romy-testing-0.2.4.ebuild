# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake git-r3 go-module systemd tmpfiles xdg

DESCRIPTION="Romy unified AI application core and Qt 6 Manager (single resource-list workflow testing build)"
HOMEPAGE="https://github.com/romy-prime/romy"

EGIT_REPO_URI="https://github.com/romy-prime/romy.git"
EGIT_BRANCH="refactor/manager-single-control-home"
EGIT_COMMIT="8ed42f95df36f0977d369404c8006f4cbc328904"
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
	# All hardware runtime utilities must honor this flag during the Go tests.
	# Inventory uses passive sysfs only; vendor probes remain available at runtime.
	if use test; then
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

	einfo "Romy single-list Manager testing build installed from ${EGIT_COMMIT}."
	einfo "Models, tools, installed inventory, downloads, pipeline fit, assignments, compute pipes and local imports share one resource list."
	einfo "Right-click a resource for its state-appropriate install, cancel, remove, assign, unassign, start/stop or ownership actions."
	einfo "Romy-Face reports task progress in context; system-level service administration remains in Manager."
	einfo "Default loopback listener: http://127.0.0.1:8092/ (Romy-Face at /, API at /api/v1)."
}
