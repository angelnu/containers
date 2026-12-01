#!/usr/bin/env bash

# Resolves the download URL of an app's upstream release asset, if the app has
# one (apps/<app>/ci/download-url.sh). It runs on the runner, where the
# automatic Actions token is available, so that the URL can be handed to the
# image build as a build argument and the build itself never has to call the
# rate limited api.github.com (and the token never ends up in an image layer).

APP="${1}"
CHANNEL="${2}"
VERSION="${3}"

if test -f "./apps/${APP}/ci/download-url.sh"; then
    bash ./apps/"${APP}"/ci/download-url.sh "${VERSION}"
fi
