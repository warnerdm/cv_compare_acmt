# Compare the v1.3.1 (inputs/version_of_record) and v1.3.7 (inputs/echonet2fish_v1.3.7) inputs per year, as the
# project reads them (ship transects; 2005 shared-leg split applied; fish_ha Inf/NA = 0).
suppressMessages(library(tidyverse))
R <- "D:/pyprojects/cv_compare_acmt/inputs"
yrs <- c(2004:2019, 2021:2024)
excl <- function(d, y) if (y == 2005) filter(d, !(Region_name == "nn1" & Interval <= 9), !(Region_name == "sn6tonn1" & Interval >= 10 & Interval <= 16)) else d
one <- function(dir, y) {
  a <- read_csv(file.path(R, dir, sprintf("acoustic_%d.csv", y)), show_col_types = FALSE, guess_max = 1e5) %>%
    mutate(fish_ha = if_else(is.finite(fish_ha), fish_ha, 0)) %>% excl(y)
  t <- read_csv(file.path(R, dir, sprintf("trawl_%d_optrop.csv", y)), show_col_types = FALSE)
  tibble(year = y, transects = n_distinct(a$Region_name), intervals = nrow(distinct(a, Region_name, Interval)),
         cells = nrow(distinct(a, Region_name, Interval, Layer)), tows = nrow(t),
         fish_ha_sum = sum(a$fish_ha), fish_ha_deep = sum(a$fish_ha[a$Layer_depth_min >= 40]))
}
x <- map_dfr(yrs, function(y) bind_cols(one("version_of_record", y) %>% rename_with(~paste0(.x, "_131"), -year),
                                         one("echonet2fish_v1.3.7", y) %>% select(-year) %>% rename_with(~paste0(.x, "_137"))))
x <- x %>% mutate(ratio_fish = fish_ha_sum_137 / fish_ha_sum_131, ratio_deep = fish_ha_deep_137 / fish_ha_deep_131)
options(width = 250); print(as.data.frame(x %>% select(year, transects_131, transects_137, intervals_131, intervals_137, cells_131, cells_137, tows_131, tows_137, ratio_fish, ratio_deep)), digits = 3)
write_csv(x, "D:/pyprojects/cv_compare_acmt/output/inputs_v131_vs_v137.csv")
# species columns?
a <- read_csv(file.path(R, "echonet2fish_v1.3.7", "acoustic_2019.csv"), show_col_types = FALSE, n_max = 5); print(names(a))
# 2005 shared leg in v1.3.7
a <- read_csv(file.path(R, "echonet2fish_v1.3.7", "acoustic_2005.csv"), show_col_types = FALSE, guess_max = 1e5)
p <- a %>% filter(Region_name %in% c("nn1", "sn6tonn1")) %>% distinct(Region_name, Interval, Lat_M, Lon_M) %>% arrange(Interval)
print(as.data.frame(p %>% pivot_wider(names_from = Region_name, values_from = c(Lat_M, Lon_M)) %>% filter(Interval <= 17)), digits = 7)
