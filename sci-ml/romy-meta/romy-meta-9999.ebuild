# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Meta package for the Romy unified local AI application stack"
HOMEPAGE="https://github.com/romy-prime/romy"

LICENSE="metapackage"
SLOT="0"
KEYWORDS=""

IUSE="+gui llama-cpp +ollama +systemd"

RDEPEND="
	~sci-ml/romy-${PV}[gui?,systemd?]
	llama-cpp? (
		sci-ml/romy-llama-cpp
	)
	ollama? (
		virtual/ollama
	)
"
