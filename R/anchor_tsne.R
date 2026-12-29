# anchor tsne ------------------------------------------------------------------

## param combination -----------------------------------------------------------

#' Internal helper to prepare the anchor t-SNE parameters
#'
#' @description Anchor t-SNE takes the same parameters as t-SNE plus the knobs
#' of the global term, so this delegates to [.prepare_tsne_params()] and
#' appends them.
#'
#' @param knn_method String. Method to use to generate the kNN graph.
#' @param nn_params Named list. The nearest neighbour search parameters.
#' @param tsne_params Named list. The t-SNE-specific parameters.
#' @param anchor_params Named list. The parameters of the global term.
#'
#' @return Returns the list of final parameters.
#'
#' @export
#'
#' @keywords internal
.prepare_anchor_tsne_params <- function(
  knn_method,
  nn_params,
  tsne_params,
  anchor_params
) {
  # checks
  assertAnchorParams(anchor_params)

  final_params <- .prepare_tsne_params(
    knn_method = knn_method,
    nn_params = nn_params,
    tsne_params = tsne_params
  )

  c(final_params, anchor_params)
}

## main function ---------------------------------------------------------------

#' Rust-based anchor t-SNE
#'
#' @description Performs anchor t-SNE dimensionality reduction on the input
#' data. Anchor t-SNE is t-SNE with an added term that keeps the order of large
#' distances, so clusters that are close in the data tend to be close in the
#' embedding. Plain t-SNE is free to place them anywhere. Unlike [dreams()] it
#' pulls towards no particular layout. This function provides a user-friendly
#' interface with input validation before calling the Rust implementation.
#'
#' @details The number of neighbours will be `3 * perplexity`, as this is a
#' usual default in tSNE. The term compares every point with a small set of
#' random landmarks, from the end of the early exaggeration on. The distances
#' are measured in `data` with the metric in [params_nn()], so a batch effect in
#' there ends up in the arrangement. The global term follows AnchorMap, but this
#' is not a port of it.
#'
#' @param data Numerical matrix or data frame. The data to embed of shape
#' samples x features. Will be coerced to a matrix.
#' @param knn Optional `NearestNeighbours` class. If provided, anchor t-SNE will
#' skip the k-nearest neighbour graph generation and use this one. Needs more
#' neighbours than `perplexity`; the internal search uses `3 * perplexity`.
#' Defaults to `NULL`.
#' @param n_dim Integer. Number of dimensions in the embedding space.
#' Currently only `2L` is supported. Defaults to `2L`.
#' @param perplexity Numeric. Perplexity parameter, related to the number of
#' nearest neighbours used in manifold learning. Typical values are between
#' 5 and 50. Defaults to `30.0`.
#' @param approx_type Character. Approximation method for computing repulsive
#' forces. One of `"fft_spline"` for FFT-accelerated interpolation on a spline
#' grid, `"fft"` for the original FFT interpolation or `"fft_3k"` for the
#' three-kernel variant of the latter. The Barnes-Hut ones of [tsne()] do not
#' have the global term. Defaults to `"fft_spline"`.
#' @param knn_method Character. (Approximate) Nearest neighbour method to use.
#' One of `"kmknn"`, `"hnsw"`, `"annoy"`, `"nndescent"`, `"balltree"`,
#' `"ivf"`, `"pipnn"` or `"exhaustive"`. Defaults to `"ivf"`.
#' @param nn_params Named list. Nearest neighbour search parameters, see
#' [params_nn()].
#' @param tsne_params Named list. t-SNE algorithm parameters, see
#' [params_tsne()]. With `lr = NULL` the learning rate is
#' `max(n_samples, 200)`, higher than in [tsne()].
#' @param anchor_params Named list. Parameters of the global term, see
#' [params_anchor_tsne()].
#' @param seed Integer. Random seed for reproducibility.
#' @param .verbose Logical or integer. Controls verbosity. `TRUE` or `1L` prints
#' timed stages and epochs every 50, `2L` adds parameters and the kNN internals,
#' `FALSE` or `0L` is silent. Defaults to `TRUE`.
#'
#' @return A numerical matrix with dimensions samples x n_dim containing
#' the anchor t-SNE embedding.
#'
#' @export
#'
#' @references Gildenblat & Pahnke, AnchorMap, 2026
#'
#' @examples
#' d <- manifold_synthetic_data(type = "clusters", n_samples = 500L)
#' emb <- anchor_tsne(d$data, .verbose = FALSE)
#' dim(emb)
anchor_tsne <- function(
  data,
  knn = NULL,
  n_dim = 2L,
  perplexity = 30.0,
  approx_type = c("fft_spline", "fft", "fft_3k"),
  knn_method = c(
    "ivf",
    "kmknn",
    "balltree",
    "hnsw",
    "annoy",
    "nndescent",
    "exhaustive",
    "pipnn"
  ),
  nn_params = params_nn(),
  tsne_params = params_tsne(),
  anchor_params = params_anchor_tsne(),
  seed = 42L,
  .verbose = TRUE
) {
  if (is.data.frame(data)) {
    data <- as.matrix(data)
  }
  approx_type <- match.arg(approx_type)
  knn_method <- match.arg(knn_method)

  checkmate::assert_matrix(
    data,
    mode = "numeric",
    any.missing = FALSE,
    min.rows = 2,
    min.cols = 1
  )
  checkmate::assert(
    checkmate::testNull(knn),
    checkmate::testClass(knn, "NearestNeighbours")
  )
  checkmate::qassert(n_dim, "I1[2,2]")
  checkmate::qassert(perplexity, "N1[1,)")
  checkmate::assertChoice(
    approx_type,
    c("fft_spline", "fft", "fft_3k")
  )
  checkmate::assertChoice(
    knn_method,
    c(
      "kmknn",
      "hnsw",
      "annoy",
      "nndescent",
      "balltree",
      "exhaustive",
      "ivf",
      "pipnn"
    )
  )
  assertNnParams(nn_params)
  assertTsneParams(tsne_params)
  assertAnchorParams(anchor_params)
  checkmate::qassert(seed, "I1")
  checkmate::qassert(.verbose, c("B1", "I1[0, 2]"))

  final_anchor_params <- .prepare_anchor_tsne_params(
    knn_method = knn_method,
    nn_params = nn_params,
    tsne_params = tsne_params,
    anchor_params = anchor_params
  )

  res <- if (!is.null(knn)) {
    rs_anchor_tsne_from_knn(
      embd = data,
      knn_data = knn,
      n_dim = as.integer(n_dim),
      perplexity = perplexity,
      approx_type = approx_type,
      anchor_params = final_anchor_params,
      seed = seed,
      verbose = parse_verbosity(.verbose)
    )
  } else {
    rs_anchor_tsne(
      embd = data,
      n_dim = as.integer(n_dim),
      perplexity = perplexity,
      approx_type = approx_type,
      anchor_params = final_anchor_params,
      seed = seed,
      verbose = parse_verbosity(.verbose)
    )
  }

  res
}
