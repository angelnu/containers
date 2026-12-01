#!/usr/bin/env bash

# Latest containernetworking/plugins release tag.
#
# Calls to api.github.com are rate limited (HTTP 403) when unauthenticated,
# which is what happens on a shared GitHub runner and used to make jq print
# `null` (i.e. a bogus version). GH_TOKEN / GITHUB_TOKEN are the automatic
# Actions token exported by the build workflow; when no token is available
# (local runs) or the API call fails, the tag is resolved from the redirect of
# /releases/latest, which is not rate limited.
REPO="containernetworking/plugins"

AUTH=()
if [ -n "${GH_TOKEN:-}" ]; then
    AUTH=(-H "Authorization: Bearer ${GH_TOKEN}")
elif [ -n "${GITHUB_TOKEN:-}" ]; then
    AUTH=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
elif [ -n "${TOKEN:-}" ]; then
    AUTH=(-H "Authorization: Bearer ${TOKEN}")
fi

version=""
if [ "${#AUTH[@]}" -gt 0 ]; then
    version="$(curl -fsSL -H "Accept: application/vnd.github+json" "${AUTH[@]}" \
        "https://api.github.com/repos/${REPO}/releases/latest" 2>/dev/null \
        | jq --raw-output '.tag_name // empty' 2>/dev/null)"
fi

if [ -z "${version}" ]; then
    effective="$(curl -fsSLI -o /dev/null -w '%{url_effective}' \
        "https://github.com/${REPO}/releases/latest" 2>/dev/null)"
    case "${effective}" in
        */tag/*) version="${effective##*/tag/}" ;;
    esac
fi

if [ -z "${version}" ] || [ "${version}" = "null" ]; then
    echo "ERROR: could not resolve the latest ${REPO} release" >&2
    exit 1
fi

version="${version#*v}"
version="${version#*release-}"
printf "%s" "${version}"
