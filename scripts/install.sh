#!/bin/sh
# note to self: keep this compatible with posix sh or you'll get angry mails.
set -eu

fail() {
	echo "::error title=purrpush::$*"
	exit 1
}

url=${PURRPUSH_DOWNLOAD_URL:?}
sha256=${PURRPUSH_SHA256:?}

[ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ] ||
	fail "purrpush only runs on Linux x86_64 runners, not $(uname -s) $(uname -m)"
for tool in sha256sum unzip; do
	command -v "$tool" >/dev/null 2>&1 || fail "needs $tool to install purrpush"
done

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if command -v curl >/dev/null 2>&1; then
	curl -fsSL --retry 3 -o "$tmp/purrpush.zip" "$url" || true
elif command -v wget >/dev/null 2>&1; then
	wget -q -O "$tmp/purrpush.zip" "$url" || true
else
	fail "needs curl or wget to download purrpush"
fi
[ -s "$tmp/purrpush.zip" ] || fail "could not download $url"

actual=$(sha256sum "$tmp/purrpush.zip" | cut -d ' ' -f 1)
[ "$actual" = "$sha256" ] ||
	fail "checksum mismatch for $url: expected $sha256, got $actual"

dir=${RUNNER_TEMP:-$tmp}/purrpush
mkdir -p "$dir"
unzip -o -q "$tmp/purrpush.zip" purrpush -d "$dir" ||
	fail "$url does not contain a purrpush binary at its root"
chmod +x "$dir/purrpush"

"$dir/purrpush" --version
echo "$dir" >>"$GITHUB_PATH"
echo "path=$dir/purrpush" >>"$GITHUB_OUTPUT"
