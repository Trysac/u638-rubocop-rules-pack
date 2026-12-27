# frozen_string_literal: true

module RuboCop
  module Cop
    module RulesPack
      # Flags a broad rescue whose body is empty or only nil.
      #
      # @example
      #   # bad
      #   rescue StandardError
      #   # good
      #   rescue StandardError => e
      #     logger.error(e.message)
      class SwallowedError < Base
        # Message of the offense.
        MSG = "Rescued error is swallowed; re-raise, log or use the exception."
        # Classes that count as broad when none are configured.
        DEFAULT_BROAD = %w[StandardError Exception].freeze

        # @param node [RuboCop::AST::Node] a rescue clause
        def on_resbody(node)
          return unless broad?(node) && swallowed?(node.body)

          add_offense(header_range(node))
        end

        private

        def broad?(node)
          classes = node.exceptions
          return true if classes.empty?

          names = broad_names
          classes.any? { |klass| klass.const_type? && names.include?(klass.source.delete_prefix("::")) }
        end

        def broad_names
          configured = Array(cop_config["BroadClasses"]).map(&:to_s)
          configured.empty? ? DEFAULT_BROAD : configured
        end

        def swallowed?(body)
          return true if body.nil?
          return body.nil_type? unless body.begin_type?

          body.children.all?(&:nil_type?)
        end

        def header_range(node)
          keyword = node.loc.keyword
          parts = [node.exceptions.last, node.exception_variable].compact
          return keyword if parts.empty?

          keyword.join(parts.map(&:source_range).max_by(&:end_pos))
        end
      end
    end
  end
end
