require_relative '../lib/shiftcare/search_service'
require_relative '../lib/shiftcare/client_repository'

RSpec.describe ShiftCare::SearchService do
  let(:data) do
    [
      { id: 1, full_name: "John Doe", email: "john@example.com" },
      { id: 2, full_name: "Jane Smith", email: "jane@example.com" },
      { id: 3, full_name: "Jane Smith", email: "jane.smith@yahoo.com" }
    ]
  end

  let(:repo) { ShiftCare::ClientRepository.new(data) }
  subject { described_class.new(repo) }

  it "searches by full_name" do
    results = subject.search_by(:full_name, "john")
    expect(results.map(&:full_name)).to include("John Doe")
  end

  it "searches by email" do
    results = subject.search_by(:email, "jane")
    expect(results.map(&:email)).to include("jane@example.com")
  end

  it "returns empty if no match" do
    results = subject.search_by(:full_name, "nonexistent")
    expect(results).to be_empty
  end

  it "searches by multiple fields" do
    results = subject.search_multiple(full_name: "jane", email: "yahoo.com")
    expect(results.size).to eq(1)
    expect(results.first.email).to eq("jane.smith@yahoo.com")
  end

  it "returns empty if multi-field search does not match all fields" do
    results = subject.search_multiple(full_name: "john", email: "yahoo.com")
    expect(results).to be_empty
  end
end