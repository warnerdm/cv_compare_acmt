# Method 1 lake results, v1.3.1 (output/v1.3.1_results) vs v1.3.7 (output): density, CV, which gear limits.
suppressMessages(library(tidyverse))
O <- "D:/pyprojects/cv_compare_acmt/output"
yrs <- c(2004:2019, 2021:2024)
rd <- function(dir, y) read_csv(file.path(dir, sprintf("method1_lake_%d.csv", y)), show_col_types = FALSE) %>% mutate(year = y)
a <- map_dfr(yrs, ~rd(file.path(O, "v1.3.1_results"), .x)); b <- map_dfr(yrs, ~rd(O, .x))
x <- inner_join(a, b, by = c("year", "group"), suffix = c("_131", "_137")) %>%
  mutate(lim_131 = if_else(share_acoustic_131 > share_trawl_131, "A", "T"),
         lim_137 = if_else(share_acoustic_137 > share_trawl_137, "A", "T"),
         dens_ratio = density_137 / density_131)
write_csv(x, file.path(O, "method1_lake_v131_vs_v137.csv"))
options(width = 200)
print(as.data.frame(x %>% transmute(year, group, dens_131 = round(density_131, 1), dens_137 = round(density_137, 1),
  ratio = round(dens_ratio, 2), cv_131 = round(cv_131, 2), cv_137 = round(cv_137, 2),
  shA_131 = round(share_acoustic_131, 2), shA_137 = round(share_acoustic_137, 2), lim_131, lim_137)))
cat("\nlimiting gear changed:\n"); print(as.data.frame(filter(x, lim_131 != lim_137) %>% select(year, group, lim_131, lim_137, share_acoustic_131, share_acoustic_137)), digits = 2)
for (g in unique(x$group)) cat(g, "acoustic-limited years v1.3.1:", paste(x$year[x$group == g & x$lim_131 == "A"], collapse = " "),
  "\n   v1.3.7:", paste(x$year[x$group == g & x$lim_137 == "A"], collapse = " "), "\n")
