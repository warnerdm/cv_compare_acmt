# Methods: acoustic + trawl uncertainty of species density (Lake Michigan, 2004-2024)

Code: `R/strata.R`, `R/data.R`, `R/trawl.R`, `R/estimate.R`; steps `analysis/01`-`05` (`run_all.R`).
Builds on trawlcomp's first attempt (`D:\pyprojects\trawlcomp\docs\TWO_GEAR_METHODS.md`).

## Data and strata

- **Year:** set by env var `YEAR` (2004-2019, 2021-2024; no survey in 2020; default 2021).
- **Source:** every year's inputs are Lake Michigan EchoNet2Fish v1.3.7_2026-11-29 (the interval x layer output and
  the run's trawl tables; user, 2026-12-04, replacing the version of record v1.3.1_2026-11-15), copied by step 09 to
  `inputs/echonet2fish_v1.3.7/`. v1.3.7 keeps the archival calibrations (fine for within-year quantities).
- **Acoustics:** EchoNet2Fish 1.3.7 interval x layer output (`fish_ha`, sigma from in-situ TS on the same
  3,000 m x 10 m cell as the Sv in every year; cells with 1 to TSthresh targets get the mean sigma of the same
  transect and layer, else of the same layer). **Ship transects only**, every year (14-32 a year; user 2026-10-26).
  Each transect is one sampling unit.
  `fish_ha` Inf (sigma = 0, no single targets) or NA is set to 0, as in EchoNet2Fish. 2005: transects nn1 and
  sn6tonn1 share a leg; it is split at the nn/sn boundary (nn1 intervals 1-9 and sn6tonn1 intervals 10-16 left out).
- **Trawl:** the year's midwater tows in v1.3.7 (the same tows and catch as v1.3.1 in every year). For the trawl spread and the deep proportion, all
  years are pooled (2004-2019, 2021-2024: 20 years).
- **Strata:** the five original strata (nn, no, sn, so, wn) from `data/gis/final_five_strata_new.shp`. Intervals and
  tows are placed by point-in-polygon; a sampling unit goes whole to the stratum holding the majority of its
  intervals. Stratum areas are the polygon areas (Great Lakes Albers).

## Species density in a stratum

- Groups: alewife, rainbow smelt, bloater (by number, summed over life stages). Tows need >= 5 fish of the three;
  alewife in tows fishing deeper than 40 m are set to 0 (contamination).
- Two depth layers, split at 40 m (tows by fishing depth; acoustic layers by mid-depth).
- **D_s = rho_upper,s x p_upper,s + rho_lower,s x p_deep**
  - rho: mean over the stratum's units of the unit's mean (over intervals) summed `fish_ha` in the layer.
  - p_upper,s: mean of the stratum's tow proportions above 40 m in the year. p_deep: mean of all pooled years' deep
    tows lake-wide (68 tows from 16 of the 20 years, 2004-2024; user 2026-10-26: deep composition shows no year
    effect), used for every stratum.

## Uncertainty (method 1, analytic)

- **Acoustic:** each unit's species density with the proportions fixed, D_u = rho_upper,u p_upper + rho_lower,u p_deep;
  Var_ac = variance of D_u over the stratum's units / number of units.
