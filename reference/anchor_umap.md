# Rust-based anchor UMAP

Performs anchor UMAP dimensionality reduction on the input data. Anchor
UMAP is UMAP with an added term that keeps the order of large distances,
so clusters that are close in the data tend to be close in the
embedding. Plain UMAP is free to place them anywhere. This function
provides a user-friendly interface with input validation before calling
the Rust implementation.

## Usage

``` r
anchor_umap(
  data,
  knn = NULL,
  n_dim = 2L,
  k = 15L,
  min_dist = 0.5,
  spread = 1,
  knn_method = c("nndescent", "kmknn", "balltree", "hnsw", "annoy", "exhaustive", "ivf",
    "pipnn"),
  nn_params = params_nn(),
  umap_params = params_umap(optimiser = "ibumap"),
  anchor_params = params_anchor_umap(),
  seed = 42L,
  .verbose = TRUE
)
```

## Arguments

- data:

  Numerical matrix or data frame. The data to embed of shape samples x
  features. Will be coerced to a matrix.

- knn:

  Optional `NearestNeighbours` class. If provided, anchor UMAP will skip
  the k-nearest neighbour graph generation and use this one. A wider
  graph is cut to `k`, with a warning on stderr. Defaults to `NULL`.

- n_dim:

  Integer. Number of dimensions in the embedding space. Currently only
  `2L` is supported. Defaults to `2L`.

- k:

  Integer. Number of nearest neighbours to consider for manifold
  approximation. Larger values result in more global structure being
  preserved. Defaults to `15L`.

- min_dist:

  Numeric. Minimum distance between points in the embedding. Controls
  how tightly points are packed. Smaller values result in more clustered
  embeddings. Must be \>= 0. Defaults to `0.5`.

- spread:

  Numeric. Effective scale of embedded points. Determines the scale at
  which embedded points will be spread out. Defaults to `1.0`.

- knn_method:

  Character. (Approximate) Nearest neighbour method to use. One of
  `"kmknn"`, `"hnsw"`, `"annoy"`, `"nndescent"`, `"balltree"`, `"ivf"`,
  `"pipnn"` or `"exhaustive"`. Defaults to `"nndescent"`.

- nn_params:

  Named list. Nearest neighbour search parameters, see
  [`params_nn()`](https://bixverse.github.io/manifoldsR/reference/params_nn.md).

- umap_params:

  Named list. UMAP algorithm parameters, see
  [`params_umap()`](https://bixverse.github.io/manifoldsR/reference/params_umap.md).
  The optimiser needs to be one of `"ibumap"`, `"ibumap_moments"` or
  `"adam_parallel"`. Defaults to `params_umap(optimiser = "ibumap")`.

- anchor_params:

  Named list. Parameters of the global term, see
  [`params_anchor_umap()`](https://bixverse.github.io/manifoldsR/reference/params_anchor_umap.md).

- seed:

  Integer. Random seed for reproducibility. Defaults to `42L`.

- .verbose:

  Logical or integer. Controls verbosity. `TRUE` or `1L` prints timed
  stages and epochs every 50, `2L` adds parameters and the kNN
  internals, `FALSE` or `0L` is silent. Defaults to `TRUE`.

## Value

A numerical matrix with dimensions samples x n_dim containing the anchor
UMAP embedding.

## Details

The term compares every point with a small set of random landmarks and
is only active over the first `end` of the epochs, after that plain UMAP
separates the clusters again. That makes it a milder correction than
[`anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/anchor_tsne.md).
The distances are measured in `data` with the metric in
[`params_nn()`](https://bixverse.github.io/manifoldsR/reference/params_nn.md),
so a batch effect in there ends up in the arrangement. The global term
follows AnchorMap, which itself is a t-SNE.

## References

Gildenblat & Pahnke, AnchorMap, 2026

## Examples

``` r
d <- manifold_synthetic_data(type = "clusters", n_samples = 500L)
emb <- anchor_umap(d$data, .verbose = FALSE)
dim(emb)
#> [1] 500   2
```
