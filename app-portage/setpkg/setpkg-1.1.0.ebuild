# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..14} )

inherit bash-completion-r1 python-single-r1

DESCRIPTION="CLI utility for managing /etc/portage/package.* entries"
HOMEPAGE="https://wiki.gentoo.org/wiki//etc/portage"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64 ~amd64"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="${PYTHON_DEPS}"

S="${WORKDIR}"

src_install() {
	python_doscript "${FILESDIR}/setpkg"
	newbashcomp "${FILESDIR}/setpkg.bash-completion" setpkg
}