- **Trawl** (user, 2026-10-26: pool the spread across years): SE(p) = SD / sqrt(tows).
  - Above 40 m: SD = the stratum's **pooled within-year SD** over all pooled years,
    sqrt(sum over years of sum (p_t - pbar_s,y)^2 / sum over years of (n_s,y - 1)), deviations from each year's own
    stratum mean (so between-year change in composition does not enter). tows = the year's tows in the stratum.
    Replaces the 2021 within-year pooled overdispersion (rho_od x p(1 - p)), which gave SE = 0 when a stratum's tows
    that year were all 0 or all 1 for a species.
  - Deep: SD of all pooled deep tows; tows = their number.
  - A stratum with no upper-layer tow (>= 5 fish) in a year (so in 2013 and 2014, wn in 2010) takes p from the year's upper tows
    in its half of the lake (north = nn + no; south = sn + so + wn, trawlcomp's rule; user 2026-10-26):
    Var(p) = sum_k n_k SD_k^2 / N^2 over the donor strata k (N = donor tows). Because the tows are shared, the
    lake-wide total adds 2 A_b rho_b A_k rho_k SD_k^2 / N for each donor k.
  Var_tr = rho_upper^2 SE(p_upper)^2 + rho_lower^2 SE(p_deep)^2.
- **Product:** Var(rho_upper) SE(p_upper)^2 + Var(rho_lower) SE(p_deep)^2.
- **Var(D_s) = Var_ac + Var_tr + product** (Goodman 1960). The shares of the three terms show which gear drives the
  uncertainty.
- **Lake-wide:** mean density = sum(A_s D_s) / sum(A_s). Strata are independent except for the shared deep
  proportion, whose trawl variance enters as (sum A_s rho_lower,s)^2 SE(p_deep)^2.

## Reading the shares figure (`output/shares_by_stratum_2021.png`, step 05)

- **Purpose:** to show the **relative contribution** of the acoustics and the trawl to the uncertainty of each
  species' density, and the **patterns** in it: which gear dominates for which species and where. Each bar is a
  share of one density's variance and always sums to 1, whatever the size of that variance.
- Patterns in 2021: the acoustics dominate a stratum's main species where the trawl proportion is well
  determined (alewife in nn and no); the trawl dominates minor species and strata with few or variable tows
  (bloater and smelt almost everywhere).
- The CV labels are context only. A bar's shares do not depend on how large the CV is, and a stratum's CV is not a
  measure of its weight in the lake-wide estimate (see the next section). Bars with very large CVs belong to
  species that are nearly absent from that stratum.

## Reading stratum CVs vs the lake-wide CV

The lake-wide CV is usually smaller than every stratum's CV, and strata with very large CVs (hundreds of percent)
often barely affect it. Two reasons:

1. **Independent errors partly cancel.** The strata are estimated independently, so some come out high and others
   low. Variances add, so the SE of the total grows only as the square root of the summed squared stratum errors,
   not as their sum.
2. **A CV is relative.** A huge CV can sit on a tiny absolute error when the density is tiny. What adds up in the
   lake-wide uncertainty is each stratum's absolute error (area x SE), not its CV.

**Alewife, 2021 (lake-wide CV 13%, every stratum 18-37%; illustration from the 2026-10-24 run on the earlier 2021 inputs, ship + saildrone pooled):**

| Stratum | Density (alewife/ha) | SE | CV | Area x density (alewife) | Area x SE |
|---|---|---|---|---|---|
| nn | 1,056 | 280 | 26% | 1.45 billion | 0.38 billion |
| no | 1,767 | 490 | 28% | 2.29 billion | 0.63 billion |
| wn | 637 | 238 | 37% | 0.44 billion | 0.16 billion |
| sn | 2,497 | 456 | 18% | 2.44 billion | 0.45 billion |
| so | 1,106 | 409 | 37% | 1.19 billion | 0.44 billion |
| **Lake** | | | | **7.80 billion** | sqrt(0.38^2 + 0.63^2 + 0.16^2 + 0.45^2 + 0.44^2) = **0.98 billion** |

Lake-wide CV = 0.98 / 7.80 = 12.6%. Adding the stratum errors instead (2.06 billion, CV 26%) would assume every
stratum is off in the same direction. Alewife are spread over all five strata, so the cancellation is strong.

**Smelt, 2021 (lake-wide CV 37%, strata 38-618%; same earlier run):**

| Stratum | Density (smelt/ha) | SE | CV | Area x density (smelt) | Area x SE |
|---|---|---|---|---|---|
| nn | 413 | 158 | 38% | 566 million | 217 million |
| no | 33 | 108 | 327% | 43 million | 140 million |
| wn | 134 | 125 | 93% | 91 million | 85 million |
| sn | 90 | 99 | 110% | 87 million | 96 million |
| so | 4 | 25 | 618% | 4 million | 27 million |
| **Lake** | 147 | 54 | **37%** | **792 million** | **about 290 million** |

- so's 618% is 25 smelt/ha of error on 4 smelt/ha: about 27 million smelt against a lake total of ~800 million.
- nn holds ~70% of the smelt with a CV of 38%; its absolute error is the largest piece, so the lake-wide CV is close
  to nn's.
- sqrt(217^2 + 140^2 + 85^2 + 96^2 + 27^2) ~ 290 million = 37% of 792 million.

**Rule of thumb:** a stratum's CV tells how well that stratum's density is known; its contribution to the lake-wide
uncertainty depends on its absolute error (area x SE). Huge CVs on tiny densities can usually be ignored for the
lake-wide estimate. (The shared deep proportion is the one non-cancelling part; it is zero for alewife and small
for smelt and bloater.)

Reference: Goodman, L. A. 1960. On the exact variance of products. Journal of the American Statistical Association
55: 708-713.

## Adams et al. (2006) reproduction (1994-1995 tows)

- **Source:** USGS release "Great Lakes Research Vessel Operations 1958-2018" ver. 3.0 (bloaterTS's copy), LAKE 2,
  1994-1995, SAMPLE_TYPE 1, TARGET 210; copied by step 10 to `inputs/adams_1994_1995/`.
- **Tows:** 1994 Grayling (vessel 11) + 1995 Steelhead (vessel 17): 142 (53 + 89; paper 52 + 89). 20325 (fished at the lakebed) was left out, then put back: with it, 136 tows are kept
  in strata, as in the paper.
- **Catch:** proportion by weight of alewife (106), bloater (204), rainbow smelt (109) of all catch except the nonprey
  species (codes 307, 203, 127, 404, 301: lake trout, lake whitefish, burbot, longnose sucker, Chinook salmon).
- **Depths:** bottom depth = BEG_DEPTH (inferred from the paper's 10-140 m range); fishing depth = FISHING_DEPTH.
- **Depth strata:** 20 m cells (bottom depth x fishing depth; a depth on a 20 m line goes to the cell below); cells with
  < 2 tows left out (6 tows; paper 5); each cell's mean and SD (n-1) of the three proportions, years pooled; complete
  linkage on Euclidean distance, only cells sharing an edge may join (adespatial::constr.hclust); 4 strata. Variants
  tested in step 12 (bottom depth start/mean/end, cell edge, SD n-1/n, rook/queen). The 40-60 m bottom x 0-20 m
  surface cell is moved from Shallow offshore to Shallow nearshore to follow the paper's Figure 4 (user, 2026-11-19).
  Result: 36/23/27/50 tows (paper 32/23/27/54); means and SDs within ~0.05 of Table 4. Allocations not computed (the
  paper weights strata by acoustic biomass).
