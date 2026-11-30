#! /bin/bash

# Publishes the packages in the release directory as local Typst packages,
# by copying them into .../typst/packages/local. Run it from the coli/
# directory, after make-release.sh.
#
# Usage: ./scripts/publish-local.sh

PACKAGE=tracoli
LOCAL="$HOME/Library/Application Support/typst/packages/local"
mkdir -p "$LOCAL"

cp -r release/preview/$PACKAGE "$LOCAL"
