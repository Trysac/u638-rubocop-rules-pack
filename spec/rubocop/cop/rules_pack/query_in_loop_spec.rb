# frozen_string_literal: true

require "spec_helper"

RSpec.describe RuboCop::Cop::RulesPack::QueryInLoop do
  include_context "with a rules pack cop"

  it "marks User.find inside each" do
    expect_offense(<<~RUBY)
      ids.each do |id|
        User.find(id)
        ^^^^^^^^^^^^^ `User.find` queries once per `each` iteration; load the records before the loop.
      end
    RUBY
  end

  it "marks User.where inside each" do
    expect_offense(<<~RUBY)
      ids.each do |id|
        User.where(id: id)
        ^^^^^^^^^^^^^^^^^^ `User.where` queries once per `each` iteration; load the records before the loop.
      end
    RUBY
  end

  it "marks User.find_by inside map" do
    expect_offense(<<~RUBY)
      emails.map do |e|
        User.find_by(email: e)
        ^^^^^^^^^^^^^^^^^^^^^^ `User.find_by` queries once per `map` iteration; load the records before the loop.
      end
    RUBY
  end

  context "with a custom loop method" do
    let(:cop_config) { { "LoopMethods" => ["each_slice"] } }

    it "marks the query" do
      expect_offense(<<~RUBY)
        ids.each_slice(2) do |group|
          User.find(group)
          ^^^^^^^^^^^^^^^^ `User.find` queries once per `each_slice` iteration; load the records before the loop.
        end
      RUBY
    end
  end

  it "gives no offence to find with a block" do
    expect_no_offenses(<<~RUBY)
      ids.each do |id|
        users.find { |u| u.id == id }
        User.find { |u| u.id == id }
      end
    RUBY
  end

  it "gives no offence outside a loop" do
    expect_no_offenses("User.find(1)\n")
  end

  it "gives no offence to a non constant receiver" do
    expect_no_offenses(<<~RUBY)
      ids.each { |id| users.find(id) }
    RUBY
  end

  it "gives no offence to a query that builds the looped collection" do
    expect_no_offenses(<<~RUBY)
      User.where(active: true).each { |u| u }
    RUBY
  end

  it "does not look across a method boundary" do
    expect_no_offenses(<<~RUBY)
      ids.each do |id|
        define(id) do
          def load
            User.find(1)
          end
        end
      end
    RUBY
  end
end
