require 'json'
require_relative 'client'

module ShiftCare
  class ClientRepository
    def initialize(raw_clients, data_path = 'data/clients.json')
      @clients = raw_clients.map { |attrs| Client.new(attrs) }
      @data_path = data_path
    end

    def all
      @clients
    end

    def group_by_email
      @clients.group_by(&:email)
    end

    def find_by_field(field, query)
      @clients.select do |client|
        value = client.public_send(field) rescue nil
        value&.to_s&.downcase&.include?(query.downcase)
      end
    end

    def find_by_fields(queries)
      @clients.select do |client|
        queries.all? do |field, query|
          value = client.public_send(field) rescue nil
          value&.to_s&.downcase&.include?(query.to_s.downcase)
        end
      end
    end

    def add(attributes)
      max_id = @clients.map(&:id).max || 0
      new_client = Client.new(attributes.merge(id: max_id + 1))
      @clients << new_client
      save
      new_client
    end

    def edit(id, updated_attrs)
      client = @clients.find { |c| c.id == id }
      raise "Client with ID #{id} not found" unless client

      # Only update non-nil attributes
      updated_attrs.each do |key, value|
        next if value.nil?
        client.public_send("#{key}=", value) if client.respond_to?("#{key}=")
      end

      save
      client
    end

    def delete(id)
      original_size = @clients.size
      @clients.reject! { |c| c.id == id }
      raise "Client with ID #{id} not found" if @clients.size == original_size

      save
    end

    private

    def save
      json_compatible = @clients.map(&:to_h)
      File.write(@data_path, JSON.pretty_generate(json_compatible))
    end
  end
end