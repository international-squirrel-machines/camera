# Reproducing the ISM Camera

The source baseline is [monorepo revision 1e7f6c93](https://github.com/squirelworks/international-squirrel-machines/tree/1e7f6c93bb9fa88a6060b67d5cb8532861da5914/camera). The standalone tree keeps `kicad/`, `fab/`, `firmware/`, and `shell/` at the repository root. Shared generators and the KiCad library are pinned checkouts exposed as `scripts/` and `common/`.

The [parity workflow](.github/workflows/parity.yml) prepares both checkouts and runs `bash .github/check-parity.sh firmware`, `bash .github/check-parity.sh board`, and `bash .github/check-parity.sh mechanical` in independent jobs. The jobs upload the Git revisions and the outputs used for comparison. The mechanical export preserves the source STL geometry and the source's STEP placeholders.
