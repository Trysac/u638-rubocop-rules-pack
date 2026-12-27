# frozen_string_literal: true

RSpec.shared_context "with a rules pack cop" do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) { {} }
  let(:ruby_version) { 3.3 }
  let(:parser_engine) { :parser_whitequark }
  let(:config) do
    RuboCop::Config.new(
      { "AllCops" => { "TargetRubyVersion" => ruby_version }, described_class.cop_name => cop_config },
      "#{Dir.pwd}/.rubocop.yml"
    )
  end
  let(:cop) { described_class.new(config) }
end
