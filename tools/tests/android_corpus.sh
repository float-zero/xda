#!/bin/sh
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd -P)
work=${XDA_ANDROID_CORPUS_ROOT:-"$HOME/projs/xda/android-corpus"}
mkdir -p "$work"
work=$(CDPATH= cd -- "$work" && pwd -P)
case "$work" in
    "$repo"|"$repo"/*) echo "Use a build directory outside the xda workspace." >&2; exit 1 ;;
esac

: "${JAVA_HOME:?Set JAVA_HOME to JDK 17 or 21}"
: "${ANDROID_HOME:?Set ANDROID_HOME to the Android SDK directory}"
export PATH="$JAVA_HOME/bin:$PATH"
export GRADLE_USER_HOME="${XDA_ANDROID_GRADLE_CACHE:-"$work/gradle-cache"}"
export ANDROID_USER_HOME="$work/android-user"
build_tools="$ANDROID_HOME/build-tools/35.0.0"
android_jar="$ANDROID_HOME/platforms/android-35/android.jar"
aapt2=${XDA_ANDROID_AAPT2:-"$build_tools/aapt2"}
zipalign=${XDA_ANDROID_ZIPALIGN:-"$build_tools/zipalign"}
mkdir -p "$work/sources" "$work/artifacts"

clone_pinned() {
    project_dir=$1
    url=$2
    tag=$3
    commit=$4
    if [ ! -d "$project_dir/.git" ]; then
        git clone --depth 1 --single-branch --branch "$tag" "$url" "$project_dir"
    fi
    test "$(git -C "$project_dir" rev-parse HEAD)" = "$commit"
    test -z "$(git -C "$project_dir" status --porcelain --untracked-files=no)"
}

verify_apk() {
    apk=$1
    output_dir=$2
    if ! java -jar "$build_tools/lib/apksigner.jar" verify --verbose "$apk" \
        > "$output_dir/apksigner.log" 2>&1; then
        cat "$output_dir/apksigner.log" >&2
        return 1
    fi
    unzip -tq "$apk"
    mkdir "$output_dir/dex"
    unzip -qj "$apk" 'classes*.dex' -d "$output_dir/dex"
    test -f "$output_dir/dex/classes.dex"
    (cd "$output_dir" && sha256sum "$(basename -- "$apk")" dex/classes*.dex > SHA256SUMS)
    printf '%s\n' "Wrote APK and extracted DEX files to $output_dir"
}

build_aosp_sample() {
    name=$1
    project_dir="$work/sources/aosp-development"
    commit=c4167ea685b16da5d77d1b13cd454ab93ca1d5b8
    if [ ! -d "$project_dir/.git" ]; then
        git clone --depth 1 --single-branch --branch android-8.1.0_r1 \
            --filter=blob:none --no-checkout \
            https://github.com/aosp-mirror/platform_development.git "$project_dir"
        git -C "$project_dir" sparse-checkout set samples/HelloActivity samples/LunarLander
        git -C "$project_dir" checkout
    fi
    test "$(git -C "$project_dir" rev-parse HEAD)" = "$commit"
    test -z "$(git -C "$project_dir" status --porcelain --untracked-files=no)"
    sample="$project_dir/samples/$name"
    output=$(mktemp -d "$work/artifacts/$name.XXXXXX")
    mkdir "$output/generated" "$output/classes" "$output/d8"
    "$aapt2" compile --dir "$sample/res" -o "$output/resources.zip"
    "$aapt2" link -I "$android_jar" --manifest "$sample/AndroidManifest.xml" \
        --min-sdk-version 23 --java "$output/generated" -o "$output/unsigned.apk" \
        "$output/resources.zip"
    find "$sample/src" "$output/generated" -name '*.java' -print | LC_ALL=C sort |
        sed 's/\\/\\\\/g; s/"/\\"/g; s/^/"/; s/$/"/' > "$output/java-sources"
    javac --release 8 -classpath "$android_jar" -d "$output/classes" "@$output/java-sources"
    jar -cf "$output/classes.jar" -C "$output/classes" .
    java -cp "$build_tools/lib/d8.jar" com.android.tools.r8.D8 --min-api 23 \
        --lib "$android_jar" --output "$output/d8" "$output/classes.jar"
    zip -jq "$output/unsigned.apk" "$output"/d8/classes*.dex
    "$zipalign" -f 4 "$output/unsigned.apk" "$output/aligned.apk"
    keytool -genkeypair -keystore "$output/debug.jks" -storepass android -keypass android \
        -alias androiddebugkey -dname 'CN=Android Debug' -keyalg RSA -validity 10000
    java -jar "$build_tools/lib/apksigner.jar" sign --ks "$output/debug.jks" \
        --ks-pass pass:android --key-pass pass:android --out "$output/$name.apk" "$output/aligned.apk"
    verify_apk "$output/$name.apk" "$output"
    for dex in "$output"/d8/classes*.dex; do
        cmp "$dex" "$output/dex/${dex##*/}"
    done
}

gradle() {
    if [ -n "${XDA_ANDROID_AAPT2:-}" ]; then
        set -- "$@" "-Pandroid.aapt2FromMavenOverride=$XDA_ANDROID_AAPT2"
    fi
    "${XDA_ANDROID_GRADLE:-./gradlew}" --no-daemon --console=plain --max-workers=4 "$@"
}

build_gradle_app() {
    name=$1
    project_dir="$work/sources/$name"
    case "$name" in
        AntennaPod)
            clone_pinned "$project_dir" https://github.com/AntennaPod/AntennaPod.git \
                3.8.0 f68387199c569197346f50fc2e6ab832d7c781d4
            (cd "$project_dir" && gradle :app:assembleFreeDebug)
            source_apk="$project_dir/app/build/outputs/apk/free/debug/app-free-debug.apk"
            ;;
        Etar)
            clone_pinned "$project_dir" https://github.com/Etar-Group/Etar-Calendar.git \
                v1.0.48 77a9e422273d0e6f12cc9b74a3e4087a9ccbbd92
            git -C "$project_dir" submodule update --init --recursive --jobs 5
            (cd "$project_dir" && gradle aarGen && gradle :app:assembleDebug)
            source_apk="$project_dir/app/build/outputs/apk/debug/app-debug.apk"
            ;;
    esac
    output=$(mktemp -d "$work/artifacts/$name.XXXXXX")
    cp "$source_apk" "$output/$name.apk"
    verify_apk "$output/$name.apk" "$output"
}

if [ "$#" -eq 0 ]; then
    set -- HelloActivity LunarLander Etar AntennaPod
fi
for project do
    case "$project" in
        HelloActivity|LunarLander) build_aosp_sample "$project" ;;
        Etar|AntennaPod) build_gradle_app "$project" ;;
        *) printf '%s\n' "Unknown Android corpus project: $project" >&2; exit 2 ;;
    esac
done
