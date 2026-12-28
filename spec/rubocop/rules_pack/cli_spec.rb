# frozen_string_literal: true

require "spec_helper"
require "open3"
require "json"
require "tmpdir"
require "rbconfig"

RSpec.describe "RuboCop started as a separate process" do
  let(:lib) { File.expand_path("../../../lib", __dir__) }
  let(:rubocop_bin) { Gem.bin_path("rubocop", "rubocop") }

  def run_rubocop(dir, *)
    Open3.capture3(
      RbConfig.ruby, "-I", lib, rubocop_bin, "--only", "RulesPack/SortFirst", "--cache", "false", *,
      "sample.rb", chdir: dir
    )
  end

  def write_project(dir)
    File.write(File.join(dir, ".rubocop.yml"), <<~YAML)
      plugins: rubocop-rules-pack
      AllCops:
        NewCops: disable
        SuggestExtensions: false
    YAML
    File.write(File.join(dir, "sample.rb"), <<~RUBY)
      # frozen_string_literal: true

      list = [3, 1, 2]
      puts list.sort.first
    RUBY
  end

  it "finds RulesPack/SortFirst through the plugin" do
    Dir.mktmpdir do |dir|
      write_project(dir)
      out, err, status = run_rubocop(dir, "--format", "json")
      expect(status.exitstatus).to eq(1), err
      offenses = JSON.parse(out)["files"].first["offenses"]
      expect(offenses.map { |offense| offense["cop_name"] }).to eq(["RulesPack/SortFirst"])
      expect(offenses.first["message"]).to eq("Use `min` instead of `sort.first`.")
    end
  end

  it "corrects the file and a second run finds nothing" do
    Dir.mktmpdir do |dir|
      write_project(dir)
      run_rubocop(dir, "--autocorrect-all")
      expect(File.read(File.join(dir, "sample.rb"))).to include("puts list.min")
      _out, _err, status = run_rubocop(dir)
      expect(status.exitstatus).to eq(0)
    end
  end
end
