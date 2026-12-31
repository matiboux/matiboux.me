#!/bin/sh
# Build a site archive and publish it in a GitHub release, unless the release
# pinned in 'archives/archives.json' already has it.
#
# Usage: release_archive.sh <version>        (e.g. release_archive.sh v3)
#
# Requires docker, gh (authenticated) and jq.
set -eu

[ "$#" -eq 1 ] || { echo "Usage: ${0##*/} <version>" >&2; exit 1; }
version="$1"

cd "$(dirname -- "$0")/.."

tag="$(jq -er --arg version "${version}" '.[$version]' archives/archives.json)"
asset="site-${version}.tar.gz"

if gh release view "${tag}" --json assets --jq '.assets[].name' 2> /dev/null \
	| grep -qxF "${asset}"; then
	echo "Release '${tag}' already has '${asset}', nothing to do"
	exit 0
fi

# Build the site into 'archives/<version>/dist'
compose() {
	docker compose \
		-f "./archives/${version}/docker-compose.yml" \
		-f "./archives/${version}/docker-compose.cicd.yml" \
		--env-file .env \
		"$@"
}
compose build
compose up

tmp_dir="$(mktemp -d)"
trap 'rm -rf "${tmp_dir}"' EXIT
tar -czf "${tmp_dir}/${asset}" -C "./archives/${version}/dist" .

if gh release view "${tag}" > /dev/null 2>&1; then
	gh release upload "${tag}" "${tmp_dir}/${asset}"
else
	gh release create "${tag}" "${tmp_dir}/${asset}" \
		--title "Site archive ${version} (${tag})" \
		--notes "Standalone build of the ${version} site, to be served from any base path once prefixed." \
		--target "${GITHUB_SHA:-main}" \
		--latest=false
fi
