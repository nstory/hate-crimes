#!/usr/bin/env ruby
# Reads `rclone lsjson -R --files-only` of the Drive copy of input/reports on
# stdin and writes a CSV mapping each local report path to its Drive URL.
#
#   rclone lsjson -R --files-only REMOTE:reports | ruby lib/drive_links.rb > input/drive-links.csv

require "csv"
require "json"

files = JSON.parse($stdin.read).sort_by { |f| f["Path"] }
puts CSV.generate_line(%w[path url])
files.each do |f|
  puts CSV.generate_line(["input/reports/#{f['Path']}", "https://drive.google.com/file/d/#{f['ID']}/view"])
end
