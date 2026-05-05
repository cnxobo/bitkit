#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This script must be run on macOS." >&2
  exit 1
fi

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$repo_root"

export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"

find_tool() {
  local name="$1"
  shift

  if command -v "$name" >/dev/null 2>&1; then
    command -v "$name"
    return 0
  fi

  local candidate
  for candidate in "$@"; do
    if [[ -x "$candidate" ]]; then
      echo "$candidate"
      return 0
    fi
  done

  return 1
}

flutter_bin="${FLUTTER_BIN:-}"
if [[ -z "$flutter_bin" ]]; then
  flutter_bin="$(find_tool flutter \
    "/Users/xobo/Coding/flutter_sdks/flutter_3.29.1/bin/flutter" \
    "$HOME/Coding/flutter_sdks/flutter_3.29.1/bin/flutter")" || {
      echo "Flutter was not found. Set FLUTTER_BIN=/path/to/flutter and retry." >&2
      exit 1
    }
fi

pod_bin="${POD_BIN:-}"
if [[ -z "$pod_bin" ]]; then
  pod_bin="$(find_tool pod \
    "/usr/local/bin/pod" \
    "/opt/homebrew/bin/pod" \
    "$HOME/.gem/ruby/2.6.0/bin/pod" \
    "$HOME/.gem/ruby/3.0.0/bin/pod" \
    "$HOME/.gem/ruby/3.1.0/bin/pod" \
    "$HOME/.gem/ruby/3.2.0/bin/pod" \
    "$HOME/.gem/ruby/3.3.0/bin/pod")" || {
      echo "CocoaPods was not found. Install it or set POD_BIN=/path/to/pod and retry." >&2
      exit 1
    }
fi

echo "Using Flutter: $flutter_bin"
export PATH="$(dirname "$flutter_bin"):$(dirname "$pod_bin"):$PATH"
"$flutter_bin" --version

echo "Resolving Flutter dependencies..."
"$flutter_bin" pub get

echo "Installing macOS pods..."
(cd "$repo_root/macos" && "$pod_bin" install)

echo "Building macOS release app..."
"$flutter_bin" build macos --release

release_dir="$repo_root/build/macos/Build/Products/Release"
app_path="$(find "$release_dir" -maxdepth 1 -type d -name "*.app" | sort | head -n 1)"
if [[ -z "$app_path" || ! -d "$app_path" ]]; then
  echo "No .app bundle found under $release_dir." >&2
  exit 1
fi

app_bundle="$(basename "$app_path")"
app_name="${app_bundle%.app}"
display_name="${APP_DISPLAY_NAME:-BitKit}"
version="$(awk '/^version:/ {print $2; exit}' pubspec.yaml | tr -d '\r' | tr '+' '-')"
version="${version:-dev}"

dist_dir="$repo_root/dist/macos"
stage_dir="$repo_root/build/macos/dmg-stage"
dmg_path="$dist_dir/${DMG_NAME:-${display_name}-${version}-macos.dmg}"

rm -rf "$stage_dir"
mkdir -p "$stage_dir" "$dist_dir"

echo "Staging $app_bundle..."
ditto "$app_path" "$stage_dir/$app_bundle"
ln -s /Applications "$stage_dir/Applications"

rm -f "$dmg_path"
echo "Creating DMG: $dmg_path"
hdiutil create \
  -volname "$display_name" \
  -srcfolder "$stage_dir" \
  -ov \
  -format UDZO \
  "$dmg_path"

echo "Built app: $app_path"
echo "Built dmg: $dmg_path"
