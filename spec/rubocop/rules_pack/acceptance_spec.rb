# frozen_string_literal: true

require "spec_helper"

RSpec.describe "acceptance examples" do
  include_context "with a rules pack cop"

  def offenses_for(cop_class, source, file, cop_settings = {})
    cfg = RuboCop::Config.new(
      { "AllCops" => { "TargetRubyVersion" => 3.3 }, cop_class.cop_name => cop_settings },
      "#{Dir.pwd}/.rubocop.yml"
    )
    processed = RuboCop::ProcessedSource.new(source, 3.3, file)
    team = RuboCop::Cop::Team.new([cop_class.new(cfg)], cfg, raise_error: true)
    team.investigate(processed).offenses
  end

  it "RulesPack/LayerDependency marks app/domain only" do
    rules = { "Rules" => [{ "Path" => "app/domain", "Forbidden" => ["ActiveRecord"] }] }
    klass = RuboCop::Cop::RulesPack::LayerDependency
    expect(klass.cop_name).to eq("RulesPack/LayerDependency")
    expect(offenses_for(klass, "x = ActiveRecord::Base\n", "app/domain/order.rb", rules).size).to eq(1)
    expect(offenses_for(klass, "x = ActiveRecord::Base\n", "app/models/order.rb", rules)).to be_empty
  end

  it "RulesPack/SwallowedError marks rescue => e; nil" do
    klass = RuboCop::Cop::RulesPack::SwallowedError
    expect(klass.cop_name).to eq("RulesPack/SwallowedError")
    src = "begin\n  work\nrescue => e; nil\nend\n"
    expect(offenses_for(klass, src, "a.rb").size).to eq(1)
  end

  it "RulesPack/ArrayIncludeInLoop is named" do
    expect(RuboCop::Cop::RulesPack::ArrayIncludeInLoop.cop_name).to eq("RulesPack/ArrayIncludeInLoop")
  end

  it "RulesPack/QueryInLoop gives no offence to users.find { }" do
    klass = RuboCop::Cop::RulesPack::QueryInLoop
    expect(klass.cop_name).to eq("RulesPack/QueryInLoop")
    src = "ids.each do |id|\n  users.find { |u| u.id == id }\nend\n"
    expect(offenses_for(klass, src, "a.rb")).to be_empty
  end

  it "RulesPack/DirectClock is named" do
    expect(RuboCop::Cop::RulesPack::DirectClock.cop_name).to eq("RulesPack/DirectClock")
  end

  it "RulesPack/LongParameterBoolean is named" do
    expect(RuboCop::Cop::RulesPack::LongParameterBoolean.cop_name).to eq("RulesPack/LongParameterBoolean")
  end

  it "is loaded through LintRoller" do
    expect(RuboCop::RulesPack::Plugin.ancestors).to include(LintRoller::Plugin)
  end
end
