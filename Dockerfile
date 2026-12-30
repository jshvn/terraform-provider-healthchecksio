# The toolbox: each task operates in this image, on a laptop and in CI. Go builds the
# provider for all release platforms from this one image, because the build uses no cgo.
FROM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa
# The mount does not always contain .git, and no code reads the VCS stamp.
ENV GOFLAGS=-buildvcs=false CGO_ENABLED=0
# GoReleaser needs git for a release, and gpg to sign the checksums.
RUN apk add --no-cache git gnupg

# The acceptance tests run each CLI, GoReleaser makes the release archives, and
# golangci-lint examines the code. Each
# download agrees with the SHA256SUMS file of its release. The hash of that file is in
# this Dockerfile. Thus, one hash for each tool covers each architecture. Renovate opens a
# pull request for a new version: the comment above each version names its release
# source. No registry gives the hash. Thus, change the hash of the SHA256SUMS file in that
# pull request, or the image build fails.
# renovate: datasource=github-releases depName=hashicorp/terraform extractVersion=^v(?<version>.*)$
ARG TERRAFORM_VERSION=1.17.3
ARG TERRAFORM_SUMS=92ec4765278c56e0bdb4c2bfca371ecae68893987fc9d84df69d272e2732896b
# renovate: datasource=github-releases depName=opentofu/opentofu extractVersion=^v(?<version>.*)$
ARG TOFU_VERSION=1.13.13
ARG TOFU_SUMS=f4549fb464a51df939e19c3128f14ee756f9fc75af9bf9a7eadfeef56181bcd6
# renovate: datasource=github-releases depName=goreleaser/goreleaser extractVersion=^v(?<version>.*)$
ARG GORELEASER_VERSION=2.20.7
ARG GORELEASER_SUMS=8eb18c440a5009e9c2c5961e1f227f482fe3e91e26e55665f2af6772beec40df
# renovate: datasource=github-releases depName=golangci/golangci-lint extractVersion=^v(?<version>.*)$
ARG GOLANGCI_LINT_VERSION=2.15.0
ARG GOLANGCI_LINT_SUMS=364f56cb7ef4555e42bb1754b432b0f40bd914477d962c5888c8a8b5378ce8b6

RUN set -eu; \
    case "$(apk --print-arch)" in \
      x86_64)  arch=amd64; grarch=x86_64 ;; \
      aarch64) arch=arm64; grarch=arm64 ;; \
      *) echo "unsupported architecture: $(apk --print-arch)" >&2; exit 1 ;; \
    esac; \
    cd /tmp; \
    get() { url=$1; sums=$2; hash=$3; file=$4; \
      wget -q -O "$sums" "${url%/*}/$sums"; \
      echo "$hash  $sums" | sha256sum -c -; \
      wget -q -O "$file" "$url"; \
      grep " $file\$" "$sums" | sha256sum -c -; }; \
    get "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_${arch}.zip" \
      "terraform_${TERRAFORM_VERSION}_SHA256SUMS" "$TERRAFORM_SUMS" "terraform_${TERRAFORM_VERSION}_linux_${arch}.zip"; \
    unzip -q -o "terraform_${TERRAFORM_VERSION}_linux_${arch}.zip" terraform -d /usr/local/bin; \
    get "https://github.com/opentofu/opentofu/releases/download/v${TOFU_VERSION}/tofu_${TOFU_VERSION}_linux_${arch}.tar.gz" \
      "tofu_${TOFU_VERSION}_SHA256SUMS" "$TOFU_SUMS" "tofu_${TOFU_VERSION}_linux_${arch}.tar.gz"; \
    tar -xzf "tofu_${TOFU_VERSION}_linux_${arch}.tar.gz" -C /usr/local/bin tofu; \
    get "https://github.com/goreleaser/goreleaser/releases/download/v${GORELEASER_VERSION}/goreleaser_Linux_${grarch}.tar.gz" \
      checksums.txt "$GORELEASER_SUMS" "goreleaser_Linux_${grarch}.tar.gz"; \
    tar -xzf "goreleaser_Linux_${grarch}.tar.gz" -C /usr/local/bin goreleaser; \
    get "https://github.com/golangci/golangci-lint/releases/download/v${GOLANGCI_LINT_VERSION}/golangci-lint-${GOLANGCI_LINT_VERSION}-linux-${arch}.tar.gz" \
      "golangci-lint-${GOLANGCI_LINT_VERSION}-checksums.txt" "$GOLANGCI_LINT_SUMS" "golangci-lint-${GOLANGCI_LINT_VERSION}-linux-${arch}.tar.gz"; \
    tar -xzf "golangci-lint-${GOLANGCI_LINT_VERSION}-linux-${arch}.tar.gz" -C /usr/local/bin --strip-components=1 \
      "golangci-lint-${GOLANGCI_LINT_VERSION}-linux-${arch}/golangci-lint"; \
    rm -rf /tmp/*; \
    terraform version; tofu version; goreleaser --version | head -1; golangci-lint version
