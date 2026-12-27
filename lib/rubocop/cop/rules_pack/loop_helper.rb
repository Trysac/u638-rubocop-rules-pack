# frozen_string_literal: true

module RuboCop
  module Cop
    # Cops of the rules pack.
    module RulesPack
      # Finds the loop block that a node runs in.
      module LoopHelper
        # Block methods that count as loops when none are configured.
        DEFAULT_LOOP_METHODS = %i[
          each each_with_index each_with_object map collect flat_map select filter reject times each_pair
        ].freeze

        private

        def loop_methods
          configured = Array(cop_config["LoopMethods"]).map(&:to_sym)
          configured.empty? ? DEFAULT_LOOP_METHODS : configured
        end

        # Returns the loop block whose body contains the node, stopping at method boundaries.
        def enclosing_loop(node)
          child = node
          node.each_ancestor do |ancestor|
            return nil if ancestor.def_type? || ancestor.defs_type?
            return ancestor if loop_body?(ancestor, child)

            child = ancestor
          end
          nil
        end

        def loop_body?(ancestor, child)
          ancestor.any_block_type? && ancestor.body.equal?(child) &&
            loop_methods.include?(ancestor.send_node.method_name)
        end
      end
    end
  end
end
