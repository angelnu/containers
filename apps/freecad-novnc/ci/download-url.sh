#!/usr/bin/env bash

# Resolves the FreeCAD AppImage download URL for a given release tag.
#
# This runs on the runner (see .github/scripts/upstream-url.sh), where the
# automatic Actions token is available, so the release metadata is fetched
# outside of the image build and the token never ends up in an image layer.
# The URL is handed to the build as the DOWNLOAD_URL build argument.
#
# When no token is available or the (rate limited) API call fails, nothing is
# printed: the Dockerfile then resolves the asset itself without using
# api.github.com.
VERSION="${1:-}"
REPO="FreeCAD/FreeCAD"

if [ -z "${VERSION}" ]; then
    echo "usage: $0 <version>" >&2
    exit 1
fi

AUTH=()
if [ -n "${GH_TOKEN:-}" ]; then
    AUTH=(-H "Authorization: Bearer ${GH_TOKEN}")
elif [ -n "${GITHUB_TOKEN:-}" ]; then
    AUTH=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
elif [ -n "${TOKEN:-}" ]; then
    AUTH=(-H "Authorization: Bearer ${TOKEN}")
fi

if [ "${#AUTH[@]}" -eq 0 ]; then
    echo "No GitHub token available: leaving the download URL to the Dockerfile" >&2
    exit 1
fi

url="$(curl -fsSL -H "Accept: application/vnd.github+json" "${AUTH[@]}" \
    "https://api.github.com/repos/${REPO}/releases/tags/${VERSION}" 2>/dev/null \
    | jq --raw-output \
        '.assets[]? | .browser_download_url | select(test("Linux-x86_64.*AppImage$"))' 2>/dev/null \
    | head -n 1)"

if [ -z "${url}" ]; then
    echo "Could not find a Linux x86_64 AppImage among the assets of ${REPO} ${VERSION}" >&2
    exit 1
fi

printf "%s" "${url}"
