# frozen_string_literal: true

module RuboCop
  module Cop
    module RulesPack
      # Flags calls with several literal true or false positional arguments.
      #
      # @example
      #   # bad
      #   run(true, false)
      #   # good
      #   run(verbose: true, dry: false)
      class LongParameterBoolean < Base
        # Message of the offense.
        MSG = "Call passes %<count>d literal boolean arguments positionally; use keyword arguments."

        # @param node [RuboCop::AST::Node] a method call
        def on_send(node)
          count = node.arguments.count { |argument| argument.true_type? || argument.false_type? }
          return if count < minimum

          range = node.first_argument.source_range.join(node.last_argument.source_range)
          add_offense(range, message: format(MSG, count: count))
        end
        alias on_csend on_send

        private

        def minimum
          [cop_config.fetch("MinBooleans", 2).to_i, 1].max
        end
      end
    end
  end
end
