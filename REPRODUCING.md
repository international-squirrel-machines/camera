# Reproducing the ISM Camera

The source baseline is [monorepo revision 1e7f6c93](https://github.com/squirelworks/international-squirrel-machines/tree/1e7f6c93bb9fa88a6060b67d5cb8532861da5914/camera). The standalone tree keeps `kicad/`, `fab/`, `firmware/`, and `shell/` at the repository root. Shared generators and the KiCad library are pinned checkouts exposed as `scripts/` and `common/`.
