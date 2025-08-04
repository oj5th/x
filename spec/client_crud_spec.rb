require 'fileutils'
require_relative '../lib/shiftcare/client_repository'
require_relative '../lib/shiftcare/client_crud_service'

RSpec.describe ShiftCare::ClientCrudService do
  let(:initial_data) do
    [
      { id: 1, full_name: "Alice", email: "alice@example.com" },
      { id: 2, full_name: "Bob", email: "bob@example.com" }
    ]
  end

  let(:test_file_path) { 'tmp/test_clients.json' }

  before do
    FileUtils.mkdir_p('tmp')
    File.write(test_file_path, JSON.pretty_generate(initial_data))
  end

  after do
    File.delete(test_file_path) if File.exist?(test_file_path)
  end

  let(:repo) { ShiftCare::ClientRepository.new(initial_data, test_file_path) }
  subject { described_class.new(repo) }

  describe "#add_client" do
    it "adds a new client with an incremented ID" do
      new_client = subject.add_client(full_name: "Charlie", email: "charlie@example.com")

      expect(new_client.id).to eq(3)
      expect(new_client.full_name).to eq("Charlie")
      expect(new_client.email).to eq("charlie@example.com")
      expect(repo.all.map(&:email)).to include("charlie@example.com")
    end
  end

  describe "#edit_client" do
    it "updates the full_name and email of an existing client" do
      subject.edit_client(1, full_name: "Alice Updated", email: "alice_new@example.com")

      updated = repo.all.find { |c| c.id == 1 }
      expect(updated.full_name).to eq("Alice Updated")
      expect(updated.email).to eq("alice_new@example.com")
    end

    it "raises error when editing non-existent client" do
      expect {
        subject.edit_client(99, full_name: "Ghost")
      }.to raise_error("Client with ID 99 not found")
    end
  end

  describe "#delete_client" do
    it "removes the client by ID" do
      subject.delete_client(2)

      expect(repo.all.map(&:id)).not_to include(2)
    end

    it "raises error when deleting non-existent client" do
      expect {
        subject.delete_client(999)
      }.to raise_error("Client with ID 999 not found")
    end
  end
end
