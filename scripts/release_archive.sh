#!/bin/sh
# Build a site archive from its git tag, and upload it to the GitHub release of
# that tag. The release is created as a pre-release if it does not exist, and
# an existing archive is replaced.
#
# Usage: release_archive.sh <tag>        (e.g. release_archive.sh v3)
#
# The tag must exist, and match a folder in 'archives/'.
# Set SOURCE_CONTEXT to build from a local checkout of the tag.
#
# Requires docker and gh (authenticated).
set -eu

[ "$#" -eq 1 ] || { echo "Usage: ${0##*/} <tag>" >&2; exit 1; }
tag="$1"

cd "$(dirname -- "$0")/.."

[ -d "./archives/${tag}" ] || { echo "No archive for tag '${tag}'" >&2; exit 1; }
asset="site-${tag}.tar.gz"

# Build the site into 'archives/<tag>/dist'
compose() {
	docker compose \
		-f "./archives/${tag}/docker-compose.yml" \
		-f "./archives/${tag}/docker-compose.cicd.yml" \
		--env-file .env \
		"$@"
}
compose build
# Fail if copying the files out of the container fails
compose up --exit-code-from app

tmp_dir="$(mktemp -d)"
trap 'rm -rf "${tmp_dir}"' EXIT
tar -czf "${tmp_dir}/${asset}" -C "./archives/${tag}/dist" .

# Archive releases are pre-releases, so that none is ever marked as latest
if gh release view "${tag}" > /dev/null 2>&1; then
	gh release edit "${tag}" --prerelease
	gh release upload "${tag}" "${tmp_dir}/${asset}" --clobber
else
	gh release create "${tag}" "${tmp_dir}/${asset}" \
		--verify-tag \
		--prerelease \
		--latest=false \
		--title "Site archive ${tag}" \
		--notes "Standalone build of the ${tag} site, to be served from any base path once prefixed."
fi
