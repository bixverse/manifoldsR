# Anchor t-SNE implementation

**\[experimental\]** Wraps the anchor t-SNE implementation in
manifolds-rs. Anchor t-SNE is t-SNE with an added term that keeps the
order of large distances. This version uses a pre-computed kNN graph,
please see
[`new_nearest_neighbour()`](https://bixverse.github.io/manifoldsR/reference/new_nearest_neighbour.md).

## Usage

``` r
rs_anchor_tsne_from_knn(
  embd,
  knn_data,
  n_dim,
  perplexity,
  approx_type,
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

  Integer. Number of anchor t-SNE dimensions to return. Needs to be two,
  others are not supported.

- perplexity:

  Numeric. The tSNE perplexity parameter.

- approx_type:

  String. One of `c("fft_spline", "fft", "fft_3k")`. Which of the
  approximations to use. Barnes-Hut is not supported.

- anchor_params:

  Named list. List that contains all of the key parameters for the
  anchor t-SNE generation, i.e. the tSNE ones plus the ones of
  [`params_anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/params_anchor_tsne.md).

- seed:

  Integer. Seed for reproducibility.

- verbose:

  Integer. If `0L` -\> silent or `1L` for normal verbosity; `2L` for
  detailed verbosity.

## Value

The anchor t-SNE embeddings.

## References

Gildenblat & Pahnke, AnchorMap, 2026
