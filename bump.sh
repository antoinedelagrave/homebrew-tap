#!/usr/bin/env bash
# Point Formula/<name>.rb at a released tag: new url + sha256 of the real tarball.
# Usage: ./bump.sh green 0.2.0   (the GitHub release v0.2.0 must already exist)
set -euo pipefail

name=${1:?usage: $0 <formula> <version>}
ver=${2:?usage: $0 <formula> <version>}
ver=${ver#v}
[[ $name =~ ^[a-z0-9-]+$ ]] || { echo "bad formula name: $name" >&2; exit 1; }
[[ $ver =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "bad version: $ver (want X.Y.Z)" >&2; exit 1; }

cd "$(dirname "$0")"
f=Formula/$name.rb
[[ -f $f ]] || { echo "no $f" >&2; exit 1; }

old_url=$(sed -n 's/^  url "\(.*\)"$/\1/p' "$f")
[[ $old_url == */v*.tar.gz ]] || { echo "unexpected url in $f: $old_url" >&2; exit 1; }
new_url="${old_url%/v*}/v$ver.tar.gz"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/src.tar.gz" "$new_url" || { echo "cannot download $new_url (release tagged?)" >&2; exit 1; }

# The formula's version comes from the tag, `--version` from Cargo.toml: they must agree.
toml=$(tar -tzf "$tmp/src.tar.gz" | grep -m1 '^[^/]*/Cargo.toml$')
crate_ver=$(tar -xzOf "$tmp/src.tar.gz" "$toml" | sed -n 's/^version = "\(.*\)"$/\1/p' | head -1)
[[ $crate_ver == "$ver" ]] || { echo "tag v$ver has Cargo.toml version $crate_ver: bump it before tagging" >&2; exit 1; }

sha=$(shasum -a 256 "$tmp/src.tar.gz" | cut -d' ' -f1)
NEW_URL=$new_url SHA=$sha perl -pi -e 's/^  url ".*"$/  url "$ENV{NEW_URL}"/; s/^  sha256 ".*"$/  sha256 "$ENV{SHA}"/' "$f"
git --no-pager diff --stat -- "$f"
echo "$name -> $ver  sha256 $sha"
