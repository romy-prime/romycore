# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Virtual to depend on a supported Ollama implementation"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="|| ( sci-ml/romy-ollama sci-ml/ollama )"
