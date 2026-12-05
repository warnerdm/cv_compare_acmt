suppressMessages(library(tidyverse))
R <- "D:/pyprojects/cv_compare_acmt/inputs"
for (y in c(2004:2019, 2021:2024)) {
  f <- function(d) read_csv(file.path(R, d, sprintf("trawl_%d_optrop.csv", y)), show_col_types = FALSE)
  g <- function(d) read_csv(file.path(R, d, sprintf("trawl_%d_tr_catch.csv", y)), show_col_types = FALSE) %>% arrange(OP_ID, SPECIES, N)
  a <- f("version_of_record"); b <- f("echonet2fish_v1.3.7")
  same_tows <- setequal(a$OP_ID, b$OP_ID); same_catch <- isTRUE(all.equal(as.data.frame(g("version_of_record")), as.data.frame(g("echonet2fish_v1.3.7")), check.attributes = FALSE))
  h <- function(d) read_csv(file.path(R, d, sprintf("acoustic_%d.csv", y)), show_col_types = FALSE, guess_max = 1e5) %>% count(Region_name, name = "n") 
  ivd <- full_join(h("version_of_record"), h("echonet2fish_v1.3.7"), by = "Region_name") %>% filter(is.na(n.x) | is.na(n.y) | n.x != n.y)
  cat(y, "tows same:", same_tows, " catch same:", same_catch, " transects with other cell counts:", if (nrow(ivd)) paste(sprintf("%s %s->%s", ivd$Region_name, ivd$n.x, ivd$n.y), collapse = ", ") else "none", "\n")
}
