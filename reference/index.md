# Package index

## 2D embedding methods

The core functions to generate the 2D embeddings

- [`tsne()`](https://bixverse.github.io/manifoldsR/reference/tsne.md) :
  Rust-based t-SNE
- [`umap()`](https://bixverse.github.io/manifoldsR/reference/umap.md) :
  Rust-based UMAP
- [`forceatlas2()`](https://bixverse.github.io/manifoldsR/reference/forceatlas2.md)
  : Rust-based ForceAtlas2
- [`forceatlas2_from_graph()`](https://bixverse.github.io/manifoldsR/reference/forceatlas2_from_graph.md)
  : Rust-based ForceAtlas2 on a pre-computed graph
- [`densmap()`](https://bixverse.github.io/manifoldsR/reference/densmap.md)
  : Rust-based densMAP
- [`densne()`](https://bixverse.github.io/manifoldsR/reference/densne.md)
  : Rust-based den-SNE
- [`dreams()`](https://bixverse.github.io/manifoldsR/reference/dreams.md)
  : Rust-based DREAMS
- [`anchor_umap()`](https://bixverse.github.io/manifoldsR/reference/anchor_umap.md)
  : Rust-based anchor UMAP
- [`anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/anchor_tsne.md)
  : Rust-based anchor t-SNE
- [`phate()`](https://bixverse.github.io/manifoldsR/reference/phate.md)
  : Rust-based PHATE
- [`pacmap()`](https://bixverse.github.io/manifoldsR/reference/pacmap.md)
  : Rust-based PaCMAP
- [`localmap()`](https://bixverse.github.io/manifoldsR/reference/localmap.md)
  : Rust-based LocalMAP
- [`ncvis()`](https://bixverse.github.io/manifoldsR/reference/ncvis.md)
  : Rust-based NCVis
- [`diffusion_maps()`](https://bixverse.github.io/manifoldsR/reference/diffusion_maps.md)
  : Rust-based diffusion maps

## kNN helpers

Everything and anything around kNN graph generation

- [`generate_knn_graph()`](https://bixverse.github.io/manifoldsR/reference/generate_knn_graph.md)
  : Generate a k-nearest neighbour graph.
- [`new_nearest_neighbour()`](https://bixverse.github.io/manifoldsR/reference/new_nearest_neighbour.md)
  [`generate_nearest_neigbours_class()`](https://bixverse.github.io/manifoldsR/reference/new_nearest_neighbour.md)
  : Generate a new NearestNeighbours
- [`get_idx_mat()`](https://bixverse.github.io/manifoldsR/reference/get_idx_mat.md)
  : Get the indices as a matrix
- [`get_idx_flat()`](https://bixverse.github.io/manifoldsR/reference/get_idx_flat.md)
  : Get the indices as a flat vector
- [`get_dist_mat()`](https://bixverse.github.io/manifoldsR/reference/get_dist_mat.md)
  : Get the indices as a matrix
- [`get_dist_flat()`](https://bixverse.github.io/manifoldsR/reference/get_dist_flat.md)
  : Get the distances as a flat vector

## Synthetic data

- [`manifold_synthetic_data()`](https://bixverse.github.io/manifoldsR/reference/manifold_synthetic_data.md)
  : Generate synthetic data for manifold learning

## Clustering algorithms

Various methods to do clustering in manifoldsR

- [`best_membership()`](https://bixverse.github.io/manifoldsR/reference/best_membership.md)
  : Get the cluster membership at the best persistence score
- [`calc_ari()`](https://bixverse.github.io/manifoldsR/reference/calc_ari.md)
  : Adjusted Rand index calculation
- [`calc_inertia()`](https://bixverse.github.io/manifoldsR/reference/calc_inertia.md)
  : Calculate the cluster inertia
- [`calc_silhouette_score()`](https://bixverse.github.io/manifoldsR/reference/calc_silhouette_score.md)
  : Calculates the Silhouette score of a given clustering
- [`evoc()`](https://bixverse.github.io/manifoldsR/reference/evoc.md) :
  Rust-based EVoC clustering
- [`get_centroids()`](https://bixverse.github.io/manifoldsR/reference/get_centroids.md)
  : Get cluster centroids
- [`get_layer()`](https://bixverse.github.io/manifoldsR/reference/get_layer.md)
  : Get a specific EVoC layer
- [`get_nearest_neighbours()`](https://bixverse.github.io/manifoldsR/reference/get_nearest_neighbours.md)
  : Get the kNN graph from an Evoc object
- [`kmeans_cluster()`](https://bixverse.github.io/manifoldsR/reference/kmeans_cluster.md)
  : K-means clustering
- [`membership()`](https://bixverse.github.io/manifoldsR/reference/membership.md)
  : Get cluster assignments

## Params

Wrapper functions around core parameters

- [`params_anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/params_anchor_tsne.md)
  : Wrapper function to generate anchor t-SNE parameters
- [`params_anchor_umap()`](https://bixverse.github.io/manifoldsR/reference/params_anchor_umap.md)
  : Wrapper function to generate anchor UMAP parameters
- [`params_clusters()`](https://bixverse.github.io/manifoldsR/reference/params_clusters.md)
  : Parameters for clustered data generation
- [`params_densmap()`](https://bixverse.github.io/manifoldsR/reference/params_densmap.md)
  : Wrapper function to generate densMAP parameters
- [`params_densne()`](https://bixverse.github.io/manifoldsR/reference/params_densne.md)
  : Wrapper function to generate den-SNE parameters
- [`params_evoc()`](https://bixverse.github.io/manifoldsR/reference/params_evoc.md)
  : Wrapper function to generate EVoC parameters
- [`params_fa2()`](https://bixverse.github.io/manifoldsR/reference/params_fa2.md)
  : Wrapper function to generate ForceAtlas2 parameters
- [`params_hierarchical()`](https://bixverse.github.io/manifoldsR/reference/params_hierarchical.md)
  : Parameters for hierarchical cluster data generation
- [`params_kmeans()`](https://bixverse.github.io/manifoldsR/reference/params_kmeans.md)
  : Wrapper function to generate k-means parameters
- [`params_localmap()`](https://bixverse.github.io/manifoldsR/reference/params_localmap.md)
  : Wrapper function to generate LocalMAP parameters
- [`params_ncvis()`](https://bixverse.github.io/manifoldsR/reference/params_ncvis.md)
  : Wrapper function to generate NCVis parameters
- [`params_nn()`](https://bixverse.github.io/manifoldsR/reference/params_nn.md)
  : Wrapper function to generate nearest neighbour parameters
- [`params_pacmap()`](https://bixverse.github.io/manifoldsR/reference/params_pacmap.md)
  : Wrapper function to generate PaCMAP parameters
- [`params_diffusion_maps()`](https://bixverse.github.io/manifoldsR/reference/params_diffusion_maps.md)
  : Wrapper function to generate diffusion maps parameters
- [`params_dreams()`](https://bixverse.github.io/manifoldsR/reference/params_dreams.md)
  : Wrapper function to generate DREAMS parameters
- [`params_phate()`](https://bixverse.github.io/manifoldsR/reference/params_phate.md)
  : Wrapper function to generate PHATE parameters
- [`params_umap()`](https://bixverse.github.io/manifoldsR/reference/params_umap.md)
  : Wrapper function to generate UMAP parameters
- [`params_swiss_roll()`](https://bixverse.github.io/manifoldsR/reference/params_swiss_roll.md)
  : Parameters for swiss roll data generation
- [`params_swiss_roll_biased()`](https://bixverse.github.io/manifoldsR/reference/params_swiss_roll_biased.md)
  : Parameters for biased swiss roll data generation
- [`params_trajectory()`](https://bixverse.github.io/manifoldsR/reference/params_trajectory.md)
  : Parameters for trajectory data generation
- [`params_tsne()`](https://bixverse.github.io/manifoldsR/reference/params_tsne.md)
  : Wrapper function to generate t-SNE parameters

## Rust wrappers

Everything rusty - only use this if you know what you are doing…

- [`rs_anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/rs_anchor_tsne.md)
  **\[experimental\]** : Anchor t-SNE implementation
- [`rs_anchor_tsne_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_anchor_tsne_from_knn.md)
  **\[experimental\]** : Anchor t-SNE implementation
- [`rs_anchor_umap()`](https://bixverse.github.io/manifoldsR/reference/rs_anchor_umap.md)
  **\[experimental\]** : Anchor UMAP implementation
- [`rs_anchor_umap_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_anchor_umap_from_knn.md)
  **\[experimental\]** : Anchor UMAP implementation
- [`rs_approx_nearest_neighbours()`](https://bixverse.github.io/manifoldsR/reference/rs_approx_nearest_neighbours.md)
  **\[experimental\]** : Wrapper around some nearest neighbour searches
  integrated into manifold-rs
- [`rs_ari()`](https://bixverse.github.io/manifoldsR/reference/rs_ari.md)
  **\[experimental\]** : Adjusted Rand index
- [`rs_data_biased_swiss_roll()`](https://bixverse.github.io/manifoldsR/reference/rs_data_biased_swiss_roll.md)
  **\[experimental\]** : Generates biased Swiss roll data
- [`rs_data_clusters()`](https://bixverse.github.io/manifoldsR/reference/rs_data_clusters.md)
  **\[experimental\]** : Generates clustered data
- [`rs_data_swiss_roll()`](https://bixverse.github.io/manifoldsR/reference/rs_data_swiss_roll.md)
  **\[experimental\]** : Generates Swiss roll data
- [`rs_data_trajectory()`](https://bixverse.github.io/manifoldsR/reference/rs_data_trajectory.md)
  **\[experimental\]** : Generates tree-like data with branches
- [`rs_data_hierarchical()`](https://bixverse.github.io/manifoldsR/reference/rs_data_hierarchical.md)
  **\[experimental\]** : Generate hierarchical cluster data
- [`rs_densmap()`](https://bixverse.github.io/manifoldsR/reference/rs_densmap.md)
  **\[experimental\]** : densMAP implementation
- [`rs_densmap_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_densmap_from_knn.md)
  **\[experimental\]** : densMAP implementation
- [`rs_densne()`](https://bixverse.github.io/manifoldsR/reference/rs_densne.md)
  **\[experimental\]** : den-SNE implementation
- [`rs_densne_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_densne_from_knn.md)
  **\[experimental\]** : den-SNE implementation
- [`rs_diffusion_maps()`](https://bixverse.github.io/manifoldsR/reference/rs_diffusion_maps.md)
  **\[experimental\]** : Diffusion maps implementation
- [`rs_diffusion_maps_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_diffusion_maps_from_knn.md)
  **\[experimental\]** : Diffusion maps implementation with pre-computed
  kNN
- [`rs_dreams()`](https://bixverse.github.io/manifoldsR/reference/rs_dreams.md)
  **\[experimental\]** : DREAMS implementation
- [`rs_dreams_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_dreams_from_knn.md)
  **\[experimental\]** : DREAMS implementation
- [`rs_evoc()`](https://bixverse.github.io/manifoldsR/reference/rs_evoc.md)
  **\[experimental\]** : EVoC clustering
- [`rs_evoc_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_evoc_from_knn.md)
  **\[experimental\]** : EVoC clustering from pre-computed kNN
- [`rs_forceatlas2()`](https://bixverse.github.io/manifoldsR/reference/rs_forceatlas2.md)
  **\[experimental\]** : ForceAtlas2 implementation
- [`rs_forceatlas2_from_graph()`](https://bixverse.github.io/manifoldsR/reference/rs_forceatlas2_from_graph.md)
  **\[experimental\]** : ForceAtlas2 on a pre-computed graph
- [`rs_forceatlas2_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_forceatlas2_from_knn.md)
  **\[experimental\]** : ForceAtlas2 implementation
- [`rs_inertia()`](https://bixverse.github.io/manifoldsR/reference/rs_inertia.md)
  **\[experimental\]** : Calculates the inertia for k-means clustering
- [`rs_k_means()`](https://bixverse.github.io/manifoldsR/reference/rs_k_means.md)
  **\[experimental\]** : K-means clustering (full)
- [`rs_k_means_mini_batch()`](https://bixverse.github.io/manifoldsR/reference/rs_k_means_mini_batch.md)
  **\[experimental\]** : Mini-batch k-means clustering
- [`rs_localmap()`](https://bixverse.github.io/manifoldsR/reference/rs_localmap.md)
  **\[experimental\]** : LocalMAP implementation
- [`rs_localmap_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_localmap_from_knn.md)
  **\[experimental\]** : LocalMAP implementation with pre-computed kNN
- [`rs_ncvis()`](https://bixverse.github.io/manifoldsR/reference/rs_ncvis.md)
  **\[experimental\]** : NCVis implementation
- [`rs_ncvis_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_ncvis_from_knn.md)
  **\[experimental\]** : NCVis implementation with pre-computed kNN
- [`rs_pacmap()`](https://bixverse.github.io/manifoldsR/reference/rs_pacmap.md)
  **\[experimental\]** : PaCMAP implementation
- [`rs_pacmap_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_pacmap_from_knn.md)
  **\[experimental\]** : PaCMAP implementation with pre-computed kNN
- [`rs_phate()`](https://bixverse.github.io/manifoldsR/reference/rs_phate.md)
  **\[experimental\]** : Run PHATE dimensionality reduction
- [`rs_phate_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_phate_from_knn.md)
  **\[experimental\]** : Run PHATE dimensionality reduction from a
  precomputed kNN graph
- [`rs_silhouette_score()`](https://bixverse.github.io/manifoldsR/reference/rs_silhouette_score.md)
  **\[experimental\]** : Calculates the cluster silhouette scores
- [`rs_tsne()`](https://bixverse.github.io/manifoldsR/reference/rs_tsne.md)
  **\[experimental\]** : tSNE implementation
- [`rs_tsne_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_tsne_from_knn.md)
  **\[experimental\]** : tSNE implementation
- [`rs_umap()`](https://bixverse.github.io/manifoldsR/reference/rs_umap.md)
  **\[experimental\]** : UMAP implementation
- [`rs_umap_from_knn()`](https://bixverse.github.io/manifoldsR/reference/rs_umap_from_knn.md)
  **\[experimental\]** : UMAP implementation
