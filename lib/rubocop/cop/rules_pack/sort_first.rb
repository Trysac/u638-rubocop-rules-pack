# frozen_string_literal: true

module RuboCop
  module Cop
    module RulesPack
      # Replaces list.sort.first with list.min and list.sort.last with list.max.
      #
      # @example
      #   # bad
      #   list.sort.first
      #   # good
      #   list.min
      class SortFirst < Base
        extend AutoCorrector

        # Message of the offense.
        MSG = "Use `%<replacement>s` instead of `sort.%<pick>s`."

        # @!method sort_then_pick(node)
        #   Matches `sort` followed by `first` or `last` without arguments.
        #   @param node [RuboCop::AST::Node] a method call
        #   @return [Symbol, nil] `:first` or `:last`
        def_node_matcher :sort_then_pick, "(send (send _ :sort) ${:first :last})"

        # @param node [RuboCop::AST::Node] a method call
        def on_send(node)
          pick = sort_then_pick(node)
          return unless pick

          replacement = pick == :first ? "min" : "max"
          add_offense(node, message: format(MSG, replacement: replacement, pick: pick)) do |corrector|
            corrector.replace(node.receiver.loc.selector.join(node.loc.selector), replacement)
          end
        end
      end
    end
  end
end
