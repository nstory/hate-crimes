#!/usr/bin/env ruby
# Progress on gathering incident reports: how many of the incidents in an
# incidents CSV (from lib/incidents_table.rb) we've received a report for, been
# denied, or are still waiting on (anything neither received nor denied), for
# all incidents and for antisemitic (Anti-Jewish bias) incidents only.
# Writes CSV to stdout.
#
#   ruby lib/progress_table.rb tables/incidents-2025.csv

require "csv"

abort "usage: ruby lib/progress_table.rb INCIDENTS_CSV" unless ARGV.size == 1

rows = CSV.read(ARGV[0], headers: true)
antisemitic = rows.select { |row| row["incident_offense_biases"].to_s.split(/\s*[|;]\s*/).include?("Anti-Jewish") }

tally = ->(rs) { rs.map { |row| row["request_status"] || "In Progress" }.tally }
all = tally.(rows)
anti = tally.(antisemitic)

CSV($stdout) do |csv|
  csv << ["Status", "All Incidents", "Antisemitic Incidents"]
  ["Received", "Denied", "In Progress"].each { |s| csv << [s, all.fetch(s, 0), anti.fetch(s, 0)] }
  csv << ["Total", rows.size, antisemitic.size]
end
