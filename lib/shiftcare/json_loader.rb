require 'json'

module ShiftCare
  class JsonLoader
    def self.load(path)
      raise ArgumentError, "File not found: #{path}" unless File.exist?(path)

      JSON.parse(File.read(path), symbolize_names: true)
    rescue JSON::ParserError => e
      raise "Invalid JSON format: #{e.message}"
    end
  end
end
