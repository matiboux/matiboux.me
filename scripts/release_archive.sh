#!/bin/sh
# Build a site archive from its git tag, and upload it to the GitHub release of
# that tag. The release is created as a pre-release if it does not exist, and
# an existing archive is replaced. The release notes include the changelog that
# GitHub generates since the previous archive tag.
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
# Copy the files out of the container, and fail if that fails
compose run --rm app

tmp_dir="$(mktemp -d)"
trap 'rm -rf "${tmp_dir}"' EXIT
tar -czf "${tmp_dir}/${asset}" -C "./archives/${tag}/dist" .

# Generate the changelog since the previous archive tag, if there is one
previous_tag="$(
	ls ./archives | sort -V \
	| awk -v tag="${tag}" '$0 == tag { exit } { previous = $0 } END { print previous }'
)"
changelog="$(
	gh api 'repos/{owner}/{repo}/releases/generate-notes' \
		-f "tag_name=${tag}" \
		${previous_tag:+-f "previous_tag_name=${previous_tag}"} \
		--jq .body
)"
notes="$(printf '%s\n\n%s' \
	"Standalone build of the ${tag} site, to be served from any base path once prefixed." \
	"${changelog}")"

# Archive releases are pre-releases, so that none is ever marked as latest
if gh release view "${tag}" > /dev/null 2>&1; then
	gh release edit "${tag}" --prerelease --notes "${notes}"
	gh release upload "${tag}" "${tmp_dir}/${asset}" --clobber
else
	gh release create "${tag}" "${tmp_dir}/${asset}" \
		--verify-tag \
		--prerelease \
		--latest=false \
		--title "Site archive ${tag}" \
		--notes "${notes}"
fi
