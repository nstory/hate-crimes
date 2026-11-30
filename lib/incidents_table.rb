#!/usr/bin/env ruby
# Builds one row per incident from input/ma-YEAR.csv (which has one row per
# offense), joined with the reports and summaries in input/{reports,summaries}/YEAR/:
#
#   request_status  Received (report PDF), Denied (withheld .txt), or blank
#   summary         the one-sentence summary for received reports, else blank
#   report_url      Google Drive link to the received report PDF (from
#                   input/drive-links.csv, written by `make drive-links`)
#
# Only incidents we requested reports for are included (see SCOPE).
#
#   ruby lib/incidents_table.rb YEAR   # writes tables/incidents-YEAR.csv

require "csv"
require "fileutils"

COLUMNS = %w[
  month_ddocname
  agency_pub_agency_name
  incident_date
  incident_offense_count
  incident_offense_names
  incident_offense_biases
  offender_count
  incident_exceptional_clearance
].freeze

# Years where we requested only some incidents: an incident is in scope if
# any of its offenses' incident_offense_biases matches. Other years: all.
# Keep in sync with "Year-specific scope" in .claude/skills/extract-reports/SKILL.md.
SCOPE = {
  2024 => /Anti-Jewish/,
}.freeze

abort "usage: ruby lib/incidents_table.rb YEAR" unless ARGV.size == 1 && ARGV[0].match?(/\A\d{4}\z/)
YEAR = Integer(ARGV[0])
OUT = "tables/incidents-#{YEAR}.csv"

offenses = CSV.read("input/ma-#{YEAR}.csv", headers: true)
incidents = offenses.group_by { |row| row["month_ddocname"] }
if (bias = SCOPE[YEAR])
  incidents.select! { |_, rows| rows.any? { |row| row["incident_offense_biases"].to_s.match?(bias) } }
end

# month_ddocname => { "pdf" => path, "txt" => path }
reports = Hash.new { |h, k| h[k] = {} }
Dir["input/reports/#{YEAR}/*/*.{pdf,txt}"].each do |path|
  reports[File.basename(path, ".*")][File.extname(path).delete(".")] = path
end

# local report path => Google Drive URL
DRIVE_LINKS = "input/drive-links.csv"
drive_urls = File.exist?(DRIVE_LINKS) ? CSV.read(DRIVE_LINKS, headers: true).to_h { |r| [r["path"], r["url"]] } : {}
warn "#{DRIVE_LINKS} missing; run `make drive-links`" if drive_urls.empty?

(reports.keys - incidents.keys).sort.each do |name|
  warn "report file with no matching incident: #{reports[name].values.join(', ')}"
end

rows = incidents.map do |name, offense_rows|
  first = offense_rows.first
  files = reports.fetch(name, {})
  warn "both .pdf and .txt for #{name}" if files.size > 1

  status, summary =
    if (pdf = files["pdf"])
      summary_path = pdf.sub("input/reports/", "input/summaries/").sub(/\.pdf\z/, ".txt")
      if File.exist?(summary_path)
        ["Received", File.read(summary_path).strip]
      else
        warn "no summary yet for #{pdf}"
        ["Received", nil]
      end
    elsif files["txt"]
      ["Denied", nil]
    end

  path = files["pdf"]
  url = path && drive_urls[path]
  warn "no Drive link for #{path}; run `make drive-sync`" if path && !url && !drive_urls.empty?

  COLUMNS.map { |col| first[col] } + [status, summary, url]
end

rows.sort_by! { |row| [row[COLUMNS.index("incident_date")].to_s, row[0]] }

FileUtils.mkdir_p(File.dirname(OUT))
CSV.open(OUT, "w") do |csv|
  csv << COLUMNS + %w[request_status summary report_url]
  rows.each { |row| csv << row }
end

puts "wrote #{rows.size} incidents to #{OUT}"
