require_relative '../lib/shiftcare/duplicate_email_service'
require_relative '../lib/shiftcare/client_repository'

RSpec.describe ShiftCare::DuplicateEmailService do
  let(:data) do
    [
      { id: 1, full_name: "A", email: "dup@example.com" },
      { id: 2, full_name: "B", email: "unique@example.com" },
      { id: 3, full_name: "C", email: "dup@example.com" }
    ]
  end

  let(:repo) { ShiftCare::ClientRepository.new(data) }
  subject { described_class.new(repo) }

  it "finds duplicate emails" do
    duplicates = subject.find_duplicates
    expect(duplicates.keys).to include("dup@example.com")
    expect(duplicates["dup@example.com"].size).to eq(2)
  end

  it "returns empty hash if no duplicates" do
    repo = ShiftCare::ClientRepository.new([
      { id: 1, full_name: "X", email: "a@example.com" },
      { id: 2, full_name: "Y", email: "b@example.com" }
    ])
    duplicates = described_class.new(repo).find_duplicates
    expect(duplicates).to be_empty
  end
end