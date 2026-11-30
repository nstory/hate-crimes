# Separate make invocations, in order: each step's $(wildcard ...) prerequisites
# must be re-read after the previous step has created new reports/summaries.
.PHONY: all
all:
	$(MAKE) extract-reports
	$(MAKE) summarize-reports
	$(MAKE) readme

.PHONY: extract-reports
extract-reports:
	ruby lib/extract_reports.rb

.PHONY: summarize-reports
summarize-reports:
	ruby lib/summarize_reports.rb

.PHONY: incidents-table
incidents-table: tables/incidents-2025.csv tables/incidents-2024.csv

# One explicit rule per year: $(wildcard) can't use the % from a pattern rule.
tables/incidents-2025.csv: lib/incidents_table.rb input/ma-2025.csv $(wildcard input/reports/2025/*/*) $(wildcard input/summaries/2025/*/*)
	ruby $< 2025

tables/incidents-2024.csv: lib/incidents_table.rb input/ma-2024.csv $(wildcard input/reports/2024/*/*) $(wildcard input/summaries/2024/*/*)
	ruby $< 2024

tables/progress2025.csv: lib/progress_table.rb tables/incidents-2025.csv
	ruby $^ > $@

tables/progress2024.csv: lib/progress_table.rb tables/incidents-2024.csv
	ruby $^ > $@

tables/table%.csv: lib/table%.rb $(wildcard input/ma-*.csv)
	mkdir -p tables
	ruby $< > $@

TABLES = tables/tablecount.csv tables/table1.csv tables/table2.csv tables/table3.csv tables/table18.csv tables/progress2025.csv tables/progress2024.csv

.PHONY: readme
readme: $(TABLES)
	ruby lib/readme_tables.rb
