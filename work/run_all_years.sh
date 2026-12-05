#!/bin/sh
# Steps 01-06 for every year, then 07-08 (which draw all years).
RS="/c/Program Files/R/R-4.4.0/bin/Rscript.exe"
cd /d/pyprojects/cv_compare_acmt
for y in 2004 2005 2006 2007 2008 2009 2010 2011 2012 2013 2014 2015 2016 2017 2018 2019 2021 2022 2023 2024; do
  echo "== $y"; YEAR=$y "$RS" run_all.R 01 02 03 04 05 06 || exit 1
done
echo "== all years"; "$RS" run_all.R 07 08
