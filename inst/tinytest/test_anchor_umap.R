# anchor umap tests ------------------------------------------------------------

source("./utils_test.R")

n_samples <- 100L
n_samples_global <- 600L

## synthetic data --------------------------------------------------------------

zeallot::`%<-%`(
  c(cluster_data, cluster_membership),
  rs_data_clusters(
    n_samples = n_samples,
    dim = 32L,
    n_clusters = 3L,
    seed = 42L
  )
)

# subclusters within supergroups - the global layout is what the term keeps
hierarchical_data <- rs_data_hierarchical(
  n_samples = n_samples_global,
  dim = 32L,
  n_supergroups = 4L,
  n_subclusts = 3L,
  supergroup_spread = 15.0,
  subcluster_spread = 2.0,
  point_std = 0.4,
  seed = 42L
)

## knn graph -------------------------------------------------------------------

exhaustive <- generate_knn_graph(
  data = cluster_data,
  k = 15L,
  knn_method = "exhaustive",
  .verbose = FALSE
)

## helpers ---------------------------------------------------------------------

run_cluster <- function(data = cluster_data, ...) {
  anchor_umap(data = data, ..., seed = 42L, .verbose = FALSE)
}

run_global <- function(...) {
  anchor_umap(
    data = hierarchical_data$data,
    ...,
    seed = 42L,
    .verbose = FALSE
  )
}

expect_embedding <- function(embd, info) {
  sep <- check_cluster_separation(embd, cluster_membership)
  expect_true(
    current = checkmate::testMatrix(
      x = embd,
      mode = "numeric",
      any.missing = FALSE,
      nrows = n_samples,
      ncols = 2L
    ) &&
      mean(sep$within_dists) < mean(sep$between_dists),
    info = info
  )
}

# tests ------------------------------------------------------------------------

## general wrapper -------------------------------------------------------------

anchor_res <- run_cluster()

expect_embedding(anchor_res, info = "anchor_umap separates clusters")

expect_equal(
  current = run_cluster(data = as.data.frame(cluster_data)),
  target = anchor_res,
  info = "anchor_umap df is the same as matrix"
)

expect_equal(
  current = run_cluster(),
  target = anchor_res,
  info = "anchor_umap is reproducible with the same seed"
)

expect_embedding(
  run_cluster(knn = exhaustive),
  info = "anchor_umap from pre-computed knn separates clusters"
)

## optimisers ------------------------------------------------------------------

for (optimiser in c("ibumap_moments", "adam_parallel")) {
  expect_embedding(
    run_cluster(umap_params = params_umap(optimiser = optimiser)),
    info = sprintf("anchor_umap with %s separates clusters", optimiser)
  )
}

## global structure ------------------------------------------------------------

anchor_global <- run_global()

plain_global <- umap(
  data = hierarchical_data$data,
  umap_params = params_umap(optimiser = "ibumap"),
  seed = 42L,
  .verbose = FALSE
)

# measured: umap 0.53 - 0.74, anchor umap 0.94 - 0.97 over four data seeds
expect_true(
  current = global_preservation(
    hierarchical_data$data,
    anchor_global,
    hierarchical_data$subgroup
  ) >
    global_preservation(
      hierarchical_data$data,
      plain_global,
      hierarchical_data$subgroup
    ) +
      0.15,
  info = "anchor_umap preserves the subcluster layout better than the plain method"
)

## parameters ------------------------------------------------------------------

expect_equal(
  current = run_global(anchor_params = params_anchor_umap(weight = 0)),
  target = plain_global,
  info = "anchor_umap with weight = 0 recovers the plain method"
)

expect_equal(
  current = run_global(anchor_params = params_anchor_umap(weight = 1L)),
  target = run_global(anchor_params = params_anchor_umap(weight = 1)),
  info = "anchor_umap treats an integer weight like a double"
)

# a renamed key would silently fall back to the Rust default
knobs <- list(
  weight = 1,
  end = 0.5,
  fade = 0.05,
  n_landmarks = 10L,
  refresh = 9L
)

for (knob in names(knobs)) {
  expect_false(
    current = identical(
      run_global(anchor_params = do.call(params_anchor_umap, knobs[knob])),
      anchor_global
    ),
    info = sprintf("anchor_umap passes `%s` on to Rust", knob)
  )
}

## errors ----------------------------------------------------------------------

expect_error(
  current = params_anchor_umap(weight = -1),
  info = "anchor_umap negative weight errors"
)

expect_error(
  current = params_anchor_umap(end = 1.5),
  info = "anchor_umap end outside [0, 1] errors"
)

expect_error(
  current = run_cluster(n_dim = 3L),
  info = "anchor_umap in 3D errors"
)

expect_error(
  current = run_cluster(umap_params = params_umap(optimiser = "sgd")),
  pattern = "not supported",
  info = "anchor_umap with an unsupported optimiser errors"
)
