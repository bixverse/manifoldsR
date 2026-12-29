# Rust-based anchor t-SNE

Performs anchor t-SNE dimensionality reduction on the input data. Anchor
t-SNE is t-SNE with an added term that keeps the order of large
distances, so clusters that are close in the data tend to be close in
the embedding. Plain t-SNE is free to place them anywhere. Unlike
[`dreams()`](https://bixverse.github.io/manifoldsR/reference/dreams.md)
it pulls towards no particular layout. This function provides a
user-friendly interface with input validation before calling the Rust
implementation.

## Usage

``` r
anchor_tsne(
  data,
  knn = NULL,
  n_dim = 2L,
  perplexity = 30,
  approx_type = c("fft_spline", "fft", "fft_3k"),
  knn_method = c("ivf", "kmknn", "balltree", "hnsw", "annoy", "nndescent", "exhaustive",
    "pipnn"),
  nn_params = params_nn(),
  tsne_params = params_tsne(),
  anchor_params = params_anchor_tsne(),
  seed = 42L,
  .verbose = TRUE
)
```

## Arguments

- data:

  Numerical matrix or data frame. The data to embed of shape samples x
  features. Will be coerced to a matrix.

- knn:

  Optional `NearestNeighbours` class. If provided, anchor t-SNE will
  skip the k-nearest neighbour graph generation and use this one. Needs
  more neighbours than `perplexity`; the internal search uses
  `3 * perplexity`. Defaults to `NULL`.

- n_dim:

  Integer. Number of dimensions in the embedding space. Currently only
  `2L` is supported. Defaults to `2L`.

- perplexity:

  Numeric. Perplexity parameter, related to the number of nearest
  neighbours used in manifold learning. Typical values are between 5
  and 50. Defaults to `30.0`.

- approx_type:

  Character. Approximation method for computing repulsive forces. One of
  `"fft_spline"` for FFT-accelerated interpolation on a spline grid,
  `"fft"` for the original FFT interpolation or `"fft_3k"` for the
  three-kernel variant of the latter. The Barnes-Hut ones of
  [`tsne()`](https://bixverse.github.io/manifoldsR/reference/tsne.md) do
  not have the global term. Defaults to `"fft_spline"`.

- knn_method:

  Character. (Approximate) Nearest neighbour method to use. One of
  `"kmknn"`, `"hnsw"`, `"annoy"`, `"nndescent"`, `"balltree"`, `"ivf"`,
  `"pipnn"` or `"exhaustive"`. Defaults to `"ivf"`.

- nn_params:

  Named list. Nearest neighbour search parameters, see
  [`params_nn()`](https://bixverse.github.io/manifoldsR/reference/params_nn.md).

- tsne_params:

  Named list. t-SNE algorithm parameters, see
  [`params_tsne()`](https://bixverse.github.io/manifoldsR/reference/params_tsne.md).
  With `lr = NULL` the learning rate is `max(n_samples, 200)`, higher
  than in
  [`tsne()`](https://bixverse.github.io/manifoldsR/reference/tsne.md).

- anchor_params:

  Named list. Parameters of the global term, see
  [`params_anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/params_anchor_tsne.md).

- seed:

  Integer. Random seed for reproducibility.

- .verbose:

  Logical or integer. Controls verbosity. `TRUE` or `1L` prints timed
  stages and epochs every 50, `2L` adds parameters and the kNN
  internals, `FALSE` or `0L` is silent. Defaults to `TRUE`.

## Value

A numerical matrix with dimensions samples x n_dim containing the anchor
t-SNE embedding.

## Details

The number of neighbours will be `3 * perplexity`, as this is a usual
default in tSNE. The term compares every point with a small set of
random landmarks, from the end of the early exaggeration on. The
distances are measured in `data` with the metric in
[`params_nn()`](https://bixverse.github.io/manifoldsR/reference/params_nn.md),
so a batch effect in there ends up in the arrangement. The global term
follows AnchorMap, but this is not a port of it.

## References

Gildenblat & Pahnke, AnchorMap, 2026

## Examples

``` r
d <- manifold_synthetic_data(type = "clusters", n_samples = 500L)
emb <- anchor_tsne(d$data, .verbose = FALSE)
dim(emb)
#> [1] 500   2
```
