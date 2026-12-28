# frozen_string_literal: true

module Trysac
  module RubocopRulesPack
    # Raised when a path or folder setting is longer than the accepted limit.
    class InputTooLargeError < Error
      # Stable code of this error class.
      CODE = "input_too_large"
      # Message used when none is given.
      DEFAULT_MESSAGE = "input is too large"
    end
  end
end
