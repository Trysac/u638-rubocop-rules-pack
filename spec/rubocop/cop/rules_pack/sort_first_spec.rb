# frozen_string_literal: true

require "spec_helper"

RSpec.describe RuboCop::Cop::RulesPack::SortFirst do
  include_context "with a rules pack cop"

  it "marks sort.first and corrects it to min" do
    expect_offense(<<~RUBY)
      list.sort.first
      ^^^^^^^^^^^^^^^ Use `min` instead of `sort.first`.
    RUBY
    expect_correction(<<~RUBY)
      list.min
    RUBY
    expect_no_offenses("list.min\n")
  end

  it "marks sort.last and corrects it to max" do
    expect_offense(<<~RUBY)
      list.sort.last
      ^^^^^^^^^^^^^^ Use `max` instead of `sort.last`.
    RUBY
    expect_correction(<<~RUBY)
      list.max
    RUBY
  end

  it "marks an assigned call" do
    expect_offense(<<~RUBY)
      x = values.sort.last
          ^^^^^^^^^^^^^^^^ Use `max` instead of `sort.last`.
    RUBY
    expect_correction(<<~RUBY)
      x = values.max
    RUBY
  end

  it "marks the inner call of a chain" do
    expect_offense(<<~RUBY)
      list.sort.first.to_s
      ^^^^^^^^^^^^^^^ Use `min` instead of `sort.first`.
    RUBY
    expect_correction(<<~RUBY)
      list.min.to_s
    RUBY
  end

  it "does not mark first with an argument" do
    expect_no_offenses("list.sort.first(3)\n")
  end

  it "does not mark sort with a block or sort_by" do
    expect_no_offenses("list.sort { |a, b| b <=> a }.first\n")
    expect_no_offenses("list.sort_by(&:size).first\n")
  end

  it "does not mark sort alone" do
    expect_no_offenses("list.sort\n")
  end
end
