# Separate make invocations, in order: each step's $(wildcard ...) prerequisites
# must be re-read after the previous step has created new reports/summaries.
.PHONY: all
all:
	$(MAKE) extract-reports
	$(MAKE) summarize-reports
	$(MAKE) drive-sync
	$(MAKE) readme

.PHONY: extract-reports
extract-reports:
	ruby lib/extract_reports.rb

.PHONY: summarize-reports
summarize-reports:
	ruby lib/summarize_reports.rb

.PHONY: incidents-table
incidents-table: tables/incidents-2025.csv tables/incidents-2024.csv tables/incidents-2025.md tables/incidents-2024.md

# One explicit rule per year: $(wildcard) can't use the % from a pattern rule.
tables/incidents-2025.csv: lib/incidents_table.rb input/ma-2025.csv $(wildcard input/reports/2025/*/*) $(wildcard input/summaries/2025/*/*) $(wildcard input/drive-links.csv)
	ruby $< 2025

tables/incidents-2024.csv: lib/incidents_table.rb input/ma-2024.csv $(wildcard input/reports/2024/*/*) $(wildcard input/summaries/2024/*/*) $(wildcard input/drive-links.csv)
	ruby $< 2024

tables/incidents-%.md: lib/incidents_markdown.rb tables/incidents-%.csv
	ruby $^ > $@

tables/progress2025.csv: lib/progress_table.rb tables/incidents-2025.csv
	ruby $^ > $@

tables/progress2024.csv: lib/progress_table.rb tables/incidents-2024.csv
	ruby $^ > $@

tables/table%.csv: lib/table%.rb $(wildcard input/ma-*.csv)
	mkdir -p tables
	ruby $< > $@

TABLES = tables/incidents-2025.md tables/incidents-2024.md tables/tablecount.csv tables/table1.csv tables/table2.csv tables/table3.csv tables/table18.csv tables/progress2025.csv tables/progress2024.csv

.PHONY: readme
readme: $(TABLES)
	ruby lib/readme_tables.rb

# Mirror input/reports and input/responses to the shared Google Drive folder.
# One-time setup: `rclone config` -> new remote named "gdrive", type "drive",
# scope "drive" (full access, so rclone can see a folder it didn't create).
# `make drive-sync-dry` shows what would change without changing anything.
GDRIVE_REMOTE ?= gdrive
GDRIVE_FOLDER_ID = 1UjFlBMfKRkSrX_9VG2SQyov2s-yEsk1Y
GDRIVE = $(GDRIVE_REMOTE),root_folder_id=$(GDRIVE_FOLDER_ID):
RCLONE_FLAGS ?= --progress --exclude .DS_Store

.PHONY: drive-sync drive-sync-dry
drive-sync:
	rclone sync input/reports $(GDRIVE)reports $(RCLONE_FLAGS)
	rclone sync input/responses $(GDRIVE)responses $(RCLONE_FLAGS)
	$(if $(findstring --dry-run,$(RCLONE_FLAGS)),,$(MAKE) drive-links)

# Drive URL for each report, used by lib/incidents_table.rb for report_url.
.PHONY: drive-links
drive-links:
	rclone lsjson -R --files-only $(GDRIVE)reports | ruby lib/drive_links.rb > input/drive-links.csv.tmp
	mv input/drive-links.csv.tmp input/drive-links.csv

drive-sync-dry:
	$(MAKE) drive-sync RCLONE_FLAGS="--dry-run --exclude .DS_Store"
