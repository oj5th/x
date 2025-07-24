require_relative 'client'

module ShiftCare
  class ClientRepository
    def initialize(raw_clients)
      @clients = raw_clients.map { |attrs| Client.new(attrs) }
    end

    def all
      @clients
    end

    def find_by_field(field, query)
      @clients.select do |client|
        value = client.public_send(field) rescue nil
        value&.to_s&.downcase&.include?(query.downcase)
      end
    end

    def group_by_email
      @clients.group_by(&:email)
    end
  end
end
