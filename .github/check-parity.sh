#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
source="$root/.deps/source"
artifacts="$root/artifacts"
mkdir -p "$artifacts"
git -C "$root" rev-parse HEAD > "$artifacts/destination-revision.txt"
git -C "$source" rev-parse HEAD > "$artifacts/source-revision.txt"

# KiCad 8.0.9 splits pin header and position across lines. Apply only this
# whitespace-compatible parser fix to scratch generator copies.
patch_pin_parser() {
  local script="$1"
  python3 - "$script" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
before = r"\(pin \w+ \w+ \(at ([-\d.]+) ([-\d.]+) [-\d.]+\)"
after = r"\(pin\s+\w+\s+\w+\s+\(at\s+([-\d.]+)\s+([-\d.]+)\s+[-\d.]+\)"
code = path.read_text(encoding="utf-8")
if before not in code:
    if r"\(pin\s+\w+\s+\w+\s+\(at\s+" in code:
        raise SystemExit(0)
    raise SystemExit(f"unexpected pin parser in {path}")
if code.count(before) != 1:
    raise SystemExit(f"unexpected baseline pin parser count in {path}")
path.write_text(code.replace(before, after), encoding="utf-8")
PY
}

# Flat device repos write kicad/fab at the checkout root (case/cpu pattern).
adapt_flat_generator() {
  local script="$1"
  python3 - "$script" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
code = path.read_text(encoding="utf-8")
code = code.replace('OUT = REPO_ROOT / "camera"', "OUT = REPO_ROOT")
code = code.replace("${KIPRJMOD}/../../common", "${KIPRJMOD}/../common")
code = code.replace("under `camera/shell/`", "under `shell/`")
path.write_text(code, encoding="utf-8")
PY
}

# scripts/ → .deps/build-tools makes Path.resolve() land under .deps; pin the device root.
fix_scripts_repo_root() {
  local device_root="$1"
  python3 - "$device_root" <<'PY'
from pathlib import Path
import re
import sys
root = Path(sys.argv[1])
path = root / "scripts" / "ism_hw" / "util.py"
text = path.read_text(encoding="utf-8")
replacement = f'REPO_ROOT = Path(r"{root}")'
text2, count = re.subn(
    r"^REPO_ROOT = Path\(__file__\)\.resolve\(\)\.parents\[\d+\]\s*$",
    replacement,
    text,
    count=1,
    flags=re.M,
)
if count != 1:
    raise SystemExit(f"failed to pin REPO_ROOT in {path}")
path.write_text(text2, encoding="utf-8")
PY
}

build_firmware() {
  (
    local project="$1" label="$2" work="$3"
    trap 'rm -rf -- "$work/source" "$work/build"' EXIT
    cp -a "$project/firmware" "$work/source"
    cmake -S "$work/source" -B "$work/build" -G Ninja -DPICO_BOARD=pico
    cmake --build "$work/build" --target ism_camera
    test -s "$work/build/ism_camera.uf2"
    cp "$work/build/ism_camera.uf2" "$artifacts/$label.uf2"
  )
}

generate_board() {
  local project="$1" generator="$2" helpers="$3" label="$4"
  local output="$artifacts/$label"
  mkdir -p "$output"
  rm -f "$project"/kicad/{erc,drc}.rpt "$project"/kicad/ism-camera.kicad_{pcb,sch,pro} \
    "$project"/fab/{BOM.csv,ism-camera-cpl.csv,ism-camera-gerbers.zip}
  PYTHONPATH="$helpers" /usr/bin/python3 "$generator" 2>&1 | tee "$output/generator.log"
  cp "$project"/kicad/{erc,drc}.rpt "$project"/kicad/ism-camera.kicad_{pcb,sch,pro} \
    "$project"/fab/{BOM.csv,ism-camera-cpl.csv,ism-camera-gerbers.zip} "$output/"
}

export_shell() {
  local project="$1" label="$2"
  local output="$artifacts/$label"
  mkdir -p "$output"
  rm -f "$project"/shell/{case_body,lens_tube,back_plate}.{stl,step}
  bash "$project/shell/export.sh"
  for name in case_body lens_tube back_plate; do
    for extension in stl step; do
      test -s "$project/shell/$name.$extension"
      cp "$project/shell/$name.$extension" "$output/"
    done
  done
}

case "$1" in
  firmware)
    firmware_work="$(mktemp -d "$root/.deps/firmware-parity.XXXXXX")"
    build_firmware "$source/camera" source "$firmware_work"
    build_firmware "$root" destination "$firmware_work"
    sha256sum "$artifacts"/{source,destination}.uf2
    cmp "$artifacts"/{source,destination}.uf2
    ;;
  board)
    ln -sfn "$root/.deps/library" "$root/common"
    ln -sfn "$root/.deps/build-tools" "$root/scripts"
    fix_scripts_repo_root "$root"
    patch_pin_parser "$source/scripts/build_camera.py"
    patch_pin_parser "$root/scripts/build_camera.py"
    adapt_flat_generator "$root/scripts/build_camera.py"
    generate_board "$source/camera" "$source/scripts/build_camera.py" "$source/scripts" source
    generate_board "$root" "$root/scripts/build_camera.py" "$root/scripts" destination
    PYTHONPATH="$root/scripts" /usr/bin/python3 "$root/.github/compare-parity.py" board "$artifacts/source" "$artifacts/destination"
    ;;
  mechanical)
    export_shell "$source/camera" source
    export_shell "$root" destination
    /usr/bin/python3 "$root/.github/compare-parity.py" mechanical "$artifacts/source" "$artifacts/destination"
    ;;
  *)
    echo "Expected firmware, board, or mechanical" >&2
    exit 2
    ;;
esac
