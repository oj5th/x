#!/usr/bin/env ruby

require 'optparse'
require_relative '../lib/shiftcare/json_loader'
require_relative '../lib/shiftcare/client_repository'
require_relative '../lib/shiftcare/search_service'
require_relative '../lib/shiftcare/duplicate_email_service'
require_relative '../lib/shiftcare/client_crud_service'

options = {
  file: 'data/clients.json',
  field: 'full_name',
  query: nil,
  id: nil,
  full_name: nil,
  email: nil
}

subcommand = ARGV.shift

OptionParser.new do |opts|
  opts.banner = "Usage: cli.rb [search|duplicates|add|edit|delete] [options]"

  opts.on('--field=FIELD', 'Field to search (default: full_name)') { |v| options[:field] = v }
  opts.on('--query=QUERY', 'Search query') { |v| options[:query] = v }
  opts.on('--file=FILE', 'Path to JSON data file') { |v| options[:file] = v }

  opts.on('--id=ID', Integer, 'Client ID (for edit or delete)') { |v| options[:id] = v }
  opts.on('--full_name=FULL_NAME', 'Client full name') { |v| options[:full_name] = v }
  opts.on('--email=EMAIL', 'Client email') { |v| options[:email] = v }
end.parse!

data = ShiftCare::JsonLoader.load(options[:file])
repo = ShiftCare::ClientRepository.new(data)
crud_service = ShiftCare::ClientCrudService.new(repo)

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

when 'search-multi'
  # Example: ruby cli.rb search-multi --field name=alice,email=bob@example.com
  if options[:query].nil? || options[:query].strip.empty?
    puts "Please provide a --query with field=query pairs separated by commas."
    exit(1)
  end

  fields_with_queries = {}
  options[:query].split(',').each do |pair|
    key, value = pair.split('=')
    if key && value
      fields_with_queries[key.strip] = value.strip
    end
  end

  if fields_with_queries.empty?
    puts "Invalid format for --query. Expected format: name=alice,email=bob@example.com"
    exit(1)
  end

  results = ShiftCare::SearchService.new(repo).search_multiple(fields_with_queries)

  if results.any?
    puts "Search results:"
    results.each { |client| puts "- #{client}" }
  else
    puts "No records found for: #{fields_with_queries}"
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

when 'add'
  if options[:full_name].nil? || options[:email].nil?
    puts "Please provide both --full_name and --email to add a client."
    exit(1)
  end

  new_client = crud_service.add_client(full_name: options[:full_name], email: options[:email])
  puts "Client added: #{new_client}"

when 'edit'
  if options[:id].nil?
    puts "Please provide --id to edit a client."
    exit(1)
  end

  begin
    updated = crud_service.edit_client(options[:id], full_name: options[:full_name], email: options[:email])
    puts "Client updated: #{updated}"
  rescue => e
    puts "Error: #{e.message}"
    exit(1)
  end

when 'delete'
  if options[:id].nil?
    puts "Please provide --id to delete a client."
    exit(1)
  end

  begin
    crud_service.delete_client(options[:id])
    puts "Client with ID #{options[:id]} deleted."
  rescue => e
    puts "Error: #{e.message}"
    exit(1)
  end

else
  puts "Unknown command. Use 'search', 'duplicates', 'add', 'edit', or 'delete'."
end
