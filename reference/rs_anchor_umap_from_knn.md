# Anchor UMAP implementation

**\[experimental\]** Wraps the anchor UMAP implementation in
manifolds-rs. Anchor UMAP is UMAP with an added term that keeps the
order of large distances. This version uses a pre-computed kNN graph,
please see
[`new_nearest_neighbour()`](https://bixverse.github.io/manifoldsR/reference/new_nearest_neighbour.md).

## Usage

``` r
rs_anchor_umap_from_knn(
  embd,
  knn_data,
  n_dim,
  min_dist,
  spread,
  k,
  anchor_params,
  seed,
  verbose
)
```

## Arguments

- embd:

  Numerical matrix. The data to use to generate the embeddings. Should
  be of dimensions samples x features.

- knn_data:

  `NearestNeighbours` class from R.

- n_dim:

  Integer. Number of anchor UMAP dimensions to return. Needs to be two,
  others are not supported.

- min_dist:

  Numeric. Minimum distance to use.

- spread:

  Numeric. Spread parameter to use.

- k:

  Integer. Number of nearest neighbours to consider

- anchor_params:

  Named list. List that contains all of the key parameters for the
  anchor UMAP generation, i.e. the UMAP ones plus the ones of
  [`params_anchor_umap()`](https://bixverse.github.io/manifoldsR/reference/params_anchor_umap.md).

- seed:

  Integer. Seed for reproducibility.

- verbose:

  Integer. If `0L` -\> silent or `1L` for normal verbosity; `2L` for
  detailed verbosity.

## Value

The anchor UMAP embeddings.

## References

Gildenblat & Pahnke, AnchorMap, 2026
