#!/bin/sh
# Download the site archives pinned in 'archives/archives.json', and extract each into
# '<dir>/<version>', with its URLs prefixed by '/<version>'.
#
# Usage: fetch_archives.sh <dir>
#
# Requires gh (authenticated), jq and node.
set -eu

[ "$#" -eq 1 ] || { echo "Usage: ${0##*/} <dir>" >&2; exit 1; }
out_dir="$(mkdir -p "$1" && cd "$1" && pwd)"

cd "$(dirname -- "$0")/.."

tmp_dir="$(mktemp -d)"
trap 'rm -rf "${tmp_dir}"' EXIT

versions="$(jq -er 'keys[]' archives/archives.json)"
for version in ${versions}; do
	tag="$(jq -er --arg version "${version}" '.[$version]' archives/archives.json)"
	asset="site-${version}.tar.gz"
	echo "Fetching '${asset}' from release '${tag}'..."
	gh release download "${tag}" --pattern "${asset}" --dir "${tmp_dir}"
	mkdir -p "${out_dir}/${version}"
	tar -xzf "${tmp_dir}/${asset}" -C "${out_dir}/${version}"
	node ./scripts/inject_base_prefix.mjs "${out_dir}/${version}" "/${version}"
done
