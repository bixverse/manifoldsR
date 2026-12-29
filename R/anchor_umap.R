# anchor umap ------------------------------------------------------------------

## param combination -----------------------------------------------------------

#' Internal helper to prepare the anchor UMAP parameters
#'
#' @description Anchor UMAP takes the same parameters as UMAP plus the knobs of
#' the global term, so this delegates to [.prepare_umap_params()] and appends
#' them.
#'
#' @param n Integer. Number of samples in the data set
#' @param min_dist Numeric. Minimum distance between embedded points.
#' @param spread Numeric. Effective scale of embedded points.
#' @param knn_method String. Method to use to generate the kNN graph.
#' @param nn_params Named list. The nearest neighbour search parameters.
#' @param umap_params Named list. The UMAP-specific parameters.
#' @param anchor_params Named list. The parameters of the global term.
#' @param .verbose Logical or integer `0L` to `2L`. Controls verbosity.
#'
#' @return Returns the list of final parameters.
#'
#' @export
#'
#' @keywords internal
.prepare_anchor_umap_params <- function(
  n,
  min_dist,
  spread,
  knn_method,
  nn_params,
  umap_params,
  anchor_params,
  .verbose = TRUE
) {
  # checks
  assertAnchorParams(anchor_params)

  final_params <- .prepare_umap_params(
    n = n,
    min_dist = min_dist,
    spread = spread,
    knn_method = knn_method,
    nn_params = nn_params,
    umap_params = umap_params,
    .verbose = .verbose
  )

  c(final_params, anchor_params)
}

## main function ---------------------------------------------------------------

#' Rust-based anchor UMAP
#'
#' @description Performs anchor UMAP dimensionality reduction on the input
#' data. Anchor UMAP is UMAP with an added term that keeps the order of large
#' distances, so clusters that are close in the data tend to be close in the
#' embedding. Plain UMAP is free to place them anywhere. This function provides
#' a user-friendly interface with input validation before calling the Rust
#' implementation.
#'
#' @details The term compares every point with a small set of random landmarks
#' and is only active over the first `end` of the epochs, after that plain UMAP
#' separates the clusters again. That makes it a milder correction than
#' [anchor_tsne()]. The distances are measured in `data` with the metric in
#' [params_nn()], so a batch effect in there ends up in the arrangement. The
#' global term follows AnchorMap, which itself is a t-SNE.
#'
#' @param data Numerical matrix or data frame. The data to embed of shape
#' samples x features. Will be coerced to a matrix.
#' @param knn Optional `NearestNeighbours` class. If provided, anchor UMAP will
#' skip the k-nearest neighbour graph generation and use this one. A wider graph
#' is cut to `k`, with a warning on stderr. Defaults to `NULL`.
#' @param n_dim Integer. Number of dimensions in the embedding space.
#' Currently only `2L` is supported. Defaults to `2L`.
#' @param k Integer. Number of nearest neighbours to consider for manifold
#' approximation. Larger values result in more global structure being
#' preserved. Defaults to `15L`.
#' @param min_dist Numeric. Minimum distance between points in the embedding.
#' Controls how tightly points are packed. Smaller values result in more
#' clustered embeddings. Must be >= 0. Defaults to `0.5`.
#' @param spread Numeric. Effective scale of embedded points. Determines the
#' scale at which embedded points will be spread out. Defaults to `1.0`.
#' @param knn_method Character. (Approximate) Nearest neighbour method to use.
#' One of `"kmknn"`, `"hnsw"`, `"annoy"`, `"nndescent"`, `"balltree"`,
#' `"ivf"`, `"pipnn"` or `"exhaustive"`. Defaults to `"nndescent"`.
#' @param nn_params Named list. Nearest neighbour search parameters, see
#' [params_nn()].
#' @param umap_params Named list. UMAP algorithm parameters, see
#' [params_umap()]. The optimiser needs to be one of `"ibumap"`,
#' `"ibumap_moments"` or `"adam_parallel"`. Defaults to
#' `params_umap(optimiser = "ibumap")`.
#' @param anchor_params Named list. Parameters of the global term, see
#' [params_anchor_umap()].
#' @param seed Integer. Random seed for reproducibility. Defaults to `42L`.
#' @param .verbose Logical or integer. Controls verbosity. `TRUE` or `1L` prints
#' timed stages and epochs every 50, `2L` adds parameters and the kNN internals,
#' `FALSE` or `0L` is silent. Defaults to `TRUE`.
#'
#' @return A numerical matrix with dimensions samples x n_dim containing
#' the anchor UMAP embedding.
#'
#' @export
#'
#' @references Gildenblat & Pahnke, AnchorMap, 2026
#'
#' @examples
#' d <- manifold_synthetic_data(type = "clusters", n_samples = 500L)
#' emb <- anchor_umap(d$data, .verbose = FALSE)
#' dim(emb)
anchor_umap <- function(
  data,
  knn = NULL,
  n_dim = 2L,
  k = 15L,
  min_dist = 0.5,
  spread = 1.0,
  knn_method = c(
    "nndescent",
    "kmknn",
    "balltree",
    "hnsw",
    "annoy",
    "exhaustive",
    "ivf",
    "pipnn"
  ),
  nn_params = params_nn(),
  umap_params = params_umap(optimiser = "ibumap"),
  anchor_params = params_anchor_umap(),
  seed = 42L,
  .verbose = TRUE
) {
  # transformation
  if (is.data.frame(data)) {
    data <- as.matrix(data)
  }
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
  checkmate::qassert(k, "I1[2,)")
  checkmate::qassert(min_dist, "N1[0,)")
  checkmate::qassert(spread, "N1[0,)")
  assertAnchorParams(anchor_params)
  checkmate::qassert(.verbose, c("B1", "I1[0, 2]"))
  checkmate::qassert(seed, "I1")

  final_anchor_params <- .prepare_anchor_umap_params(
    n = nrow(data),
    min_dist = min_dist,
    spread = spread,
    knn_method = knn_method,
    nn_params = nn_params,
    umap_params = umap_params,
    anchor_params = anchor_params,
    .verbose = .verbose
  )

  # check if knn was provided
  res <- if (!is.null(knn)) {
    rs_anchor_umap_from_knn(
      embd = data,
      knn_data = knn,
      n_dim = n_dim,
      min_dist = min_dist,
      spread = spread,
      k = k,
      anchor_params = final_anchor_params,
      seed = seed,
      verbose = parse_verbosity(.verbose)
    )
  } else {
    rs_anchor_umap(
      embd = data,
      n_dim = n_dim,
      min_dist = min_dist,
      spread = spread,
      k = k,
      anchor_params = final_anchor_params,
      seed = seed,
      verbose = parse_verbosity(.verbose)
    )
  }

  res
}
