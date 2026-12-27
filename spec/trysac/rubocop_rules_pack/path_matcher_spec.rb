# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RubocopRulesPack::PathMatcher do
  it "matches relative and absolute paths" do
    expect(described_class.matches?("app/domain/order.rb", "app/domain")).to be(true)
    expect(described_class.matches?("/srv/app/domain/order.rb", "./app/domain/")).to be(true)
  end

  it "does not match glued names or the file name itself" do
    expect(described_class.matches?("myapp/domain/order.rb", "app/domain")).to be(false)
    expect(described_class.matches?("app/domain", "app/domain")).to be(false)
    expect(described_class.matches?("app/models/order.rb", "app/domain")).to be(false)
  end

  it "never matches a nil file" do
    expect(described_class.matches?(nil, "app")).to be(false)
  end

  it "raises typed errors for blank settings" do
    expect { described_class.matches?("a/b.rb", "/") }.to raise_error(Trysac::RubocopRulesPack::BlankInputError)
    expect { described_class.matches?("a/b.rb", " ") }.to raise_error(Trysac::RubocopRulesPack::BlankInputError)
    expect { described_class.matches?(" ", "a") }.to raise_error(Trysac::RubocopRulesPack::BlankInputError)
  end
end
