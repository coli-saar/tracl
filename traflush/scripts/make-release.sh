#! /bin/bash

# Bundles the traflush package up for release. Run it from the traflush/
# directory.
#
# Usage: ./scripts/make-release.sh <VERSION>
#
# The resulting release package will be in release/preview/<PACKAGE>/<VERSION>.

PACKAGE=traflush
VERSION=$1

if [ -z "$VERSION" ];
then
    echo "You need to specify a version number."
    exit 1
fi

RELEASE_DIR=release/preview/$PACKAGE/$VERSION

# Put together release
rm -rf $RELEASE_DIR
mkdir -p $RELEASE_DIR

cp lib.typ $RELEASE_DIR/
cp -r src $RELEASE_DIR/
cp README.md $RELEASE_DIR/
cp LICENSE $RELEASE_DIR/

# replace version in typst.toml
sed "s/VERSION/$VERSION/g" typst-package.toml > $RELEASE_DIR/typst.toml

echo "Package is ready for release in $RELEASE_DIR."
