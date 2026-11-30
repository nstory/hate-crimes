#!/usr/bin/env ruby
# Progress on gathering incident reports: how many of the incidents in an
# incidents CSV (from lib/incidents_table.rb) we've received a report for, been
# denied, or are still waiting on (anything neither received nor denied).
# Writes CSV to stdout.
#
#   ruby lib/progress_table.rb tables/incidents-2025.csv

require "csv"

abort "usage: ruby lib/progress_table.rb INCIDENTS_CSV" unless ARGV.size == 1

statuses = CSV.read(ARGV[0], headers: true)
              .map { |row| row["request_status"] || "In Progress" }
              .tally

CSV($stdout) do |csv|
  csv << ["Status", "Incidents"]
  ["Received", "Denied", "In Progress"].each { |s| csv << [s, statuses.fetch(s, 0)] }
  csv << ["Total", statuses.values.sum]
end
