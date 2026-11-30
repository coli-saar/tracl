#! /bin/bash

# Bundles the files in this directory up for release as the Typst package
# tracoli. Run it from the coli/ directory.
#
# Usage: ./scripts/make-release.sh <VERSION> [--update-docs]
#
# The resulting release package will be in release/preview/tracoli/<VERSION>.

PACKAGE=tracoli
VERSION=$1

if [ -z "$VERSION" ];
then
    echo "You need to specify a version number."
    exit 1
fi

RELEASE_DIR=release/preview/$PACKAGE/$VERSION

# portable in-place sed (BSD sed on macOS, GNU sed on Linux)
sedi() {
    if sed --version >/dev/null 2>&1; then sed -i "$@"; else sed -i '' "$@"; fi
}

if [[ "$2" == "--update-docs" ]]; then
    # Update the version in the import line of the blank template, but only if requested
    echo "Updating template/blank.typ to version $VERSION."
    sedi "s/#import \"@preview\/$PACKAGE:[^\"]*\":/#import \"@preview\/$PACKAGE:$VERSION\":/g" template/blank.typ
    sedi "s/#import \"@preview\/$PACKAGE:[^\"]*\":/#import \"@preview\/$PACKAGE:$VERSION\":/g" README.md
fi


# Put together release
rm -rf $RELEASE_DIR
mkdir -p $RELEASE_DIR/template

cp lib.typ $RELEASE_DIR/
cp -r src $RELEASE_DIR/
cp README.md $RELEASE_DIR/
cp LICENSE $RELEASE_DIR/
cp template/thumbnail.png $RELEASE_DIR/
cp template/blank.typ $RELEASE_DIR/template/main.typ
cp template/references.bib $RELEASE_DIR/template/

# replace version in typst.toml
sed "s/VERSION/$VERSION/g" template/typst-template.toml > $RELEASE_DIR/typst.toml

echo "Package is ready for release in $RELEASE_DIR."
