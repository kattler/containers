#!/usr/bin/env bash
# Usage: detect-releases.sh   Writes has_releases and releases to GITHUB_OUTPUT.
# Env: GH_TOKEN, GITHUB_ACTOR, GITHUB_REPOSITORY_OWNER, GITHUB_OUTPUT, SELECTED, FORCE
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OWNER="${GITHUB_REPOSITORY_OWNER,,}"
SELECTED="${SELECTED:-}"
FORCE="${FORCE:-false}"

RELEASES="[]"

for dockerfile in containers/*/Dockerfile; do
  [[ -f "${dockerfile}" ]] || continue
  context=$(dirname "${dockerfile}")
  name=$(basename "${context}")

  if [[ -n "${SELECTED}" && "${SELECTED}" != "${name}" ]]; then
    continue
  fi

  version=$(sed -nE 's/^ARG VERSION=([^[:space:]]+)$/\1/p' "${dockerfile}" | head -1)
  if [[ -z "${version}" ]]; then
    echo "::error::ARG VERSION not found in ${dockerfile}"
    exit 1
  fi

  status=$("${SCRIPT_DIR}/ghcr-tag-status.sh" "${OWNER}/${name}" "${version}")
  if [[ "${status}" == "exists" && "${FORCE}" != "true" ]]; then
    echo "${name}:${version} is already published, skipping"
    continue
  fi
  echo "${name}:${version} will be released (${status}, force=${FORCE})"

  RELEASES=$(jq -c \
    --arg name "${name}" \
    --arg context "${context}" \
    --arg image "ghcr.io/${OWNER}/${name}" \
    --arg version "${version}" \
    '. + [{name: $name, context: $context, image: $image, version: $version}]' \
    <<< "${RELEASES}")
done

HAS_RELEASES="false"
[[ "$(jq 'length' <<< "${RELEASES}")" -gt 0 ]] && HAS_RELEASES="true"

{
  echo "has_releases=${HAS_RELEASES}"
  echo "releases=${RELEASES}"
} >> "${GITHUB_OUTPUT}"
