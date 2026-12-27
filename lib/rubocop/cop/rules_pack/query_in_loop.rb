# frozen_string_literal: true

module RuboCop
  module Cop
    module RulesPack
      # Flags a model query such as User.find(id) inside a loop.
      #
      # @example
      #   # bad
      #   ids.each { |id| User.find(id) }
      #   # good
      #   User.where(id: ids).each { |user| user }
      class QueryInLoop < Base
        include LoopHelper

        # Message of the offense.
        MSG = "`%<call>s` queries once per `%<loop_name>s` iteration; load the records before the loop."
        # Query methods checked when none are configured.
        DEFAULT_QUERY_METHODS = %i[find find_by find_by! where exists? count pluck].freeze

        # @param node [RuboCop::AST::Node] a method call
        def on_send(node)
          return unless node.receiver&.const_type? && query_methods.include?(node.method_name)
          return if block_given_to?(node)

          loop_node = enclosing_loop(node)
          return unless loop_node

          call = "#{node.receiver.source}.#{node.method_name}"
          add_offense(node, message: format(MSG, call: call, loop_name: loop_node.send_node.method_name))
        end

        private

        def query_methods
          configured = Array(cop_config["QueryMethods"]).map(&:to_sym)
          configured.empty? ? DEFAULT_QUERY_METHODS : configured
        end

        def block_given_to?(node)
          parent = node.parent
          parent&.any_block_type? && parent.send_node.equal?(node)
        end
      end
    end
  end
end
