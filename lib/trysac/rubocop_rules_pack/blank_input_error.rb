# frozen_string_literal: true

module Trysac
  module RubocopRulesPack
    # Raised when a path or folder setting is nil or blank.
    class BlankInputError < Error
      # Stable code of this error class.
      CODE = "blank_input"
      # Message used when none is given.
      DEFAULT_MESSAGE = "input is blank"
    end
  end
end
