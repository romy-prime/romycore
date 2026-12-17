# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake git-r3 go-module systemd tmpfiles xdg

DESCRIPTION="Romy unified AI application core, CLI, embedded Romy-Face UI and Qt 6 Manager"
HOMEPAGE="https://github.com/romy-prime/romy"

EGIT_REPO_URI="https://github.com/romy-prime/romy.git"
EGIT_BRANCH="main"

LICENSE="MIT"
SLOT="0"
KEYWORDS=""

IUSE="+cinema +gui +systemd test"
RESTRICT="!test? ( test )"

RDEPEND="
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
		# The production package keeps the optional test flag independent of
		# QtBase's test USE flag. Manager unit tests are not built here.
		local mycmakeargs=(
			-DROMY_MANAGER_BUILD_TESTS=OFF
		)
		cmake_src_configure
	fi
}

src_compile() {
	# Go Core embeds web/ (Romy-Face) directly via go:embed and uses stdlib only.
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

src_test() {
	# Portage runs this phase only with FEATURES=test; USE=test opts in.
	ego test ./...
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

		newtmpfiles packaging/systemd/tmpfiles.d/romycore.conf romycore.conf
	fi

	dodoc README.md api/openapi.yaml
	dodoc -r docs
}

pkg_postinst() {
	xdg_pkg_postinst

	if use systemd; then
		tmpfiles_process romycore.conf
	fi

	einfo "Romy Core installs /usr/bin/romy-core (with embedded Romy-Face UI),"
	einfo "/usr/bin/romyctl, and /usr/bin/romy-store-migrate."
	if use gui; then
		einfo "RomyCore native interface installed at /usr/bin/romy-manager."
	fi
	einfo "Default loopback listener: http://127.0.0.1:8092/ (Romy-Face at /, API at /api/v1)."
	if use systemd; then
		einfo "Review /usr/share/doc/${PF}/docs/systemd-installation.md before enabling romy.service."
	fi
}
