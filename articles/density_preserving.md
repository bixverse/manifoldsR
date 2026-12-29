# Density- and distance-preserving embeddings

## Preserving density and global distances in manifoldsR

Both the UMAP and the t-SNE vignette carry the same two warnings.
Cluster sizes in the embedding mean nothing, and neither do the
distances between clusters. There is a fix for each: densMAP and den-SNE
for the sizes, anchor UMAP and anchor t-SNE for the distances. Sizes
first, [distances](#global-distances) further down.

A blob that looks twice as wide as its neighbour might be ten times
tighter in the input space. That is not a bug, it falls out of the loss.
Neither method has any term that cares how spread out a neighbourhood
was to begin with.

densMAP and den-SNE fix that, and `manifoldsR` wraps the fast Rust
implementations of both. Original work by [Narayan, Berger &
Cho](https://www.nature.com/articles/s41587-020-00801-7).

``` r

library(manifoldsR)
library(magrittr)
library(ggplot2)
library(data.table)
#> 
#> Attaching package: 'data.table'
#> The following object is masked from 'package:base':
#> 
#>     %notin%
```

### The density term

The trick is a single extra term in the loss:

``` math
-\lambda \cdot \mathrm{Corr}(\log R_o, \log R_e)
```

$`R_o`$ is a local radius in the input space, a graph-weighted average
squared distance to a point’s neighbours. $`R_e`$ is the matching radius
in the embedding. Maximise the correlation between the two and a tight
cluster stays tight, a diffuse one stays diffuse. Everything else about
UMAP and t-SNE is untouched: same graph, same repulsion, same
optimisers.

Three knobs, set via
[`params_densmap()`](https://bixverse.github.io/manifoldsR/reference/params_densmap.md)
and
[`params_densne()`](https://bixverse.github.io/manifoldsR/reference/params_densne.md):

- `lambda`. Weight of the density term. `0` gets you plain UMAP or t-SNE
  back, bit for bit. Defaults are `2.0` for densMAP and `0.1` for
  den-SNE, same as the reference implementations.
- `frac`. Fraction of the epochs, at the end of the run, over which the
  term is active. Defaults to `0.3`. Switching it on from epoch zero
  fights the initialisation.
- `var_shift`. Additive shift on the variance of the embedding
  log-radii. Defaults to `0.1`, it keeps the correlation well behaved
  when the radii collapse.

Since the term only runs over the last 30% of epochs, you pay maybe a
third more wall-clock than the plain method. Cheap for what you get
back.

### Measuring what gets lost

To see any of this we need to measure local density, before and after.
The package exposes the kNN graph, so it is two lines: mean squared
distance to a point’s neighbours, logged. That is the R-side proxy for
the $`R_o`$ the optimiser actually uses.

``` r

local_radii <- function(x, k = 15L) {
  knn <- if (inherits(x, "NearestNeighbours")) {
    x
  } else {
    generate_knn_graph(data = x, k = k, knn_method = "kmknn", .verbose = FALSE)
  }
  log(rowMeans(get_dist_mat(knn)^2) + 1e-8)
}
```

The synthetic cluster generator draws a different standard deviation per
cluster, so there is real density variation to preserve.

``` r

cluster_data <- manifold_synthetic_data(
  type = "clusters",
  n_samples = 10000L,
  parameters = params_clusters(n_clusters = 8L)
)

original_radii <- local_radii(cluster_data$data)

data.table(
  cluster = as.factor(cluster_data$membership),
  radius = original_radii
)[, .(mean_log_radius = round(mean(radius), 2)), by = cluster][order(cluster)]
#>    cluster mean_log_radius
#>     <fctr>           <num>
#> 1:       0            5.19
#> 2:       1            3.77
#> 3:       2            5.16
#> 4:       3            2.91
#> 5:       4            4.24
#> 6:       5            5.28
#> 7:       6            2.54
#> 8:       7            2.99
```

A spread of a couple of log units across clusters. Now the question is
which embedding keeps it.

### densMAP vs UMAP

``` r

umap_clusters <- umap(
  data = cluster_data$data,
  seed = 42L,
  .verbose = TRUE
)

densmap_clusters <- densmap(
  data = cluster_data$data,
  seed = 42L,
  .verbose = TRUE
)
```

Colour both by the *input-space* radius. If the method preserved
density, the colour gradient should track how big the blobs look.

``` r

embedding_dt <- function(embd, names) {
  as.data.table(embd) %>%
    `colnames<-`(names) %>%
    .[, radius := original_radii] %>%
    .[, cluster := as.factor(cluster_data$membership)]
}

umap_df <- embedding_dt(umap_clusters, c("UMAP1", "UMAP2"))
densmap_df <- embedding_dt(densmap_clusters, c("densMAP1", "densMAP2"))

ggplot(data = umap_df, mapping = aes(x = UMAP1, y = UMAP2)) +
  geom_point(mapping = aes(colour = radius), size = 0.5, alpha = 0.6) +
  scale_colour_viridis_c() +
  theme_bw() +
  ggtitle("UMAP, coloured by input-space local radius")
```

![](density_preserving_files/figure-html/cluster%20data%20-%20umap%20vs%20densmap%20plot-1.png)

``` r


ggplot(data = densmap_df, mapping = aes(x = densMAP1, y = densMAP2)) +
  geom_point(mapping = aes(colour = radius), size = 0.5, alpha = 0.6) +
  scale_colour_viridis_c() +
  theme_bw() +
  ggtitle("densMAP, coloured by input-space local radius")
```

![](density_preserving_files/figure-html/cluster%20data%20-%20umap%20vs%20densmap%20plot-2.png)

UMAP hands you clusters of roughly equal size regardless of colour.
densMAP lets the yellow ones sprawl and squeezes the purple ones. Put a
number on it with the Spearman correlation between input and embedding
radii:

``` r

dens_cor <- function(embd, radii = original_radii) {
  round(
    cor(radii, local_radii(embd), method = "spearman"),
    3
  )
}

data.table(
  method = c("UMAP", "densMAP"),
  rho = c(dens_cor(umap_clusters), dens_cor(densmap_clusters))
)
#>     method    rho
#>     <char>  <num>
#> 1:    UMAP -0.001
#> 2: densMAP  0.927
```

Set `lambda = 0` and you are back to plain UMAP, which is a handy sanity
check and also the cheapest way to A/B the thing:

``` r

identical_to_umap <- all.equal(
  densmap(
    data = cluster_data$data,
    dens_params = params_densmap(lambda = 0),
    seed = 42L,
    .verbose = FALSE
  ),
  umap_clusters
)

isTRUE(identical_to_umap)
#> [1] TRUE
```

### den-SNE vs t-SNE

Same data, same story, different loss.

``` r

tsne_clusters <- tsne(
  data = cluster_data$data,
  perplexity = 15,
  seed = 42L,
  .verbose = TRUE
)

densne_clusters <- densne(
  data = cluster_data$data,
  perplexity = 15,
  seed = 42L,
  .verbose = TRUE
)
```

``` r

tsne_df <- embedding_dt(tsne_clusters, c("tSNE1", "tSNE2"))
densne_df <- embedding_dt(densne_clusters, c("denSNE1", "denSNE2"))

ggplot(data = tsne_df, mapping = aes(x = tSNE1, y = tSNE2)) +
  geom_point(mapping = aes(colour = radius), size = 0.5, alpha = 0.6) +
  scale_colour_viridis_c() +
  theme_bw() +
  ggtitle("t-SNE, coloured by input-space local radius")
```

![](density_preserving_files/figure-html/cluster%20data%20-%20tsne%20vs%20densne%20plot-1.png)

``` r


ggplot(data = densne_df, mapping = aes(x = denSNE1, y = denSNE2)) +
  geom_point(mapping = aes(colour = radius), size = 0.5, alpha = 0.6) +
  scale_colour_viridis_c() +
  theme_bw() +
  ggtitle("den-SNE, coloured by input-space local radius")
```

![](density_preserving_files/figure-html/cluster%20data%20-%20tsne%20vs%20densne%20plot-2.png)

``` r

data.table(
  method = c("t-SNE", "den-SNE"),
  rho = c(dens_cor(tsne_clusters), dens_cor(densne_clusters))
)
#>     method   rho
#>     <char> <num>
#> 1:   t-SNE 0.080
#> 2: den-SNE 0.605
```

t-SNE starts from a marginally better place than UMAP, since the
exaggeration schedule leaves a little size variation intact, but it is
still close to nothing. den-SNE pulls well clear of it, though it does
not reach densMAP. That gap is real and expected: the default `lambda`
is twenty times smaller, and the t-SNE repulsion fights the density term
harder.

**Note:** den-SNE inherits every t-SNE constraint. Two dimensions only,
and if you hand it a pre-computed kNN graph the `k` has to exceed the
perplexity. It also takes the same `approx_type` options, including the
quick-and-dirty Barnes-Hut (`"bh_qd"`) if you want it faster.

### Varying density along a manifold

Clusters are the easy case. The biased swiss roll samples non-uniformly
along the roll, so the density gradient is continuous rather than
blocky.

``` r

swissroll_data <- manifold_synthetic_data(
  type = "biased_swiss_roll",
  n_samples = 5000L,
  parameters = params_swiss_roll_biased(noise = 0.1, bias = 2.5)
)

swiss_radii <- local_radii(swissroll_data$data)

swiss_umap <- umap(
  data = swissroll_data$data,
  knn_method = "exhaustive",
  seed = 42L,
  .verbose = FALSE
)

swiss_densmap <- densmap(
  data = swissroll_data$data,
  knn_method = "exhaustive",
  seed = 42L,
  .verbose = FALSE
)
```

``` r

swiss_dt <- function(embd, names) {
  as.data.table(embd) %>%
    `colnames<-`(names) %>%
    .[, radius := swiss_radii]
}

ggplot(
  data = swiss_dt(swiss_umap, c("UMAP1", "UMAP2")),
  mapping = aes(x = UMAP1, y = UMAP2)
) +
  geom_point(mapping = aes(fill = radius), shape = 21, size = 2, alpha = 0.5) +
  scale_fill_viridis_c() +
  theme_bw() +
  ggtitle("UMAP on the biased swiss roll")
```

![](density_preserving_files/figure-html/biased%20Swiss%20roll%20plot-1.png)

``` r


ggplot(
  data = swiss_dt(swiss_densmap, c("densMAP1", "densMAP2")),
  mapping = aes(x = densMAP1, y = densMAP2)
) +
  geom_point(mapping = aes(fill = radius), shape = 21, size = 2, alpha = 0.5) +
  scale_fill_viridis_c() +
  theme_bw() +
  ggtitle("densMAP on the biased swiss roll")
```

![](density_preserving_files/figure-html/biased%20Swiss%20roll%20plot-2.png)

``` r

data.table(
  method = c("UMAP", "densMAP"),
  rho = c(
    round(cor(swiss_radii, local_radii(swiss_umap), method = "spearman"), 3),
    round(cor(swiss_radii, local_radii(swiss_densmap), method = "spearman"), 3)
  )
)
#>     method   rho
#>     <char> <num>
#> 1:    UMAP 0.298
#> 2: densMAP 0.794
```

### Using pre-computed kNN graphs

Both take a `NearestNeighbours` object, same as their plain
counterparts. Build it once, reuse it across methods and parameter
sweeps. Watch the `k`: den-SNE needs more neighbours than `perplexity`
and uses all of them, while densMAP cuts a wider graph to its own `k`
and warns on stderr. So the `90L` below is for den-SNE, and densMAP only
looks at the first `15L`.

``` r

knn <- generate_knn_graph(
  data = cluster_data$data,
  k = 90L,
  knn_method = "kmknn",
  .verbose = FALSE
)

densmap_from_knn <- densmap(
  data = cluster_data$data,
  knn = knn,
  seed = 42L,
  .verbose = TRUE
)

densne_from_knn <- densne(
  data = cluster_data$data,
  knn = knn,
  perplexity = 30,
  seed = 42L,
  .verbose = TRUE
)

data.table(
  method = c("densMAP (kNN)", "den-SNE (kNN)"),
  rho = c(dens_cor(densmap_from_knn), dens_cor(densne_from_knn))
)
#>           method   rho
#>           <char> <num>
#> 1: densMAP (kNN) 0.925
#> 2: den-SNE (kNN) 0.747
```

### Tuning lambda

The usual framing is that `lambda` trades cluster separation against
density fidelity. Sweep it and check whether that actually holds here.
We will be using a smaller data set to do the sweep.

``` r

cluster_data_small <- manifold_synthetic_data(
  type = "clusters",
  n_samples = 2000L,
  parameters = params_clusters(n_clusters = 8L)
)

original_radii_small <- local_radii(cluster_data_small$data)

data.table(
  cluster = as.factor(cluster_data_small$membership),
  radius = original_radii_small
)[, .(mean_log_radius = round(mean(radius), 2)), by = cluster][order(cluster)]
#>    cluster mean_log_radius
#>     <fctr>           <num>
#> 1:       0            5.35
#> 2:       1            3.95
#> 3:       2            5.36
#> 4:       3            3.09
#> 5:       4            4.38
#> 6:       5            5.46
#> 7:       6            2.68
#> 8:       7            3.18
```

``` r

knn_small <- generate_knn_graph(
  data = cluster_data_small$data,
  k = 15L,
  knn_method = "kmknn",
  .verbose = FALSE
)
```

And now the actual sweep.

``` r

lambda_sweep <- rbindlist(lapply(c(0, 0.5, 2, 5, 10), \(l) {
  embd <- densmap(
    data = cluster_data_small$data,
    knn = knn_small,
    dens_params = params_densmap(lambda = l),
    seed = 42L,
    .verbose = TRUE
  )

  sep <- rs_check_cluster_separation(
    embd = embd,
    cluster_membership = as.integer(cluster_data_small$membership)
  )

  data.table(
    lambda = l,
    rho = dens_cor(embd, radii = original_radii_small),
    separation = round(mean(sep$between_dists) / mean(sep$within_dists), 2)
  )
}))

lambda_sweep
#>    lambda   rho separation
#>     <num> <num>      <num>
#> 1:    0.0 0.022      14.50
#> 2:    0.5 0.928      27.31
#> 3:    2.0 0.939      26.24
#> 4:    5.0 0.943      23.17
#> 5:   10.0 0.944      20.27
```

``` r

ggplot(data = lambda_sweep, mapping = aes(x = lambda)) +
  geom_line(mapping = aes(y = rho, colour = "density fidelity (rho)")) +
  geom_point(mapping = aes(y = rho, colour = "density fidelity (rho)")) +
  geom_line(
    mapping = aes(
      y = separation / max(separation),
      colour = "cluster separation (scaled)"
    )
  ) +
  geom_point(
    mapping = aes(
      y = separation / max(separation),
      colour = "cluster separation (scaled)"
    )
  ) +
  labs(y = NULL, colour = NULL) +
  theme_bw() +
  theme(legend.position = "bottom") +
  ggtitle("Density fidelity against cluster separation")
```

![](density_preserving_files/figure-html/lambda%20sweep%20plot-1.png)

Not quite what the framing promises. Almost all the fidelity arrives by
`lambda = 0.5` and barely moves after that. Separation *improves* over
plain UMAP the moment the density term switches on, peaks around `0.5`,
then erodes slowly. So on this data the trade-off only starts biting
well past the default, and even at `lambda = 10` separation sits above
the `lambda = 0` baseline.

Take that as a reason to sweep on your own data rather than as a general
result. Well-separated synthetic blobs are the friendly case, and `2.0`
is a sane starting point precisely because it sits on the flat part of
both curves.

## Global distances

Now the other warning. Plain UMAP and t-SNE only look at neighbours, so
they are free to drop clusters anywhere. Two blobs next to each other
might be miles apart in the input space.

Anchor UMAP and anchor t-SNE add a term for that. The idea comes from
[AnchorMap](https://github.com/jacobgil/anchormap) (Gildenblat & Pahnke,
2026):

``` math
w \cdot (1 - \mathrm{Corr}(A, B))
```

$`A`$ is the square root of the distance in the embedding, $`B`$ the
rank of the distance in the data. All pairs would be far too expensive,
so every point is compared with a small set of random landmarks that
gets redrawn every few epochs. Clusters that are close in the data end
up close in the embedding.

The knobs live in
[`params_anchor_umap()`](https://bixverse.github.io/manifoldsR/reference/params_anchor_umap.md)
and
[`params_anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/params_anchor_tsne.md):

- `weight`. Weight of the term, `0` switches it off. Defaults to `0.2`
  for UMAP and `0.01` for t-SNE. The two are not on the same scale.
- `end` and `fade`. When the term stops and how long it takes to get
  there, as fractions of the epochs. UMAP stops at `0.3`, so the
  clusters can separate again. t-SNE keeps going and fades out over the
  last `0.2`.
- `n_landmarks` and `refresh`. How many landmarks, and for how many
  epochs a set is kept. Defaults are `64` and `4`.

Already read the DREAMS vignette? Same problem, different answer. DREAMS
pulls towards a reference layout, PCA by default. The anchor methods
need no reference, they work on the distances themselves.

### Measuring the global layout

Two numbers per embedding again. Global: the Spearman correlation
between the cluster centroid distances in the input and in the
embedding. Local: the fraction of each point’s 15 nearest neighbours
that survive.

``` r

global_preservation <- function(data, embd, membership) {
  centroid_dist <- function(x) {
    as.vector(dist(rowsum(x, membership) / as.vector(table(membership))))
  }
  cor(centroid_dist(data), centroid_dist(embd), method = "spearman")
}

knn_preservation <- function(data, embd, k = 15L) {
  idx <- function(x) {
    generate_knn_graph(
      data = x,
      k = k,
      knn_method = "kmknn",
      .verbose = FALSE
    ) %>%
      get_idx_mat()
  }
  idx_data <- idx(data)
  idx_embd <- idx(embd)
  mean(vapply(
    seq_len(nrow(idx_data)),
    \(i) length(intersect(idx_data[i, ], idx_embd[i, ])) / k,
    numeric(1)
  ))
}

score_embeddings <- function(embeddings, data, membership) {
  lapply(embeddings, \(embd) {
    data.table(
      global = round(global_preservation(data, embd, membership), 3),
      local = round(knn_preservation(data, embd), 3)
    )
  }) %>%
    rbindlist(idcol = "method")
}
```

The hierarchical generator gives us 16 subclusters in 4 supergroups.
Subclusters of one supergroup sit close together, the supergroups are
far apart.

``` r

hierarchical_data <- manifold_synthetic_data(
  type = "hierarchical",
  n_samples = 5000L,
  dim = 50L,
  parameters = params_hierarchical(n_supergroups = 4L, n_subclusts = 4L)
)

subgroup <- hierarchical_data$membership$subgroup
supergroup <- hierarchical_data$membership$supergroup
```

### Anchor UMAP and anchor t-SNE vs the plain versions

[`anchor_umap()`](https://bixverse.github.io/manifoldsR/reference/anchor_umap.md)
runs on the ibUMAP optimiser by default,
[`anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/anchor_tsne.md)
on the spline FFT. We give the plain versions the same ones, so the
extra term is what differs. For t-SNE there is also the learning rate:
[`anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/anchor_tsne.md)
picks a higher one if you leave it at `NULL`.

``` r

embeddings <- list(
  UMAP = umap(
    data = hierarchical_data$data,
    umap_params = params_umap(optimiser = "ibumap"),
    seed = 42L,
    .verbose = FALSE
  ),
  `anchor UMAP` = anchor_umap(
    data = hierarchical_data$data,
    seed = 42L,
    .verbose = FALSE
  ),
  `t-SNE` = tsne(
    data = hierarchical_data$data,
    approx_type = "fft_spline",
    seed = 42L,
    .verbose = FALSE
  ),
  `anchor t-SNE` = anchor_tsne(
    data = hierarchical_data$data,
    seed = 42L,
    .verbose = FALSE
  )
)
```

``` r

anchor_df <- lapply(embeddings, \(embd) {
  data.table(
    dim1 = embd[, 1],
    dim2 = embd[, 2],
    supergroup = as.factor(supergroup)
  )
}) %>%
  rbindlist(idcol = "method") %>%
  .[, method := factor(method, levels = names(embeddings))]

ggplot(data = anchor_df, mapping = aes(x = dim1, y = dim2)) +
  geom_point(mapping = aes(colour = supergroup), size = 0.5, alpha = 0.5) +
  facet_wrap(~method, scales = "free") +
  theme_bw() +
  xlab("Dim 1") +
  ylab("Dim 2") +
  ggtitle("Hierarchical data, coloured by supergroup")
```

![](density_preserving_files/figure-html/anchor%20embeddings%20plot-1.png)

``` r

score_embeddings(embeddings, hierarchical_data$data, subgroup)
#>          method global local
#>          <char>  <num> <num>
#> 1:         UMAP  0.596 0.108
#> 2:  anchor UMAP  0.964 0.103
#> 3:        t-SNE  0.529 0.235
#> 4: anchor t-SNE  0.934 0.227
```

The global score goes from 0.6 to 0.96 for UMAP and from 0.53 to 0.93
for t-SNE. The price is about a hundredth in the local score for either.
Worth it.

### Tuning the weight

More weight, more global structure, and at some point you pay for it
locally. Both sweeps reuse one kNN graph.
[`anchor_umap()`](https://bixverse.github.io/manifoldsR/reference/anchor_umap.md)
cuts it to its own `k` and warns on stderr, same as
[`umap()`](https://bixverse.github.io/manifoldsR/reference/umap.md).

``` r

knn_hierarchical <- generate_knn_graph(
  data = hierarchical_data$data,
  k = 90L,
  knn_method = "kmknn",
  .verbose = FALSE
)

sweep_tsne <- lapply(c(0, 0.001, 0.01, 0.1, 1), \(w) {
  anchor_tsne(
    data = hierarchical_data$data,
    knn = knn_hierarchical,
    anchor_params = params_anchor_tsne(weight = w),
    seed = 42L,
    .verbose = FALSE
  )
}) %>%
  `names<-`(sprintf("anchor t-SNE, weight = %s", c(0, 0.001, 0.01, 0.1, 1)))

sweep_umap <- lapply(c(0, 0.02, 0.2, 1, 5), \(w) {
  anchor_umap(
    data = hierarchical_data$data,
    knn = knn_hierarchical,
    anchor_params = params_anchor_umap(weight = w),
    seed = 42L,
    .verbose = FALSE
  )
}) %>%
  `names<-`(sprintf("anchor UMAP, weight = %s", c(0, 0.02, 0.2, 1, 5)))

score_embeddings(
  c(sweep_tsne, sweep_umap),
  hierarchical_data$data,
  subgroup
)
#>                           method global local
#>                           <char>  <num> <num>
#>  1:     anchor t-SNE, weight = 0  0.479 0.235
#>  2: anchor t-SNE, weight = 0.001  0.628 0.235
#>  3:  anchor t-SNE, weight = 0.01  0.934 0.227
#>  4:   anchor t-SNE, weight = 0.1  0.980 0.208
#>  5:     anchor t-SNE, weight = 1  0.985 0.158
#>  6:      anchor UMAP, weight = 0  0.595 0.109
#>  7:   anchor UMAP, weight = 0.02  0.815 0.107
#>  8:    anchor UMAP, weight = 0.2  0.964 0.105
#>  9:      anchor UMAP, weight = 1  0.984 0.081
#> 10:      anchor UMAP, weight = 5  0.985 0.087
```

The defaults sit about where you want them. Ten times more weight on
anchor t-SNE buys another 0.05 of global score, a hundred times more
costs a third of the neighbours. Anchor UMAP starts to lose neighbours
at `1`. That is one synthetic data set, so sweep on your own data.

### What the anchor methods do not do

**Batch effects.** The term measures distances in whatever you hand in.
A batch effect in there ends up in the arrangement, so correct for it
first.

**Density.** Global distances and local density are two different
things. Same hierarchical data, scored on the local radii from the first
half:

``` r

hierarchical_radii <- local_radii(hierarchical_data$data)

densmap_hierarchical <- densmap(
  data = hierarchical_data$data,
  seed = 42L,
  .verbose = FALSE
)

c(embeddings, list(densMAP = densmap_hierarchical)) %>%
  lapply(\(embd) {
    data.table(
      density = dens_cor(embd, radii = hierarchical_radii),
      global = round(
        global_preservation(hierarchical_data$data, embd, subgroup),
        3
      )
    )
  }) %>%
  rbindlist(idcol = "method")
#>          method density global
#>          <char>   <num>  <num>
#> 1:         UMAP   0.056  0.596
#> 2:  anchor UMAP   0.054  0.964
#> 3:        t-SNE   0.600  0.529
#> 4: anchor t-SNE   0.614  0.934
#> 5:      densMAP   0.935  0.617
```

The global term leaves the density score where the plain method had it:
next to nothing for UMAP, 0.6 for t-SNE on this data. densMAP is the
other way round, great on density and no better than plain UMAP on the
global layout. Pick the one that matches your question.

Both are two-dimensional only.
[`anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/anchor_tsne.md)
takes the three FFT approximations,
[`anchor_umap()`](https://bixverse.github.io/manifoldsR/reference/anchor_umap.md)
the `"ibumap"`, `"ibumap_moments"` and `"adam_parallel"` optimisers.

## Where to go next

The obvious extension is exposing the local radii themselves rather than
recomputing a proxy in R, so you could colour by what the optimiser
actually saw.
