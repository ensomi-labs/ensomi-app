#!/bin/sh
# Prepares a GitHub-hosted Ubuntu runner to build the app: the catalog's SDK packages, the pinned runtime AAR and
# local.properties. Used by .github/workflows/android.yml and android-release.yml, and by the private build that
# merges this branch. The build checks the AAR again and runs the binary check; this script only fetches it.
set -eu

catalog=gradle/libs.versions.toml
pin() { sed -n "s/^$1 = \"\(.*\)\"$/\1/p" "$catalog"; }

: "${ANDROID_HOME:?ANDROID_HOME is not set}"
: "${RUNNER_TEMP:?RUNNER_TEMP is not set}"

compile_sdk=$(pin compileSdk)
build_tools=$(pin buildTools)
ndk=$(pin ndk)
set --
[ -f "$ANDROID_HOME/platforms/android-$compile_sdk.0/android.jar" ] || set -- "$@" "platforms;android-$compile_sdk.0"
[ -x "$ANDROID_HOME/build-tools/$build_tools/aapt2" ] || set -- "$@" "build-tools;$build_tools"
[ -f "$ANDROID_HOME/ndk/$ndk/source.properties" ] || set -- "$@" "ndk;$ndk"
if [ "$#" -gt 0 ] || [ ! -f "$ANDROID_HOME/licenses/android-sdk-license" ]; then
    sdkmanager="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
    yes | "$sdkmanager" --licenses > /dev/null
    if [ "$#" -gt 0 ]; then
        "$sdkmanager" --install "$@" > /dev/null
    fi
fi

url=$(pin runtimeAarUrl)
expected=$(pin runtimeAarSha256)
if [ -z "$url" ] || [ -z "$expected" ]; then
    echo "::error::$catalog has no runtimeAarUrl or runtimeAarSha256"
    exit 1
fi
aar="$RUNNER_TEMP/ensomi-runtime.aar"
curl --fail --silent --show-error --location --retry 3 --output "$aar" "$url"
actual=$(sha256sum "$aar" | cut -d' ' -f1)
if [ "$actual" != "$expected" ]; then
    echo "::error::the runtime AAR at $url hashes to $actual, not runtimeAarSha256 $expected"
    exit 1
fi

{
    echo "sdk.dir=$ANDROID_HOME"
    echo "ensomi.runtime.aar=$aar"
} > local.properties
echo "Runtime AAR $expected from $url"
