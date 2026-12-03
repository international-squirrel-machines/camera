# ISM Camera

The [device guide](camera/README.md) covers PCB, enclosure, firmware, and inputs. This repository preserves device and generator history from the [original hardware repository](https://github.com/squirelworks/international-squirrel-machines/tree/98f5c515602d6a5f3428cb543b7c2596f46ca887/camera).

## Clean-checkout builds

Use Linux with KiCad 8, its Python bindings and standard libraries, OpenSCAD, CMake, Ninja, the ARM bare-metal toolchain, and the Pico SDK at `a1438df` with its submodules. Set `PICO_SDK_PATH` to that SDK checkout.

```sh
python3 scripts/build_camera.py
bash camera/shell/export.sh
cmake -S camera/firmware -B build -G Ninja -DPICO_BOARD=pico
cmake --build build --target ism_camera
```

The device generator lives in this repository. Shared `common/kicad` and `scripts/ism_hw` are checked in at the original hardware revision `98f5c515602d6a5f3428cb543b7c2596f46ca887`.

## Migration evidence

Device output parity CI rebuilds the pinned original and this checkout with the same installed tool versions. It requires fresh zero-error ERC and DRC reports. It compares schematic content with internal IDs normalized and PCB objects with independent UUID declarations and their serialization order normalized. It compares Gerber geometry, polarity and attributes with Gerbonara, and drill output with timestamps removed. It also verifies BOM, pick-and-place, oriented STL meshes, STEP files and the RP2040 UF2. The run publishes tool versions, artifacts, and comparable SHA-256 hashes. The original STEP files are placeholders. This comparison does not establish physical operation or manufacturing readiness.

KiCad 8.0.9 puts pin coordinates on a separate line. The original generator stops at its first power pin with that input. For the CAD comparison, CI applies the same whitespace-only parser fix to the temporary original baseline checkout. The source repository is preserved.

CI runs the CAD comparison in the official KiCad 8.0.9 image pinned by digest. The firmware and mechanical builds use the Ubuntu runner's toolchain.
