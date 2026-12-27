# frozen_string_literal: true

require "spec_helper"

RSpec.describe RuboCop::Cop::RulesPack::ArrayIncludeInLoop do
  include_context "with a rules pack cop"

  it "marks include? on an array literal variable inside each" do
    expect_offense(<<~RUBY)
      ids = [1, 2]
      items.each do |x|
        ids.include?(x)
        ^^^^^^^^^^^^^^^ `ids.include?` scans the array on every iteration; build a Set once with `ids.to_set`.
      end
    RUBY
  end

  it "marks include? on a to_a variable inside map" do
    expect_offense(<<~RUBY)
      ids = list.to_a
      items.map do |x|
        ids.include?(x)
        ^^^^^^^^^^^^^^^ `ids.include?` scans the array on every iteration; build a Set once with `ids.to_set`.
      end
    RUBY
  end

  it "marks include? inside select" do
    expect_offense(<<~RUBY)
      allowed = [1]
      items.select do |x|
        allowed.include?(x)
        ^^^^^^^^^^^^^^^^^^^ `allowed.include?` scans the array on every iteration; build a Set once with `allowed.to_set`.
      end
    RUBY
  end

  it "gives no offence outside a loop" do
    expect_no_offenses(<<~RUBY)
      ids = [1, 2]
      ids.include?(1)
    RUBY
  end

  it "gives no offence for a method parameter" do
    expect_no_offenses(<<~RUBY)
      def run(ids, items)
        items.each { |x| ids.include?(x) }
      end
    RUBY
  end

  it "gives no offence for a Set variable" do
    expect_no_offenses(<<~RUBY)
      ids = list.to_set
      items.each { |x| ids.include?(x) }
    RUBY
  end

  it "gives no offence when the variable is not always an array" do
    expect_no_offenses(<<~RUBY)
      ids = [1]
      ids = fetch_ids
      items.each { |x| ids.include?(x) }
    RUBY
  end

  it "gives no offence for a multiple assignment" do
    expect_no_offenses(<<~RUBY)
      ids, other = pair
      items.each { |x| ids.include?(x) }
    RUBY
  end
end
