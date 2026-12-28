# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RubocopRulesPack::Text do
  it "trims and converts separators" do
    input = "  app#{described_class::BACKSLASH}domain/ "
    expect(described_class.to_posix(input)).to eq("app/domain/")
  end

  it "raises a typed error for nil and blank input" do
    expect { described_class.to_posix(nil) }.to raise_error(Trysac::RubocopRulesPack::BlankInputError)
    expect { described_class.to_posix("   ") }.to raise_error(Trysac::RubocopRulesPack::BlankInputError)
  end

  it "raises a typed error for oversized input without echoing it" do
    big = "a" * (described_class::MAX_LENGTH + 1)
    expect { described_class.to_posix(big) }.to raise_error(Trysac::RubocopRulesPack::InputTooLargeError) do |error|
      expect(error.code).to eq("input_too_large")
      expect(error.message).not_to include("aaaa")
    end
  end

  it "gives every error a stable code and a base class" do
    expect(Trysac::RubocopRulesPack::BlankInputError.new.code).to eq("blank_input")
    expect(Trysac::RubocopRulesPack::Error.new.code).to eq("rules_pack_error")
    expect(Trysac::RubocopRulesPack::BlankInputError.new).to be_a(Trysac::RubocopRulesPack::Error)
  end

  it "cuts error messages to 200 characters" do
    expect(Trysac::RubocopRulesPack::Error.new("x" * 500).message.length).to eq(200)
  end
end
