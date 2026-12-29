# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

COMMIT="3026fedc26745ba64e35591fede0e72be1347bfc"

DESCRIPTION="Qualcomm Hexagon DSP-side binaries (fastrpc shells, libraries) for FastRPC"
HOMEPAGE="https://github.com/linux-msm/hexagon-dsp-binaries"
SRC_URI="https://github.com/linux-msm/hexagon-dsp-binaries/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="MIT qcom-hexagon-dsp-1 qcom-hexagon-dsp-2"
SLOT="0"
KEYWORDS="~arm64"

# Prebuilt DSP (Hexagon) ELF files: not host binaries
RESTRICT="strip"
QA_PREBUILT="*"

src_prepare() {
	default
	# Experiment: use the CDSP.HT.2.9.c1-00082 binaries (closest to the
	# 00079 firmware loaded on the OmniBook) instead of upstream's 00094.
	sed -i 's/CDSP\.HT\.2\.9\.c1-00094-HAMOA-1/CDSP.HT.2.9.c1-00082-HAMOA-1/' config.txt || die
	grep -q 'c1-00082-HAMOA-1' config.txt || die "config.txt edit failed"
}

src_compile() {
	:
}

src_install() {
	emake DESTDIR="${D}" prefix="${EPREFIX}/usr" install
	dostrip -x /usr/share/qcom
}

pkg_postinst() {
	elog "Binaries must match the DSP firmware revision in linux-firmware."
	elog "Machine -> directory mappings are in ${EROOT}/usr/share/qcom/conf.d/."
	elog "For a laptop not listed there, add e.g. conf.d/local-mylaptop.yaml:"
	elog "  machines:"
	elog "    \"<contents of /proc/device-tree/model>\":"
	elog "      DSP_LIBRARY_PATH: x1e80100/Qualcomm/Hamoa-IoT-EVK/dsp"
}
