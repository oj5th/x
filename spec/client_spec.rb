require_relative '../lib/shiftcare/client'

RSpec.describe ShiftCare::Client do
  let(:attributes) do
    {
      id: 1,
      full_name: "John Doe",
      email: "john@example.com"
    }
  end

  subject { described_class.new(attributes) }

  it "initializes with id, full_name, and email" do
    expect(subject.id).to eq(1)
    expect(subject.full_name).to eq("John Doe")
    expect(subject.email).to eq("john@example.com")
  end

  it "formats to_s correctly" do
    expect(subject.to_s).to eq("John Doe (ID: 1, Email: john@example.com)")
  end
end
