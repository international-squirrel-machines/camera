# ISM Camera

USB camera controller + enclosure. Original International Squirrel Machines design.

Generate: `python3 scripts/build_camera.py` — **ERC 0 / DRC 0**.

Image sensor is an off-board OV2640-class module on `J2`.

This repository preserves device history from the [original hardware repository](https://github.com/squirelworks/international-squirrel-machines/tree/1e7f6c93bb9fa88a6060b67d5cb8532861da5914/camera). This repo owns `scripts/build_camera.py`. Pin [`ism-kicad-library`](https://github.com/international-squirrel-machines/ism-kicad-library) (`03ef129` or newer main) as `common/`, and pin [`ism-hardware-build-tools`](https://github.com/international-squirrel-machines/ism-hardware-build-tools) (`c3c0c61` or newer main) as `scripts/` (CI overlays the device-owned generator for this flat layout).

## Clean-checkout builds

Use Linux with KiCad 8, its Python bindings and standard libraries, OpenSCAD, CMake, Ninja, the ARM bare-metal toolchain, and the Pico SDK at `a1438df` with its submodules. Set `PICO_SDK_PATH` to that SDK checkout. Pin and place the shared repos (or symlink their checkout roots) as `common/` and `scripts/`, then keep this repo’s `build_camera.py` on top of the build-tools checkout:

```sh
# ism-kicad-library @ 03ef129 or newer main → common/
# ism-hardware-build-tools @ c3c0c61 or newer main → scripts/ (overlay scripts/build_camera.py)
python3 scripts/build_camera.py
bash shell/export.sh
cmake -S firmware -B build -G Ninja -DPICO_BOARD=pico
cmake --build build --target ism_camera
```

## Fab ordering

1. `python3 scripts/build_camera.py`
2. Upload `fab/ism-camera-gerbers.zip`
3. SMT: CPL + `BOM.csv`
4. `cd shell && ./export.sh`

### Off-board BOM

- OV2640 (or compatible) camera module
- Lens / IR filter as required by module
- M2 screws (4×); USB-C cable

## Flash

```bash
cd firmware
mkdir -p build && cd build && cmake .. && make -j
# copy ism_camera.uf2 to RPI-RP2
```

VID/PID **0x1209 / 0x0011**.

## Steve interface

| Signal | Module pad | GPIO |
|--------|------------|------|
| CAM SDA/SCL | 2–3 | GP0–1 |
| XCLK/PCLK/VSYNC/HREF | 4–7 | GP2–5 |
| RST/PWDN | 8–9 | GP6–7 |
| D0–D3 | 10–13 | GP8–11 |
| BTN_SHUT/MODE | 19–20 | GP15–16 |
| USB | 16–17 | DM/DP |

## Related

- [#7](https://github.com/squirelworks/international-squirrel-machines/issues/7)
