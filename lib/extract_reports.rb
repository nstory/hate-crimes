#!/usr/bin/env ruby
# Runs /extract-reports on every input/responses/<year>/<agency> directory
# that has no input/reports/<year>/<agency> counterpart yet, one Claude
# session per agency.

todo = Dir["input/responses/*/*/"].map { |dir| dir.chomp("/") }.sort.reject do |dir|
  Dir.exist?(dir.sub("input/responses/", "input/reports/"))
end

puts "nothing to extract" if todo.empty?

todo.each do |dir|
  puts "extracting #{dir}"
  system("claude", "-p", "--dangerously-skip-permissions", "/extract-reports #{dir}", exception: true)
end
