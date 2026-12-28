# frozen_string_literal: true

require "spec_helper"
require "yaml"

RSpec.describe "config/default.yml" do
  let(:path) { File.expand_path("../../../lib/config/default.yml", __dir__) }
  let(:config) { YAML.safe_load_file(path) }
  let(:names) do
    %w[
      LayerDependency SwallowedError ArrayIncludeInLoop QueryInLoop DirectClock SortFirst LongParameterBoolean
    ].map { |name| "RulesPack/#{name}" }
  end

  it "has a section for every cop and nothing else" do
    expect(config.keys).to match_array(names)
  end

  it "gives each section Enabled, Description and VersionAdded" do
    names.each do |name|
      section = config.fetch(name)
      expect([true, false]).to include(section["Enabled"]), name
      expect(section["Description"]).to be_a(String), name
      expect(section["VersionAdded"]).to match(/\A\d+\.\d+\.\d+\z/), name
    end
  end

  it "names an existing cop class for every section" do
    names.each do |name|
      klass = Object.const_get("RuboCop::Cop::#{name.sub("/", "::")}")
      expect(klass.cop_name).to eq(name)
    end
  end
end
