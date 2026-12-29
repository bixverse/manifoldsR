# Internal helper to prepare the anchor UMAP parameters

Anchor UMAP takes the same parameters as UMAP plus the knobs of the
global term, so this delegates to
[`.prepare_umap_params()`](https://bixverse.github.io/manifoldsR/reference/dot-prepare_umap_params.md)
and appends them.

## Usage

``` r
.prepare_anchor_umap_params(
  n,
  min_dist,
  spread,
  knn_method,
  nn_params,
  umap_params,
  anchor_params,
  .verbose = TRUE
)
```

## Arguments

- n:

  Integer. Number of samples in the data set

- min_dist:

  Numeric. Minimum distance between embedded points.

- spread:

  Numeric. Effective scale of embedded points.

- knn_method:

  String. Method to use to generate the kNN graph.

- nn_params:

  Named list. The nearest neighbour search parameters.

- umap_params:

  Named list. The UMAP-specific parameters.

- anchor_params:

  Named list. The parameters of the global term.

- .verbose:

  Logical or integer `0L` to `2L`. Controls verbosity.

## Value

Returns the list of final parameters.
