# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit autotools systemd udev

DESCRIPTION="Qualcomm FastRPC userspace library and DSP daemons (Hexagon NPU/DSP access)"
HOMEPAGE="https://github.com/quic/fastrpc"
SRC_URI="https://github.com/quic/fastrpc/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="BSD-3-Clause-Clear"
SLOT="0"
KEYWORDS="~arm64"

DEPEND="
	dev-libs/libbsd
	dev-libs/libyaml
	sys-kernel/linux-headers
"
RDEPEND="
	${DEPEND}
	acct-group/fastrpc
	sys-apps/acl
	sys-firmware/hexagon-dsp-binaries
"
BDEPEND="virtual/pkgconfig"

# fastrpc_test ships prebuilt Hexagon DSP skeletons (not host ELF)
QA_PREBUILT="usr/share/fastrpc_test/*"

src_prepare() {
	default
	eautoreconf
}

src_configure() {
	local myeconfargs=(
		--with-systemdsystemunitdir="$(systemd_get_systemunitdir)"
		--with-udevrulesdir="$(get_udevdir)/rules.d"
		--with-sysusersdir="${EPREFIX}/usr/lib/sysusers.d"
	)
	econf "${myeconfargs[@]}"
}

src_install() {
	default
	find "${ED}" -name '*.la' -delete || die
	# the group comes from acct-group/fastrpc
	rm -f "${ED}/usr/lib/sysusers.d/fastrpc.conf" || die
	dostrip -x /usr/share/fastrpc_test
	rmdir --ignore-fail-on-non-empty "${ED}/usr/lib/sysusers.d" 2>/dev/null
}

pkg_postinst() {
	udev_reload
	elog "Add users that need DSP/NPU access to the 'fastrpc' group."
	elog "The udev rules start the cdsprpcd/adsprpcd daemons via systemd."
	elog "DSP binaries are chosen by machine name from /usr/share/qcom/conf.d;"
	elog "if your laptop is not listed there, add a YAML file (see"
	elog "sys-firmware/hexagon-dsp-binaries)."
}

pkg_postrm() {
	udev_reload
}
