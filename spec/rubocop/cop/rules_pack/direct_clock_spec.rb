# frozen_string_literal: true

require "spec_helper"

RSpec.describe RuboCop::Cop::RulesPack::DirectClock do
  include_context "with a rules pack cop"

  let(:cop_config) { { "Folders" => ["app/services"] } }

  it "marks Time.now in a configured folder" do
    expect_offense(<<~RUBY, "app/services/report.rb")
      x = Time.now
          ^^^^^^^^ Do not call `Time.now` directly; inject a clock.
    RUBY
  end

  it "marks Date.today in a configured folder" do
    expect_offense(<<~RUBY, "app/services/report.rb")
      x = Date.today
          ^^^^^^^^^^ Do not call `Date.today` directly; inject a clock.
    RUBY
  end

  it "marks DateTime.now in a configured folder" do
    expect_offense(<<~RUBY, "app/services/report.rb")
      x = DateTime.now
          ^^^^^^^^^^^^ Do not call `DateTime.now` directly; inject a clock.
    RUBY
  end

  it "gives no offence to Time.at(0)" do
    expect_no_offenses("x = Time.at(0)\n", "app/services/report.rb")
  end

  it "gives no offence outside the configured folders" do
    expect_no_offenses("x = Time.now\n", "app/models/report.rb")
  end

  it "gives no offence to other receivers" do
    expect_no_offenses("x = Time.zone.now\n", "app/services/report.rb")
    expect_no_offenses("x = clock.now\n", "app/services/report.rb")
  end

  it "gives no offence without a file name when folders are configured" do
    expect_no_offenses("x = Time.now\n")
  end

  context "without folders" do
    let(:cop_config) { { "Folders" => [" "] } }

    it "applies to every file" do
      expect_offense(<<~RUBY, "lib/anything.rb")
        x = Time.now
            ^^^^^^^^ Do not call `Time.now` directly; inject a clock.
      RUBY
    end
  end
end
