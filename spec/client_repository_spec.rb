require_relative '../lib/shiftcare/client_repository'

RSpec.describe ShiftCare::ClientRepository do
  let(:data) do
    [
      { id: 1, full_name: "Alice Smith", email: "alice@example.com" },
      { id: 2, full_name: "Bob Jones", email: "bob@example.com" },
      { id: 3, full_name: "Alice Johnson", email: "alice@example.com" }
    ]
  end

  subject { described_class.new(data) }

  it "returns all clients" do
    expect(subject.all.size).to eq(3)
  end

  it "searches by dynamic field (full_name)" do
    results = subject.find_by_field(:full_name, "Alice")
    expect(results.map(&:full_name)).to contain_exactly("Alice Smith", "Alice Johnson")
  end

  it "searches by dynamic field (email)" do
    results = subject.find_by_field(:email, "bob")
    expect(results.map(&:email)).to eq(["bob@example.com"])
  end

  it "handles missing field gracefully" do
    expect {
      subject.find_by_field(:nonexistent, "whatever")
    }.not_to raise_error
  end

  it "groups clients by email" do
    grouped = subject.group_by_email
    expect(grouped["alice@example.com"].size).to eq(2)
    expect(grouped["bob@example.com"].size).to eq(1)
  end
end