#!/usr/bin/env bash

set -euo pipefail

image="${1:?provider adapter image is required}"
container="smtp-gateway-provider-adapter-test-$$"

cleanup() {
  docker rm --force "${container}" >/dev/null 2>&1 || true
}
trap cleanup EXIT

docker run --detach --publish 127.0.0.1::8081 --name "${container}" "${image}" >/dev/null
address="$(docker port "${container}" 8081/tcp)"

healthy=false
for _ in {1..20}; do
  if response="$(curl --fail --silent --show-error "http://${address}/healthz")"; then
    healthy=true
    break
  fi
  sleep 0.25
done

if [[ "${healthy}" != true || "${response}" != "ok" ]]; then
  docker logs "${container}"
  exit 1
fi

docker stop --timeout 10 "${container}" >/dev/null
if [[ "$(docker inspect --format '{{.State.ExitCode}}' "${container}")" != 0 ]]; then
  docker logs "${container}"
  exit 1
fi
