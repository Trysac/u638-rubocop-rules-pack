# frozen_string_literal: true

module RuboCop
  module Cop
    module RulesPack
      # Flags constants that a folder is configured not to use.
      #
      # @example Rules: [{Path: app/domain, Forbidden: [ActiveRecord]}]
      #   # bad, in app/domain/order.rb
      #   x = ActiveRecord::Base
      class LayerDependency < Base
        # Message of the offense.
        MSG = "`%<name>s` must not be used in `%<path>s`."

        # Computes the rules that apply to the inspected file.
        def on_new_investigation
          super
          @matching_rules = Array(cop_config["Rules"]).select { |rule| applies?(rule) }
        end

        # @param node [RuboCop::AST::Node] a constant node
        def on_const(node)
          return if scope_of_constant?(node)

          name = node.source.delete_prefix("::")
          rule = @matching_rules.find { |candidate| forbidden?(name, candidate) }
          return unless rule

          add_offense(node, message: format(MSG, name: name, path: rule["Path"]))
        end

        private

        def applies?(rule)
          path = rule["Path"].to_s
          return false if path.strip.empty?

          Trysac::RubocopRulesPack::PathMatcher.matches?(processed_source.file_path, path)
        end

        def scope_of_constant?(node)
          parent = node.parent
          parent&.const_type? && parent.children.first.equal?(node)
        end

        def forbidden?(name, rule)
          Array(rule["Forbidden"]).any? do |entry|
            forbidden = entry.to_s.delete_prefix("::")
            !forbidden.empty? && (name == forbidden || name.start_with?("#{forbidden}::"))
          end
        end
      end
    end
  end
end
