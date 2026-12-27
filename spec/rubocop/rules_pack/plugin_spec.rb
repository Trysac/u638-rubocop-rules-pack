# frozen_string_literal: true

require "spec_helper"

RSpec.describe RuboCop::RulesPack::Plugin do
  subject(:plugin) { described_class.new }

  it "describes itself" do
    about = plugin.about
    expect(about.name).to eq("rubocop-rules-pack")
    expect(about.version).to eq(Trysac::RubocopRulesPack::VERSION)
  end

  it "supports the rubocop engine only" do
    expect(plugin.supported?(Struct.new(:engine).new(:rubocop))).to be(true)
    expect(plugin.supported?(Struct.new(:engine).new(:standard))).to be(false)
  end

  it "points to an existing default configuration" do
    rules = plugin.rules(Struct.new(:engine).new(:rubocop))
    expect(rules.type).to eq(:path)
    expect(File.file?(rules.value.to_s)).to be(true)
  end

  it "is named and packaged so that RuboCop finds it by the gem name" do
    spec = Gem::Specification.load(File.expand_path("../../../library.gemspec", __dir__))
    expect(spec.name).to eq("rubocop-rules-pack")
    expect(spec.metadata["default_lint_roller_plugin"]).to eq(described_class.name)
    expect(spec.files).to include("lib/config/default.yml", "lib/rubocop/rules/pack.rb")
  end
end
