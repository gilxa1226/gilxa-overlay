# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module shell-completion

DESCRIPTION="Kubernetes IN Docker - run local Kubernetes clusters using container nodes"
HOMEPAGE="https://kind.sigs.k8s.io/ https://github.com/kubernetes-sigs/kind"
SRC_URI="
	https://github.com/kubernetes-sigs/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://dev.gentoo.org/~YOURNICK/distfiles/${P}-deps.tar.xz
"

LICENSE="Apache-2.0"
# Dependent licenses (generate with e.g. `go-licenses` / by inspecting the deps tarball)
LICENSE+=" BSD BSD-2 ISC MIT MPL-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

# Tests spin up real clusters and need a running container runtime
RESTRICT="test"

RDEPEND="|| (
	app-containers/docker
	app-containers/podman
)"
# kubectl is not required to run kind, but is almost always wanted with it
PDEPEND="sys-cluster/kubectl"

src_compile() {
	local ldflags="-s -w"
	ego build \
		-trimpath \
		-mod=readonly \
		-ldflags "${ldflags}" \
		-o bin/kind .

	# Shell completions
	bin/kind completion bash > kind.bash || die
	bin/kind completion zsh  > kind.zsh  || die
	bin/kind completion fish > kind.fish || die
}

src_install() {
	dobin bin/kind

	newbashcomp kind.bash kind
	newzshcomp kind.zsh _kind
	newfishcomp kind.fish kind.fish

	dodoc README.md
}

