# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
ROCM_VERSION=10.1  # controls AMDGPU_TARGETS
ROCM_MIN_VERSION=6.1  # ggml/src/ggml-hip/CMakeLists.txt

inherit cmake cuda flag-o-matic git-r3 python-any-r1 rocm toolchain-funcs

DESCRIPTION="Romy-maintained llama.cpp inference engine and llama-server"
HOMEPAGE="https://github.com/ggml-org/llama.cpp"

# The Portage atom is romy-llama-cpp; upstream source and binaries remain llama.cpp.
MY_PN="llama.cpp"
MY_P="${MY_PN}-${PV}"
EGIT_CHECKOUT_DIR="${WORKDIR}/${MY_P}"
S="${EGIT_CHECKOUT_DIR}"
EGIT_REPO_URI="https://github.com/ggml-org/llama.cpp.git"
EGIT_BRANCH="master"
EGIT_MIN_CLONE_TYPE="single"

LICENSE="MIT"
SLOT="0"
KEYWORDS=""

X86_CPU_FLAGS=(
	amx_bf16
	amx_int8
	amx_tile
	avx
	avx_vnni
	avx2
	avx512_bf16
	avx512bw
	avx512f
	avx512vbmi
	avx512_vnni
	bmi2
	fma3
	f16c
	sse4_2
)
CPU_FLAGS=( "${X86_CPU_FLAGS[@]/#/cpu_flags_x86_}" )
IUSE="blas ${CPU_FLAGS[*]} cuda examples flexiblas opencl +openmp rocm rpc +ssl test vulkan"

REQUIRED_USE="
	flexiblas? ( blas )
	rocm? ( ${ROCM_REQUIRED_USE} )
"

unset X86_CPU_FLAGS CPU_FLAGS

RESTRICT="!test? ( test )"

# Libraries and headers install under private /usr/lib64/llama.cpp and
# /usr/include/llama.cpp with RPATH so this package coexists cleanly with
# sci-ml/ggml and sci-ml/romy-ggml.
RDEPEND="
	blas? ( virtual/cblas[flexiblas=] )
	cuda? (
		dev-util/nvidia-cuda-toolkit:=
	)
	opencl? (
		dev-libs/opencl-icd-loader
	)
	rocm? (
		>=dev-util/hip-${ROCM_MIN_VERSION}:=
		>=sci-libs/hipBLAS-${ROCM_MIN_VERSION}:=
		>=sci-libs/rocBLAS-${ROCM_MIN_VERSION}:=
	)
	ssl? ( dev-libs/openssl:= )
	vulkan? ( media-libs/vulkan-loader )
"
DEPEND="${RDEPEND}
	opencl? ( dev-util/opencl-headers )
	vulkan? (
		dev-util/spirv-headers
		dev-util/vulkan-headers
	)
"
BDEPEND="
	opencl? ( ${PYTHON_DEPS} )
	vulkan? ( media-libs/shaderc )
"

DOCS=( AUTHORS CONTRIBUTING.md README.md SECURITY.md )

pkg_pretend() {
	[[ ${MERGE_TYPE} != binary ]] && use openmp && tc-check-openmp
}

pkg_setup() {
	if use opencl; then
		python-any-r1_pkg_setup
	fi

	[[ ${MERGE_TYPE} != binary ]] && use openmp && tc-check-openmp
}

src_prepare() {
	cmake_src_prepare

	if use cuda; then
		cuda_src_prepare
		filter-lto # bug 983121
	fi
}

