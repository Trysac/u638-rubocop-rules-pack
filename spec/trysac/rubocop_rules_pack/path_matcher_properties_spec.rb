# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RubocopRulesPack::PathMatcher do
  let(:words) { %w[app domain models lib a ab] }

  def under_folder?(path, folder)
    directories = path.split("/")[0...-1]
    wanted = folder.split("/")
    directories.each_cons(wanted.size).any?(wanted)
  end

  it "agrees with a segment based oracle on generated paths" do
    random = Random.new(42)
    200.times do
      path = Array.new(random.rand(1..5)) { words[random.rand(words.size)] }.join("/")
      folder = Array.new(random.rand(1..2)) { words[random.rand(words.size)] }.join("/")
      expect(described_class.matches?(path, folder)).to eq(under_folder?(path, folder)), "#{path} vs #{folder}"
    end
  end
end
