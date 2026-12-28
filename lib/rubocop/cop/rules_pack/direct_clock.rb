# frozen_string_literal: true

module RuboCop
  module Cop
    module RulesPack
      # Flags Time.now, Date.today and DateTime.now in the configured folders, so clocks can be injected.
      #
      # @example Folders: [app/services]
      #   # bad
      #   x = Time.now
      #   # good
      #   x = Time.at(0)
      class DirectClock < Base
        # Message of the offense.
        MSG = "Do not call `%<call>s` directly; inject a clock."
        # Constant names and the method that reads the clock.
        CALLS = { Time: :now, DateTime: :now, Date: :today }.freeze

        # @!method clock_call(node)
        #   Matches a call without arguments on a constant.
        #   @param node [RuboCop::AST::Node] a method call
        #   @return [Array(Symbol, Symbol), nil] the constant and the method names
        def_node_matcher :clock_call, "(send (const {nil? cbase} $_) $_)"

        # Decides whether the inspected file is in a configured folder.
        def on_new_investigation
          super
          folders = Array(cop_config["Folders"]).map(&:to_s).reject { |folder| folder.strip.empty? }
          file = processed_source.file_path
          @active = folders.empty? || folders.any? { |folder| Trysac::RubocopRulesPack::PathMatcher.matches?(file, folder) }
        end

        # @param node [RuboCop::AST::Node] a method call
        def on_send(node)
          return unless @active

          const_name, method_name = clock_call(node)
          return unless const_name && CALLS[const_name] == method_name

          add_offense(node, message: format(MSG, call: "#{const_name}.#{method_name}"))
        end
      end
    end
  end
end
