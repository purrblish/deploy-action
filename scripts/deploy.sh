#!/bin/sh
# note to self: keep this compatible with posix sh or you'll get angry mails.
set -eu

fail() {
	echo "::error title=purrpush::$*"
	exit 1
}

[ -n "${INPUT_URL:-}" ] && export PURRPUSH_URL="$INPUT_URL"
[ -n "${INPUT_PASSWORD:-}" ] && export PURRPUSH_PASSWORD="$INPUT_PASSWORD"
[ -n "${INPUT_SOURCE:-}" ] && export PURRPUSH_SOURCE="$INPUT_SOURCE"
[ -n "${INPUT_MAX_BATCH:-}" ] && export PURRPUSH_MAX_BATCH="$INPUT_MAX_BATCH"
[ "${INPUT_SKIP_COMPRESSION:-}" = true ] && export PURRPUSH_SKIP_COMPRESSION=true
[ "${INPUT_DRY_RUN:-}" = true ] && export PURRPUSH_DRY_RUN=true
: "${PURRPUSH_SOURCE:=${GITHUB_WORKSPACE:-.}}"
export PURRPUSH_SOURCE

[ -n "${PURRPUSH_URL:-}" ] || fail "no site to deploy to: set the url input"
[ -n "${PURRPUSH_PASSWORD:-}" ] || fail "no deploy password: set the password input from a secret"
[ -d "$PURRPUSH_SOURCE" ] || fail "source directory $PURRPUSH_SOURCE does not exist"

set -f

# shellcheck disable=SC2086
exec "${PURRPUSH_BIN:?}" ${INPUT_ARGS:-}
