#!/usr/bin/env bash

APP="${1}"
CHANNEL="${2}"
STABLE="${3}"

if [[ -z "${STABLE}" || "${STABLE}" == false ]]; then
    APP="${APP}-${CHANNEL}"
fi

# Listing package versions requires an authenticated call. Use the automatic
# Actions token when the workflow exports it and fall back to the legacy TOKEN
# secret. An empty token must not be sent: an empty `Authorization` header is
# rejected with a 401 and the script silently returned no version.
tags=""
for token in "${GH_TOKEN:-}" "${GITHUB_TOKEN:-}" "${TOKEN:-}"; do
    [ -n "${token}" ] || continue
    candidate=$( \
        curl -fsSL \
            -H "Accept: application/vnd.github+json" \
            -H "Authorization: Bearer ${token}" \
            "https://api.github.com/users/angelnu/packages/container/${APP}/versions" \
            2>/dev/null
    )
    if [[ -n "${candidate}" ]]; then
        tags="${candidate}"
        # An empty list means this token cannot see the package: try the next
        # one instead of reporting no published version.
        if [[ "${candidate}" != "[]" ]]; then
            break
        fi
    fi
done

if [[ -z "${tags}" ]]; then
    exit 0
fi

current_tags=$( \
    jq --compact-output \
        'map( select( .metadata.container.tags[] | contains("rolling") ) | .metadata.container.tags[] )' \
            <<< "${tags}" \
)

tag=$( \
    jq --compact-output \
        'map( select( index("rolling") | not ) )' \
            <<< "${current_tags}"
)

printf "%s" "$(jq --raw-output '.[0]' <<< "${tag}")"
