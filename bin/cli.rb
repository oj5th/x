#!/usr/bin/env ruby

require 'optparse'
require_relative '../lib/shiftcare/json_loader'
require_relative '../lib/shiftcare/client_repository'
require_relative '../lib/shiftcare/search_service'
require_relative '../lib/shiftcare/duplicate_email_service'

options = {
  file: 'data/clients.json',
  field: 'full_name',
  query: nil
}

subcommand = ARGV.shift

OptionParser.new do |opts|
  opts.banner = "Usage: cli.rb [search|duplicates] [options]"

  opts.on('--field=FIELD', 'Field to search (default: full_name)') { |v| options[:field] = v }
  opts.on('--query=QUERY', 'Search query') { |v| options[:query] = v }
  opts.on('--file=FILE', 'Path to JSON data file') { |v| options[:file] = v }
end.parse!

data = ShiftCare::JsonLoader.load(options[:file])
repo = ShiftCare::ClientRepository.new(data)

case subcommand
when 'search'
  if options[:query].nil? || options[:query].strip.empty?
    puts "Please provide a --query for search."
    exit(1)
  end

  results = ShiftCare::SearchService.new(repo).search_by(options[:field], options[:query])
  if results.any?
    results.each { |client| puts "- #{client}" }
  else
    puts "No matching records found for '#{options[:query]}' in field '#{options[:field]}'."
  end

when 'duplicates'
  duplicates = ShiftCare::DuplicateEmailService.new(repo).find_duplicates
  if duplicates.any?
    puts "Duplicate emails found:"
    duplicates.each do |email, clients|
      puts "#{email}:"
      clients.each { |client| puts "  - #{client}" }
    end
  else
    puts "No duplicate emails found."
  end

else
  puts "Unknown command. Use 'search' or 'duplicates'."
end
