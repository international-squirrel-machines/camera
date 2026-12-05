# Reproducing the ISM Camera

The source baseline is [monorepo revision 1e7f6c93](https://github.com/squirelworks/international-squirrel-machines/tree/1e7f6c93bb9fa88a6060b67d5cb8532861da5914/camera). The standalone tree keeps `kicad/`, `fab/`, `firmware/`, `shell/`, and the device-owned `scripts/build_camera.py` at the repository root. Shared `ism_hw` helpers and the KiCad library are pinned checkouts of `ism-hardware-build-tools` and `ism-kicad-library`, exposed as `scripts/` and `common/` (with this repo’s generator overlaid onto `scripts/`).
