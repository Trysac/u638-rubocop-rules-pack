# frozen_string_literal: true

require "spec_helper"

RSpec.describe RuboCop::Cop::RulesPack::LayerDependency do
  include_context "with a rules pack cop"

  let(:cop_config) { { "Rules" => [{ "Path" => "app/domain", "Forbidden" => ["ActiveRecord"] }] } }

  it "marks ActiveRecord::Base in app/domain" do
    expect_offense(<<~RUBY, "app/domain/order.rb")
      x = ActiveRecord::Base
          ^^^^^^^^^^^^^^^^^^ `ActiveRecord::Base` must not be used in `app/domain`.
    RUBY
  end

  it "marks a nested constant used as a receiver" do
    expect_offense(<<~RUBY, "app/domain/order.rb")
      x = ActiveRecord::Migration[7.0]
          ^^^^^^^^^^^^^^^^^^^^^^^ `ActiveRecord::Migration` must not be used in `app/domain`.
    RUBY
  end

  it "marks the bare constant in an absolute path" do
    expect_offense(<<~RUBY, "/srv/app/domain/order.rb")
      x = ActiveRecord
          ^^^^^^^^^^^^ `ActiveRecord` must not be used in `app/domain`.
    RUBY
  end

  it "marks a constant with a leading double colon" do
    expect_offense(<<~RUBY, "app/domain/order.rb")
      x = ::ActiveRecord::Base
          ^^^^^^^^^^^^^^^^^^^^ `ActiveRecord::Base` must not be used in `app/domain`.
    RUBY
  end

  it "gives no offence in app/models" do
    expect_no_offenses("x = ActiveRecord::Base\n", "app/models/order.rb")
  end

  it "gives no offence to neighbours of the forbidden name" do
    expect_no_offenses("x = ActiveRecordish\n", "app/domain/order.rb")
    expect_no_offenses("x = Foo::ActiveRecord\n", "app/domain/order.rb")
    expect_no_offenses("x = Order::Base\n", "app/domain/order.rb")
  end

  it "gives no offence in a folder that only ends like the configured one" do
    expect_no_offenses("x = ActiveRecord::Base\n", "myapp/domain/order.rb")
  end

  it "gives no offence without a file name" do
    expect_no_offenses("x = ActiveRecord::Base\n")
  end

  context "without rules" do
    let(:cop_config) { {} }

    it "gives no offence" do
      expect_no_offenses("x = ActiveRecord::Base\n", "app/domain/order.rb")
    end
  end

  context "with a blank path rule" do
    let(:cop_config) { { "Rules" => [{ "Path" => " ", "Forbidden" => ["ActiveRecord"] }] } }

    it "ignores the rule" do
      expect_no_offenses("x = ActiveRecord::Base\n", "app/domain/order.rb")
    end
  end
end
