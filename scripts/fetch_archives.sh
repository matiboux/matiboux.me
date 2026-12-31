#!/bin/sh
# Download the site archives from their GitHub releases, and extract each into
# '<dir>/<tag>', with its URLs prefixed by '/<tag>'.
# There is one archive for each folder in 'archives/', released under the tag of
# the same name.
#
# Usage: fetch_archives.sh <dir>
#
# Requires gh (authenticated) and node.
set -eu

[ "$#" -eq 1 ] || { echo "Usage: ${0##*/} <dir>" >&2; exit 1; }
out_dir="$(mkdir -p "$1" && cd "$1" && pwd)"

cd "$(dirname -- "$0")/.."

tmp_dir="$(mktemp -d)"
trap 'rm -rf "${tmp_dir}"' EXIT

for dir in ./archives/*/; do
	tag="$(basename "${dir}")"
	asset="site-${tag}.tar.gz"
	echo "Fetching '${asset}' from release '${tag}'..."
	gh release download "${tag}" --pattern "${asset}" --dir "${tmp_dir}"
	mkdir -p "${out_dir}/${tag}"
	tar -xzf "${tmp_dir}/${asset}" -C "${out_dir}/${tag}"
	node ./scripts/inject_base_prefix.mjs "${out_dir}/${tag}" "/${tag}"
done
