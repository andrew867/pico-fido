#!/usr/bin/env bash
# Local / CI helper: Release UF2 with ENABLE_EDDSA=ON, default 2e8a:10fe.
# Usage: PICO_SDK_PATH=/path/to/pico-sdk ./workflows/build-eddsa-uf2.sh [pico|pico-ccid]
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROFILE="${1:-pico}"
BUILD_DIR="${ROOT}/build_eddsa_${PROFILE}"
OUT_DIR="${ROOT}/release_eddsa"

if [[ -z "${PICO_SDK_PATH:-}" ]]; then
  echo "PICO_SDK_PATH must point at raspberrypi/pico-sdk" >&2
  exit 1
fi

case "${PROFILE}" in
  pico) oath=OFF ;;
  pico-ccid) oath=ON ;;
  *)
    echo "Unsupported profile '${PROFILE}' (use pico or pico-ccid)" >&2
    exit 1
    ;;
esac

mkdir -p "${BUILD_DIR}" "${OUT_DIR}"
cmake -S "${ROOT}" -B "${BUILD_DIR}" \
  -DCMAKE_BUILD_TYPE=Release \
  -DPICO_BOARD=pico \
  -DENABLE_EDDSA=ON \
  -DENABLE_OATH_APP="${oath}" \
  -DENABLE_OTP_APP=OFF \
  -DPICO_SDK_PATH="${PICO_SDK_PATH}"

cmake --build "${BUILD_DIR}" --parallel "$(nproc)"

UF2="${BUILD_DIR}/pico_fido.uf2"
test -f "${UF2}"
cp -v "${UF2}" "${OUT_DIR}/pico_fido_${PROFILE}-eddsa.uf2"
echo "Wrote ${OUT_DIR}/pico_fido_${PROFILE}-eddsa.uf2"
echo "Flash via BOOTSEL → RPI-RP2 (see docs/eddsa-ci-flash.md)"
