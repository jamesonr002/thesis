# ===============================================
# Program: 02_retail_data_vis.R
# Author: Jameson Roth
# Date: 2026 10 27
# Description: Produce data visualization 2 - retail counts for different subsets of zips
# ===============================================
library(tidyverse)
library(ggplot2)
library(rprojroot)
library(RColorBrewer)

#TODO: show shares

setwd(find_root(is_git_root))

pop <- read_csv("0_data/1_clean/population_by_cat.csv")

pop <- pop |>
	filter(central & (year=="2011")) |>
	mutate(
		cbsa_code = as.character(cbsa_code),
		year = as.character(year)
	) |>
	select(
		count,
		category,
		cbsa_name,
		cbsa_code,
		year,
		low_income,
		high_income,
		zipcode,
		zip_rank
	) |>
	mutate(
		category_pretty = case_when(
			category == "coffeeshopscafes" ~ "Coffee Shops",
			category == "delis" ~ "Delis",
			category == "dollarstores" ~ "Dollar Stores",
			category == "fastfood" ~ "Fast Food",
			category == "totartsentertainment" ~ "Arts and Entertainment",
			TRUE ~ "Other"
		),
		income_status = case_when(
			low_income ~ "Low Income",
			high_income ~ "High Income",
			TRUE ~ "Moderate Income"
		)
	) |>
	group_by(income_status, category_pretty) |>
	summarize(count = sum(count)) |>
	ungroup() |>
	filter(category_pretty != "Other")


pop$income_status <- factor(pop$income_status, levels = c("Low Income", "Moderate Income", "High Income"))

all_cbsa <- ggplot(pop, aes(x = count, y = income_status, fill = category_pretty)) +
        geom_col(stat = "identity", position = "fill", width = 0.5) +
	xlab("Retail Distribution") +
	ylab("Income Group") +
	labs(
		title = "Figure 1: Retail Distribution by Median Income in 2011",
		caption = "Includes ZIP codes in central counties across all CBSAs in 2011.
		\n Low income: a median income in the bottom fortieth percentile relative to the CBSA.
		\n Moderate income: a median income between the 40th and 75th percentile relative to the CBSA.
		\n High income: a median income in the top 25th percentile relative to the CBSA."
	) +
	theme(
		panel.background = element_rect(
			fill = "white",
		),
		axis.text.x = element_blank(),
		text = element_text(size = 11, family = "Times")
	) +
	scale_fill_brewer(palette = "Reds") +
	guides(fill = guide_legend(title = "Retail Category"))
show(all_cbsa)

ggsave(
	"4_drafts/figures/all_cbsa_retail.png",
	all_cbsa,
	width = 170,
	height = 100,
	units = "mm"
)
