# Internal helper to prepare the anchor t-SNE parameters

Anchor t-SNE takes the same parameters as t-SNE plus the knobs of the
global term, so this delegates to
[`.prepare_tsne_params()`](https://bixverse.github.io/manifoldsR/reference/dot-prepare_tsne_params.md)
and appends them.

## Usage

``` r
.prepare_anchor_tsne_params(knn_method, nn_params, tsne_params, anchor_params)
```

## Arguments

- knn_method:

  String. Method to use to generate the kNN graph.

- nn_params:

  Named list. The nearest neighbour search parameters.

- tsne_params:

  Named list. The t-SNE-specific parameters.

- anchor_params:

  Named list. The parameters of the global term.

## Value

Returns the list of final parameters.
