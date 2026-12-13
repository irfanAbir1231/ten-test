#!/usr/bin/env bash
# Retry transient dependency-host failures only; preserve real build/test failures.
set -euo pipefail
case "${1:-}" in
  build) command=(flutter build apk --debug) ;;
  integration) command=(flutter test integration_test/app_test.dart -d emulator-5554) ;;
  *) echo 'Expected build or integration' >&2; exit 2 ;;
esac
log=$(mktemp)
trap 'rm -f "$log"' EXIT
for attempt in 1 2 3; do
  set +e
  "${command[@]}" 2>&1 | tee "$log"
  status=${PIPESTATUS[0]}
  set -e
  if [[ $status -eq 0 ]]; then exit 0; fi
  if ! grep -Eq '429|Too Many Requests|error while downloading artifacts from the network|Temporary failure in name resolution|Connection reset|Read timed out' "$log"; then
    exit "$status"
  fi
  if [[ $attempt -eq 3 ]]; then exit "$status"; fi
  echo "Dependency download failed; retrying attempt $((attempt + 1)) of 3."
  sleep "$((attempt * 10))"
done
