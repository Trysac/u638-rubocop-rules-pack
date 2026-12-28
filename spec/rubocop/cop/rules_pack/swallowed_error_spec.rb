# frozen_string_literal: true

require "spec_helper"

RSpec.describe RuboCop::Cop::RulesPack::SwallowedError do
  include_context "with a rules pack cop"

  it "marks rescue StandardError with an empty body" do
    expect_offense(<<~RUBY)
      begin
        work
      rescue StandardError
      ^^^^^^^^^^^^^^^^^^^^ Rescued error is swallowed; re-raise, log or use the exception.
      end
    RUBY
  end

  it "marks rescue => e with a nil body" do
    expect_offense(<<~RUBY)
      begin
        work
      rescue => e
      ^^^^^^^^^^^ Rescued error is swallowed; re-raise, log or use the exception.
        nil
      end
    RUBY
  end

  it "marks rescue Exception with an empty body" do
    expect_offense(<<~RUBY)
      begin
        work
      rescue Exception
      ^^^^^^^^^^^^^^^^ Rescued error is swallowed; re-raise, log or use the exception.
      end
    RUBY
  end

  it "marks a rescue whose body is only nil statements" do
    expect_offense(<<~RUBY)
      begin
        work
      rescue
      ^^^^^^ Rescued error is swallowed; re-raise, log or use the exception.
        nil
        nil
      end
    RUBY
  end

  it "gives no offence when the body raises" do
    expect_no_offenses(<<~RUBY)
      begin
        work
      rescue StandardError => e
        raise
      end
    RUBY
  end

  it "gives no offence when the body logs" do
    expect_no_offenses(<<~RUBY)
      begin
        work
      rescue StandardError
        logger.error("failed")
      end
    RUBY
  end

  it "gives no offence when the body uses the exception" do
    expect_no_offenses(<<~RUBY)
      begin
        work
      rescue => e
        handle(e)
      end
    RUBY
  end

  it "gives no offence to a specific class" do
    expect_no_offenses(<<~RUBY)
      begin
        work
      rescue ArgumentError
      end
    RUBY
  end
end
