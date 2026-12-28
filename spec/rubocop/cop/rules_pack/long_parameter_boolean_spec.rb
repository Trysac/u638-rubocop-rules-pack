# frozen_string_literal: true

require "spec_helper"

RSpec.describe RuboCop::Cop::RulesPack::LongParameterBoolean do
  include_context "with a rules pack cop"

  it "marks two literal booleans" do
    expect_offense(<<~RUBY)
      run(true, false)
          ^^^^^^^^^^^ Call passes 2 literal boolean arguments positionally; use keyword arguments.
    RUBY
  end

  it "marks booleans mixed with other arguments on a receiver" do
    expect_offense(<<~RUBY)
      obj.save(false, true, 1)
               ^^^^^^^^^^^^^^ Call passes 2 literal boolean arguments positionally; use keyword arguments.
    RUBY
  end

  it "marks three literal booleans" do
    expect_offense(<<~RUBY)
      foo(true, false, true)
          ^^^^^^^^^^^^^^^^^ Call passes 3 literal boolean arguments positionally; use keyword arguments.
    RUBY
  end

  it "marks a safe navigation call" do
    expect_offense(<<~RUBY)
      obj&.save(true, true)
                ^^^^^^^^^^ Call passes 2 literal boolean arguments positionally; use keyword arguments.
    RUBY
  end

  it "gives no offence to a single boolean" do
    expect_no_offenses("run(true)\n")
    expect_no_offenses("run(flag, true)\n")
  end

  it "gives no offence to keyword booleans" do
    expect_no_offenses("run(a: true, b: false)\n")
  end

  it "gives no offence to a call without arguments" do
    expect_no_offenses("run\n")
  end

  context "with MinBooleans 3" do
    let(:cop_config) { { "MinBooleans" => 3 } }

    it "gives no offence to two booleans" do
      expect_no_offenses("run(true, false)\n")
    end
  end

  context "with MinBooleans 0" do
    let(:cop_config) { { "MinBooleans" => 0 } }

    it "never crashes on a call without booleans" do
      expect_no_offenses("run(1, 2)\n")
    end
  end
end
