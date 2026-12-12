#!/usr/bin/env bash
# Point Formula/<name>.rb or Casks/<name>.rb at a released tag: new version/url + sha256 of
# the real tarball. Usage: ./bump.sh green 0.2.0   (the GitHub release v0.2.0 must already exist)
set -euo pipefail

name=${1:?usage: $0 <formula|cask> <version>}
ver=${2:?usage: $0 <formula|cask> <version>}
ver=${ver#v}
[[ ${name} =~ ^[a-z0-9-]+$ ]] || {
  echo "bad formula name: ${name}" >&2; exit 1
}
[[ ${ver} =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
  echo "bad version: ${ver} (want X.Y.Z)" >&2; exit 1
}

cd "$(dirname "$0")"
f=Formula/${name}.rb
[[ -f ${f} ]] || f=Casks/${name}.rb
[[ -f ${f} ]] || {
  echo "no Formula/${name}.rb or Casks/${name}.rb" >&2; exit 1
}

old_url=$(sed -n 's/^  url "\(.*\)"$/\1/p' "${f}")
old_url=${old_url//'#{version}'/${ver}} # casks interpolate their version stanza
[[ ${old_url} == */v*.tar.gz ]] || {
  echo "unexpected url in ${f}: ${old_url}" >&2; exit 1
}
new_url="${old_url%/v*}/v${ver}.tar.gz"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "${tmp}/src.tar.gz" "${new_url}" || {
  echo "cannot download ${new_url} (release tagged?)" >&2; exit 1
}

# The formula's version comes from the tag, `--version` from the source: they must agree.
# Rust: Cargo.toml. Swift: `public let version = "X.Y.Z"` in Sources/<target>/Version.swift.
tar -tzf "${tmp}/src.tar.gz" >"${tmp}/files"
if toml=$(grep -m1 '^[^/]*/Cargo.toml$' "${tmp}/files")
then
  file=${toml}
  src_ver=$(tar -xzOf "${tmp}/src.tar.gz" "${file}" | sed -n 's/^version = "\(.*\)"$/\1/p' | head -1)
elif swift=$(grep -m1 '^[^/]*/Sources/[^/]*/Version.swift$' "${tmp}/files")
then
  file=${swift}
  src_ver=$(tar -xzOf "${tmp}/src.tar.gz" "${file}" | sed -n 's/^public let version = "\(.*\)"$/\1/p' | head -1)
else
  echo "no Cargo.toml or Sources/*/Version.swift in ${new_url}" >&2; exit 1
fi
[[ ${src_ver} == "${ver}" ]] || {
  echo "tag v${ver} has version ${src_ver} in ${file#*/}: bump it before tagging" >&2; exit 1
}

sha=$(shasum -a 256 "${tmp}/src.tar.gz" | cut -d' ' -f1)
# a url with #{version} in it stays as is: the version stanza moves it
NEW_URL=${new_url} SHA=${sha} VER=${ver} perl -pi -e 's/^  url "[^#]*"$/  url "$ENV{NEW_URL}"/; s/^  version ".*"$/  version "$ENV{VER}"/; s/^  sha256 ".*"$/  sha256 "$ENV{SHA}"/' "${f}"
git --no-pager diff --stat -- "${f}"
echo "${name} -> ${ver}  sha256 ${sha}"
