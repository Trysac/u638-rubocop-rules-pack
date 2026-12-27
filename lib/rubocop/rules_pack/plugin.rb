# frozen_string_literal: true

require "trysac/rubocop_rules_pack/version"

module RuboCop
  # Namespace of the plugin.
  module RulesPack
    # LintRoller plugin that registers the default configuration of the pack.
    class Plugin < LintRoller::Plugin
      # @return [LintRoller::About] the description of the plugin
      def about
        LintRoller::About.new(
          name: "rubocop-rules-pack",
          version: Trysac::RubocopRulesPack::VERSION,
          homepage: "https://github.com/Trysac/u638-rubocop-rules-pack",
          description: "RuboCop cops for architecture and performance rules."
        )
      end

      # @param context [#engine] the LintRoller context
      # @return [Boolean] true for the RuboCop engine only
      def supported?(context)
        context.engine == :rubocop
      end

      # @param _context [#engine] the LintRoller context
      # @return [LintRoller::Rules] the rules, a path to config/default.yml
      def rules(_context)
        LintRoller::Rules.new(
          type: :path,
          config_format: :rubocop,
          value: Pathname.new(__dir__).join("../../config/default.yml")
        )
      end
    end
  end
end
