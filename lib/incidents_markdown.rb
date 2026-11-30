#!/usr/bin/env ruby
# Renders tables/incidents-YEAR.csv as Markdown for reading on GitHub: one
# section per incident, with the ID linked to the report on Google Drive when
# there is one, the other columns as a one-row table, and the summary below.
#
#   ruby lib/incidents_markdown.rb tables/incidents-YEAR.csv > tables/incidents-YEAR.md

require "csv"

# Shown as a one-row table under each incident's heading; the summary
# follows as a paragraph since it's too long for a table cell.
FIELDS = {
  "incident_date" => "Date",
  "agency_pub_agency_name" => "Agency",
  "incident_offense_names" => "Offenses",
  "incident_offense_biases" => "Biases",
  "offender_count" => "Offenders",
  "incident_exceptional_clearance" => "Exceptional clearance",
  "request_status" => "Report",
}.freeze

def esc(text)
  text.gsub(/[\\`*_\[\]<>|#]/) { "\\#{_1}" }
end

abort "usage: ruby lib/incidents_markdown.rb tables/incidents-YEAR.csv" unless ARGV.size == 1
path = ARGV[0]
year = path[/\d{4}/]
rows = CSV.read(path, headers: true)

puts "# #{year} incidents"
puts
puts "[Download as CSV](./#{File.basename(path)})"

rows.sort_by { [_1["agency_pub_agency_name"].to_s, _1["incident_date"].to_s, _1["month_ddocname"]] }.each do |row|
  id = "`#{row["month_ddocname"]}`"
  url = row["report_url"].to_s
  puts
  puts "### #{url.empty? ? id : "[#{id}](#{url})"}"
  puts
  puts "| #{FIELDS.values.join(" | ")} |"
  puts "|#{" --- |" * FIELDS.size}"
  puts "| #{FIELDS.keys.map { esc(row[_1].to_s.strip) }.join(" | ")} |"
  summary = row["summary"].to_s.strip
  unless summary.empty?
    puts
    puts esc(summary)
  end
end
