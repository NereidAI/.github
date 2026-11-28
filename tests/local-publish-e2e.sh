#!/usr/bin/env bash
# Local end-to-end checks for the reusable publish-chart engine.
#
# Starts a throwaway registry:2 container, then exercises the REAL
# normalize_chart_package function extracted from publish-chart.yml (so the
# test cannot silently drift from the workflow) plus both OCI publication
# paths against plain-HTTP localhost:
#
#   1. development archives stamp org.opencontainers.image.revision=GITHUB_SHA
#      and keep the bare 0.0.0-dev version/appVersion;
#   2. normalization stays byte-deterministic for the same revision (the
#      floating-tag no-op contract);
#   3. release archives are never stamped and keep their own annotations;
#   4. a malformed revision fails closed inside normalization;
#   5. the stamped archive survives a first-time `helm push` + pullback;
#   6. a changed archive survives the ORAS force-replace path + pullback.
#
# Requirements: docker, helm 3.13+, oras 1.x, python3 with PyYAML.
set -euo pipefail

WORKFLOW="$(cd "$(dirname "$0")/.." && pwd)/.github/workflows/publish-chart.yml"
REGISTRY_PORT="$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()')"
REGISTRY="127.0.0.1:${REGISTRY_PORT}"
REGISTRY_CONTAINER="publish-chart-e2e-${REGISTRY_PORT}"
WORK="$(mktemp -d)"
FAILURES=0

cleanup() {
    docker rm -f "${REGISTRY_CONTAINER}" >/dev/null 2>&1 || true
    rm -rf "${WORK}"
}
trap cleanup EXIT

log() { printf '\n\033[1;36m== %s\033[0m\n' "$*"; }
fail() { printf '\033[1;31mFAIL: %s\033[0m\n' "$*"; FAILURES=1; }

# --- Extract the real function under test from the workflow YAML -------------
python3 - "$WORKFLOW" "$WORK/engine-functions.sh" <<'PY'
import pathlib
import sys
import yaml

workflow, target = sys.argv[1], sys.argv[2]
doc = yaml.safe_load(pathlib.Path(workflow).read_text(encoding="utf-8"))
script = None
for job in doc["jobs"].values():
    for step in job.get("steps", []):
        if "run" in step and "normalize_chart_package()" in step["run"]:
            script = step["run"]
if script is None:
    raise SystemExit("publish step with normalize_chart_package not found")
start = script.index("normalize_chart_package() {")
depth, end = 0, start
for index in range(start, len(script)):
    if script[index] == "{":
        depth += 1
    elif script[index] == "}":
        depth -= 1
        if depth == 0:
            end = index + 1
            break
pathlib.Path(target).write_text(script[start:end] + "\n", encoding="utf-8")
PY
# shellcheck disable=SC1091
source "${WORK}/engine-functions.sh"

# --- Fixture chart ------------------------------------------------------------
CHART_DIR="${WORK}/src/demo"
mkdir -p "${CHART_DIR}/templates"
cat > "${CHART_DIR}/Chart.yaml" <<'YAML'
apiVersion: v2
name: demo
description: local publish-chart e2e fixture
type: application
version: 0.0.0-dev
appVersion: 0.0.0-dev
annotations:
  nereidai.ai/fixture: "true"
YAML
cat > "${CHART_DIR}/values.yaml" <<'YAML'
image:
  repository: ghcr.io/nereidai/demo
  tag: 0.0.0-dev
YAML
cat > "${CHART_DIR}/templates/deploy.yaml" <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: demo
data:
  image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
YAML

REVISION_A="0123456789abcdef0123456789abcdef01234567"
REVISION_B="fedcba9876543210fedcba9876543210fedcba98"

package_chart() {
    local destination="$1"
    helm package "${CHART_DIR}" --destination "${destination}" >/dev/null
    printf '%s/demo-0.0.0-dev.tgz' "${destination}"
}

read_annotation() {
    helm show chart "$1" | python3 -c '
import sys, yaml
chart = yaml.safe_load(sys.stdin)
print((chart.get("annotations") or {}).get("org.opencontainers.image.revision", ""))
'
}

# --- 1. Development stamping --------------------------------------------------
log "1. development archive stamps the source revision"
DEV_1="${WORK}/dev1"; mkdir -p "${DEV_1}"
archive="$(package_chart "${DEV_1}")"
GITHUB_SHA="${REVISION_A}" normalize_chart_package "${archive}" demo "${REVISION_A}"
stamped="$(read_annotation "${archive}")"
[[ "${stamped}" == "${REVISION_A}" ]] \
    && echo "revision annotation: ${stamped}" \
    || fail "expected ${REVISION_A}, got '${stamped}'"
helm show chart "${archive}" | grep -E '^(version|appVersion): 0.0.0-dev$' >/dev/null \
    && echo "version/appVersion stay bare 0.0.0-dev" \
    || fail "floating version identity was altered"
