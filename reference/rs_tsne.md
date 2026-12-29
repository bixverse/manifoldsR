# tSNE implementation

**\[experimental\]** Leverages the tSNE implementation in manifolds-rs -
a very fast Rust-based implementation. `"bh"` and `"bh_qd"` tend to be
faster on smaller datasets, the FFT variants `"fft"`, `"fft_3k"` and
`"fft_spline"` on large ones.

## Usage

``` r
rs_tsne(embd, n_dim, perplexity, approx_type, tsne_params, seed, verbose)
```

## Arguments

- embd:

  Numerical matrix. The data to use to generate the embeddings. Should
  be of dimensions samples x features.

- n_dim:

  Integer. Number of tSNE dimensions to return. Needs to be two, others
  are not supported.

- perplexity:

  Numeric. The tSNE perplexity parameter.

- approx_type:

  String. One of `c("bh", "bh_qd", "fft", "fft_3k", "fft_spline")`.
  Which of the approximations to use.

- tsne_params:

  Named list. List that contains all of the key parameters for the tSNE
  generation.

- seed:

  Integer. Seed for reproducibility.

- verbose:

  Integer. If `0L` -\> silent or `1L` for normal verbosity; `2L` for
  detailed verbosity.

## Value

The tSNE embeddings.
