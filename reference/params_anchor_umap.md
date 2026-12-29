# Wrapper function to generate anchor UMAP parameters

The global knobs on top of the usual UMAP parameters. Anchor UMAP adds
`weight * (1 - Corr(A, B))` to the UMAP loss, over all pairs of a point
and a small set of random landmarks. `A` is the square root of the
distance in the embedding, `B` the rank of the distance in the data.

## Usage

``` r
params_anchor_umap(
  weight = 0.2,
  end = 0.3,
  fade = 0.1,
  n_landmarks = 64L,
  refresh = 4L
)
```

## Arguments

- weight:

  Numeric. Weight of the global term. `0` disables it. Not on the scale
  of the one in
  [`params_anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/params_anchor_tsne.md).
  Defaults to `0.2`.

- end:

  Numeric. Fraction of the total epochs after which the term is off. The
  clusters only separate again if it stops early. Defaults to `0.3`.

- fade:

  Numeric. Fraction of the total epochs, up to `end`, over which the
  weight falls to zero. Defaults to `0.1`.

- n_landmarks:

  Integer. Number of landmarks. Fewer are cheaper, but the noise of the
  draw costs local structure. Defaults to `64L`.

- refresh:

  Integer. Number of epochs a set of landmarks is kept. Defaults to
  `4L`.

## Value

A named list with the following elements:

- weight - Numeric. Weight of the global term. `0` disables it. Not on
  the scale of the one in
  [`params_anchor_tsne()`](https://bixverse.github.io/manifoldsR/reference/params_anchor_tsne.md).
  Defaults to `0.2`.

- end - Numeric. Fraction of the total epochs after which the term is
  off. The clusters only separate again if it stops early. Defaults to
  `0.3`.

- fade - Numeric. Fraction of the total epochs, up to `end`, over which
  the weight falls to zero. Defaults to `0.1`.

- n_landmarks - Integer. Number of landmarks. Fewer are cheaper, but the
  noise of the draw costs local structure. Defaults to `64L`.

- refresh - Integer. Number of epochs a set of landmarks is kept.
  Defaults to `4L`.

## References

Gildenblat & Pahnke, AnchorMap, 2026

## Examples

``` r
params_anchor_umap()
#> $weight
#> [1] 0.2
#> 
#> $end
#> [1] 0.3
#> 
#> $fade
#> [1] 0.1
#> 
#> $n_landmarks
#> [1] 64
#> 
#> $refresh
#> [1] 4
#> 
params_anchor_umap(weight = 0.5)
#> $weight
#> [1] 0.5
#> 
#> $end
#> [1] 0.3
#> 
#> $fade
#> [1] 0.1
#> 
#> $n_landmarks
#> [1] 64
#> 
#> $refresh
#> [1] 4
#> 
```
