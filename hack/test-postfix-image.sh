#!/usr/bin/env bash

set -euo pipefail

image="${1:?Postfix image is required}"
container="smtp-gateway-postfix-test-$$"

cleanup() {
  docker rm --force "${container}" >/dev/null 2>&1 || true
}
trap cleanup EXIT

docker run --detach --name "${container}" "${image}" >/dev/null

running=false
for _ in {1..20}; do
  if docker exec "${container}" postfix status >/dev/null 2>&1; then
    running=true
    break
  fi
  sleep 0.25
done

if [[ "${running}" != true ]]; then
  docker logs "${container}"
  exit 1
fi

docker exec "${container}" sh -c \
  'printf "From: sender@example.com\nTo: recipient@example.net\nSubject: queue safety test\n\nbody\n" | /usr/sbin/sendmail -f sender@example.com recipient@example.net'
sleep 1

before_flush="$(docker exec "${container}" postqueue -p)"
queue_id=""
while IFS= read -r line; do
  case "${line}" in
    [A-Z0-9]*)
      queue_id="${line%% *}"
      queue_id="${queue_id%\*}"
      queue_id="${queue_id%!}"
      break
      ;;
  esac
done <<<"${before_flush}"

if [[ -z "${queue_id}" ]]; then
  printf '%s\n' "${before_flush}"
  exit 1
fi

docker exec "${container}" postqueue -f
sleep 1

after_flush="$(docker exec "${container}" postqueue -p)"
if [[ "${after_flush}" != *"${queue_id}"* ||
  "${after_flush}" != *"recipient@example.net"* ||
  "${after_flush}" != *"127.0.0.1"* ]]; then
  printf '%s\n' "${after_flush}"
  exit 1
fi

docker stop --timeout 10 "${container}" >/dev/null
if [[ "$(docker inspect --format '{{.State.ExitCode}}' "${container}")" != 0 ]]; then
  docker logs "${container}"
  exit 1
fi