src_configure() {
	local build_num build_commit
	build_num="$(git -C "${S}" rev-list --count HEAD 2>/dev/null || echo 0)"
	build_commit="$(git -C "${S}" rev-parse --short HEAD 2>/dev/null || echo unknown)"

	local mycmakeargs=(
		-DLLAMA_BUILD_NUMBER="${build_num}"
		-DLLAMA_BUILD_COMMIT="${build_commit}"
		-DLLAMA_BUILD_SERVER=ON
		-DLLAMA_BUILD_EXAMPLES=$(usex examples)
		-DLLAMA_BUILD_TESTS=$(usex test)
		-DLLAMA_TESTS_INSTALL=OFF
		# Romy-Face provides the web UI; keep llama-server headless with no external UI bundle fetch.
		-DLLAMA_BUILD_UI=OFF
		-DLLAMA_USE_PREBUILT_UI=OFF
		-DLLAMA_CURL=OFF
		-DLLAMA_OPENSSL=$(usex ssl)

		# Isolate private llama.cpp/ggml shared libraries from system sci-ml/ggml and sci-ml/romy-ggml.
		-DBUILD_SHARED_LIBS=ON
		-DCMAKE_INSTALL_INCLUDEDIR="include/${MY_PN}"
		-DCMAKE_INSTALL_LIBDIR="$(get_libdir)/${MY_PN}"
		-DCMAKE_INSTALL_RPATH="\$ORIGIN/../$(get_libdir)/${MY_PN};\$ORIGIN"

		# Dynamically loadable GGML backends allow CUDA, ROCm, Vulkan, and CPU to coexist.
		-DGGML_BACKEND_DL=ON
		-DGGML_BACKEND_DIR="${EPREFIX}/usr/$(get_libdir)/${MY_PN}"
		-DGGML_NATIVE=OFF
		-DGGML_HIP_MMQ_MFMA=OFF
		-DGGML_LTO=OFF
		-DGGML_CCACHE=OFF

		# CPU Flags
		-DGGML_AMX_BF16=$(usex cpu_flags_x86_amx_bf16)
		-DGGML_AMX_INT8=$(usex cpu_flags_x86_amx_int8)
		-DGGML_AMX_TILE=$(usex cpu_flags_x86_amx_tile)
		-DGGML_AVX=$(usex cpu_flags_x86_avx)
		-DGGML_AVX_VNNI=$(usex cpu_flags_x86_avx_vnni)
		-DGGML_AVX2=$(usex cpu_flags_x86_avx2)
		-DGGML_AVX512_BF16=$(usex cpu_flags_x86_avx512_bf16)
		-DGGML_AVX512_VBMI=$(usex cpu_flags_x86_avx512vbmi)
		-DGGML_AVX512_VNNI=$(usex cpu_flags_x86_avx512_vnni)
		-DGGML_BMI2=$(usex cpu_flags_x86_bmi2)
		-DGGML_FMA=$(usex cpu_flags_x86_fma3)
		-DGGML_F16C=$(usex cpu_flags_x86_f16c)
		-DGGML_SSE42=$(usex cpu_flags_x86_sse4_2)

		# Accelerator Backends
		-DGGML_BLAS=$(usex blas)
		-DGGML_CUDA=$(usex cuda)
		-DGGML_HIP=$(usex rocm)
		-DGGML_OPENCL=$(usex opencl)
		-DGGML_OPENMP=$(usex openmp)
		-DGGML_RPC=$(usex rpc)
		-DGGML_VULKAN=$(usex vulkan)
	)

	if use cpu_flags_x86_avx512f || use cpu_flags_x86_avx512bw; then
		mycmakeargs+=( -DGGML_AVX512=ON )
	else
		mycmakeargs+=( -DGGML_AVX512=OFF )
	fi

	if use blas; then
		if use flexiblas; then
			mycmakeargs+=( -DGGML_BLAS_VENDOR=FlexiBLAS )
		else
			mycmakeargs+=(
				-DGGML_BLAS_VENDOR=Generic
				-DBLA_PREFER_PKGCONFIG=ON
				-DBLA_PKGCONFIG_BLAS=cblas
			)
		fi
	fi

	if use cuda; then
		cuda_add_sandbox -w
		addpredict "/dev/char/"
		cuda_sanitize
		mycmakeargs+=(
			-DCMAKE_CUDA_FLAGS="${NVCCFLAGS}"
		)
	fi

	if use rocm; then
		mycmakeargs+=(
			-DGPU_TARGETS="$(get_amdgpu_flags)"
			-DCMAKE_HIP_FLAGS="$(test-flags-HIPCXX ${CXXFLAGS})"
			-DCMAKE_HIP_FLAGS_${CMAKE_BUILD_TYPE^^}=
		)
	fi

	cmake_src_configure
}

src_test() {
	local CMAKE_SKIP_TESTS=(
		test-download-model
		test-arg-parser
		test-conversion-fp8
		test-kv-cache-scales
	)
	cmake_src_test
}

pkg_postinst() {
	elog "Installed llama.cpp binaries including /usr/bin/llama-server and /usr/bin/llama-cli."
	elog "Private GGML/llama.cpp libraries are isolated under /usr/$(get_libdir)/${MY_PN}"
	elog "so sci-ml/romy-llama-cpp coexists cleanly with sci-ml/ggml and sci-ml/romy-ggml."
	elog "Place GGUF models in your Romy llama.cpp store (see 'romyctl models gguf') and"
	elog "register a managed runtime in Romy-Manager or with 'romyctl runtime register'."
}
