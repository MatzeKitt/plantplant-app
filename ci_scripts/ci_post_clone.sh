#!/bin/sh
#
# Xcode Cloud runs this right after cloning, before it builds anything.
#
# The Xcode project isn't committed, since `project.yml` is the source of truth. So this script
# generates it, resolves its packages and sets up iOS signing. Nothing it produces is committed, so nothing can drift from
# the spec.

set -eu

cd "${CI_PRIMARY_REPOSITORY_PATH:?Run by Xcode Cloud, which sets CI_PRIMARY_REPOSITORY_PATH}"

# No `brew update` first: it takes minutes on a fresh runner and only matters if a newer XcodeGen
# than the preinstalled formula is needed.
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_INSTALL_CLEANUP=1
brew install xcodegen

xcodegen generate

# Xcode Cloud builds with automatic package resolution turned off, so a `Package.resolved` has to
# exist already. A committed copy would drift from `project.yml`, so this produces it from the spec
# on every build. Xcode Cloud turns resolution off through Xcode's user defaults, for this command
# too, hence the overrides.
xcodebuild -resolvePackageDependencies -project PlantPlant.xcodeproj -scheme PlantPlant \
	-IDEDisableAutomaticPackageResolution=NO \
	-IDEPackageOnlyUseVersionsFromResolvedFile=NO

# The committed `Signing.xcconfig` signs ad-hoc, which can't produce an iOS archive. Its
# `#include?` picks this file up, as it does a developer's own local copy. Xcode Cloud manages the
# certificates and profiles itself; it only needs Automatic style and the team. Same values as
# `Signing.local.xcconfig.example`.
cat > Config/Signing.local.xcconfig <<'XCCONFIG'
// Written by ci_scripts/ci_post_clone.sh for Xcode Cloud.
CODE_SIGN_STYLE[sdk=iphoneos*] = Automatic
CODE_SIGN_IDENTITY[sdk=iphoneos*] = Apple Development
DEVELOPMENT_TEAM[sdk=iphoneos*] = QR2CW5GWB2
XCCONFIG