helm show chart "${archive}" | grep -q 'nereidai.ai/fixture: "true"' \
    && echo "pre-existing annotations preserved" \
    || fail "existing Chart.yaml annotation was lost"
helm template demo "${archive}" >/dev/null || fail "stamped chart no longer renders"

# --- 2. Byte determinism for the same revision --------------------------------
log "2. same-revision repackaging is byte-identical (no-op contract)"
DEV_2="${WORK}/dev2"; mkdir -p "${DEV_2}"
archive_2="$(package_chart "${DEV_2}")"
normalize_chart_package "${archive_2}" demo "${REVISION_A}"
cmp -s "${archive}" "${archive_2}" \
    && echo "identical sha256: $(sha256sum "${archive}" | awk '{print $1}')" \
    || fail "normalized archives for the same revision differ"

# --- 3. Release path is never stamped -----------------------------------------
log "3. release archive keeps no source-revision annotation"
REL="${WORK}/rel"; mkdir -p "${REL}"
rel_archive="$(package_chart "${REL}")"
normalize_chart_package "${rel_archive}" demo
[[ -z "$(read_annotation "${rel_archive}")" ]] \
    && echo "release archive untouched" \
    || fail "release archive was stamped with a source revision"

# --- 4. Malformed revision fails closed ---------------------------------------
log "4. malformed revision fails closed"
BAD="${WORK}/bad"; mkdir -p "${BAD}"
bad_archive="$(package_chart "${BAD}")"
if normalize_chart_package "${bad_archive}" demo "short-sha" 2>/dev/null; then
    fail "malformed revision was accepted"
else
    echo "malformed revision rejected"
fi

# --- Local registry -----------------------------------------------------------
log "starting registry:2 on ${REGISTRY}"
docker run -d --rm --name "${REGISTRY_CONTAINER}" \
    -p "127.0.0.1:${REGISTRY_PORT}:5000" registry:2 >/dev/null
for _ in $(seq 1 30); do
    curl -fsS "http://${REGISTRY}/v2/" >/dev/null 2>&1 && break
    sleep 1
done
curl -fsS "http://${REGISTRY}/v2/" >/dev/null || { echo "registry did not start"; exit 1; }

# --- 5. First publication: helm push + pullback -------------------------------
log "5. stamped archive survives helm push and anonymous pullback"
helm push "${archive}" "oci://${REGISTRY}/charts" >/dev/null
PULL_1="${WORK}/pull1"; mkdir -p "${PULL_1}"
helm pull "oci://${REGISTRY}/charts/demo" --version 0.0.0-dev --destination "${PULL_1}" >/dev/null
cmp -s "${archive}" "${PULL_1}/demo-0.0.0-dev.tgz" \
    && echo "helm-push pullback byte-identical" \
    || fail "pulled archive differs after helm push"
[[ "$(read_annotation "${PULL_1}/demo-0.0.0-dev.tgz")" == "${REVISION_A}" ]] \
    && echo "revision survives helm push" \
    || fail "revision missing after helm push"

# --- 6. Changed content: ORAS force-replace + pullback ------------------------
log "6. changed archive survives ORAS force-replace and pullback"
DEV_3="${WORK}/dev3"; mkdir -p "${DEV_3}"
archive_3="$(package_chart "${DEV_3}")"
normalize_chart_package "${archive_3}" demo "${REVISION_B}"
push_dir="${DEV_3}/push"; mkdir -p "${push_dir}"
cp "${archive_3}" "${push_dir}/demo-0.0.0-dev.tgz"
printf '{}\n' > "${push_dir}/.oras-helm-config.json"
(
    cd "${push_dir}"
    oras push --plain-http --force \
        --config ".oras-helm-config.json:application/vnd.cncf.helm.config.v1+json" \
        "${REGISTRY}/charts/demo:0.0.0-dev" \
        "demo-0.0.0-dev.tgz:application/vnd.cncf.helm.chart.content.v1.tar+gzip" >/dev/null
)
resolved="$(oras resolve --plain-http "${REGISTRY}/charts/demo:0.0.0-dev")"
echo "floating tag now resolves to ${resolved}"
PULL_2="${WORK}/pull2"; mkdir -p "${PULL_2}"
helm pull "oci://${REGISTRY}/charts/demo" --version 0.0.0-dev --destination "${PULL_2}" >/dev/null
cmp -s "${archive_3}" "${PULL_2}/demo-0.0.0-dev.tgz" \
    && echo "oras-force pullback byte-identical" \
    || fail "pulled archive differs after ORAS force-replace"
[[ "$(read_annotation "${PULL_2}/demo-0.0.0-dev.tgz")" == "${REVISION_B}" ]] \
    && echo "new revision survives ORAS force-replace" \
    || fail "revision mismatch after ORAS force-replace"

# --- Summary ------------------------------------------------------------------
echo
if [[ "${FAILURES}" -eq 0 ]]; then
    echo "ALL LOCAL PUBLISH E2E CHECKS PASSED"
else
    echo "LOCAL PUBLISH E2E FAILURES DETECTED"
    exit 1
fi
