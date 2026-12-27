# frozen_string_literal: true

module Trysac
  module RubocopRulesPack
    # Base error of the library; every error has a stable machine-readable code.
    class Error < ArgumentError
      # Stable code of this error class.
      CODE = "rules_pack_error"
      # Message used when none is given.
      DEFAULT_MESSAGE = "rubocop-rules-pack error"

      # @param message [String] a short message, cut to 200 characters
      def initialize(message = self.class::DEFAULT_MESSAGE)
        super(message.to_s[0, 200])
      end

      # @return [String] the stable machine-readable code
      def code
        self.class::CODE
      end
    end
  end
end
