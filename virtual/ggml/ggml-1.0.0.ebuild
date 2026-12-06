# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Virtual for a GGML implementation with ABI subslot 1.0.0"
SLOT="0/1.0.0"
KEYWORDS="~amd64 ~arm64"
IUSE="blas flexiblas cpu_flags_x86_amx_bf16 cpu_flags_x86_amx_int8 cpu_flags_x86_amx_tile cpu_flags_x86_avx cpu_flags_x86_avx_vnni cpu_flags_x86_avx2 cpu_flags_x86_avx512_bf16 cpu_flags_x86_avx512bw cpu_flags_x86_avx512f cpu_flags_x86_avx512vbmi cpu_flags_x86_avx512_vnni cpu_flags_x86_bmi2 cpu_flags_x86_fma3 cpu_flags_x86_f16c cpu_flags_x86_sse4_2 cuda opencl openmp rocm vulkan"

RDEPEND="
	|| (
		sci-ml/romy-ggml:0/1.0.0[blas?,flexiblas?,cpu_flags_x86_amx_bf16?,cpu_flags_x86_amx_int8?,cpu_flags_x86_amx_tile?,cpu_flags_x86_avx?,cpu_flags_x86_avx_vnni?,cpu_flags_x86_avx2?,cpu_flags_x86_avx512_bf16?,cpu_flags_x86_avx512bw?,cpu_flags_x86_avx512f?,cpu_flags_x86_avx512vbmi?,cpu_flags_x86_avx512_vnni?,cpu_flags_x86_bmi2?,cpu_flags_x86_fma3?,cpu_flags_x86_f16c?,cpu_flags_x86_sse4_2?,cuda?,opencl?,openmp?,rocm?,vulkan?]
		sci-ml/ggml:0/1.0.0[blas?,flexiblas?,cpu_flags_x86_amx_bf16?,cpu_flags_x86_amx_int8?,cpu_flags_x86_amx_tile?,cpu_flags_x86_avx?,cpu_flags_x86_avx_vnni?,cpu_flags_x86_avx2?,cpu_flags_x86_avx512_bf16?,cpu_flags_x86_avx512bw?,cpu_flags_x86_avx512f?,cpu_flags_x86_avx512vbmi?,cpu_flags_x86_avx512_vnni?,cpu_flags_x86_bmi2?,cpu_flags_x86_fma3?,cpu_flags_x86_f16c?,cpu_flags_x86_sse4_2?,cuda?,opencl?,openmp?,rocm?,vulkan?]
	)
"
