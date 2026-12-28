# frozen_string_literal: true

# RuboCop's own namespace, reopened to add the cops of this gem.
module RuboCop
  # The namespace where RuboCop looks for cops.
  module Cop
    module RulesPack
      # Flags include? on a local array variable inside a loop; a Set answers in constant time.
      #
      # @example
      #   # bad
      #   ids = [1, 2]
      #   items.each { |x| ids.include?(x) }
      #   # good
      #   ids = [1, 2].to_set
      class ArrayIncludeInLoop < Base
        include LoopHelper

        # Message of the offense.
        MSG = "`%<name>s.include?` scans the array on every iteration; build a Set once with `%<name>s.to_set`."

        # @param node [RuboCop::AST::Node] a method call
        def on_send(node)
          return unless node.method?(:include?) && node.arguments.one? && node.receiver&.lvar_type?
          return unless enclosing_loop(node)

          name = node.receiver.children.first
          return unless array_variable?(node, name)

          add_offense(node, message: format(MSG, name: name))
        end

        private

        def array_variable?(node, name)
          scope = node.each_ancestor(:def, :defs).first || processed_source.ast
          assignments = scope.each_node(:lvasgn).select { |assignment| assignment.name == name }
          !assignments.empty? && assignments.all? { |assignment| array_value?(assignment.expression) }
        end

        def array_value?(value)
          return false if value.nil?

          value.array_type? || (value.call_type? && value.method?(:to_a))
        end
      end
    end
  end
end
