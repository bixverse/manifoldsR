## Update

This is an update from 0.5.0 to 0.8.0. Versions 0.6.0 and 0.7.0 were only
released on GitHub and r-universe. User-visible changes since 0.5.0:

- New `ncvis()` and `localmap()` embeddings, a PiPNN nearest neighbour
  backend and the ibUMAP optimisers for `umap()`.
- `kmeans_cluster()` defaults to e-means; `method = "full"` is deprecated in
  favour of `"lloyd"`.
- Everything runs in `f32`: the `use_high_precision` argument is gone, and
  `params_nn()` dropped three arguments.
- Newer versions of the Rust crates change results at the same seed for most
  methods. NEWS.md lists the details.
- The repository and website moved from the GregorLueg GitHub account to the
  bixverse organisation. The maintainer is unchanged.

## Reverse dependencies

None on CRAN.

## Rust

The setup is the same as in 0.5.0:

- All crates are vendored in `src/rust/vendor.tar.xz` (xz compressed) and the
  build runs `cargo build --offline -j 2`, so nothing is downloaded at install.
- `CARGO_HOME` points into `src/.cargo` during the build and is removed
  afterwards, so nothing is written to the user's home directory.
- The rustc and cargo versions are printed by `configure` before compilation.
- Authors and licences of all vendored crates are in `inst/AUTHORS` and
  referenced from the `Authors@R` and `Copyright` fields.
- Rayon's thread pool is capped at two threads when `_R_CHECK_LIMIT_CORES_` is
  set, unless the user already set `RAYON_NUM_THREADS`.

The tarball is 8.8 MB, almost all of it the vendored crates
(`vendor.tar.xz` is 8.1 MB).

## R CMD check results

- Local: macOS arm64, R 4.6.1, `--as-cran --no-manual`. 0 errors, 1 warning
  (no `checkbashisms` on that machine), 1 note: the new bixverse URLs, which
  404'd before the repository moved. They resolve now.
- win-builder: R-devel (2026-12-18 r91115 ucrt). 0 errors, 0 warnings, 1
  note: possibly misspelled words in DESCRIPTION. Artemenkov, Panov and Bessa
  are author names; NCVis and LocalMAP are method names.
- GitHub Actions (R release): Ubuntu, macOS arm64, macOS x86_64 and
  Windows, all OK.

The installed size is 20.9 MB, of which `libs` is 20.0 MB: the statically
linked Rust library.
