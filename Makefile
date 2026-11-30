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
incidents-table: tables/incidents.csv

tables/incidents.csv: lib/incidents_table.rb input/ma-2025.csv $(wildcard input/reports/2025/*/*) $(wildcard input/summaries/2025/*/*)
	ruby lib/incidents_table.rb

tables/progress.csv: lib/progress_table.rb tables/incidents.csv
	ruby $< > $@

tables/table%.csv: lib/table%.rb $(wildcard input/ma-*.csv)
	mkdir -p tables
	ruby $< > $@

TABLES = tables/tablecount.csv tables/table1.csv tables/table2.csv tables/table3.csv tables/table18.csv tables/progress.csv

.PHONY: readme
readme: $(TABLES)
	ruby lib/readme_tables.rb
