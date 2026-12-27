# frozen_string_literal: true

module Trysac
  module RubocopRulesPack
    # Path text helpers shared by the cops.
    module Text
      # Longest accepted path text, in characters.
      MAX_LENGTH = 4096
      # The backslash character, written without an escape sequence.
      BACKSLASH = 92.chr

      # Trims a path and turns Windows separators into slashes.
      #
      # @param input [String, nil] the path text
      # @return [String] the POSIX style path
      # @raise [BlankInputError] when the text is nil or blank
      # @raise [InputTooLargeError] when the text is longer than MAX_LENGTH
      def self.to_posix(input)
        text = input.to_s
        raise InputTooLargeError if text.length > MAX_LENGTH

        trimmed = text.strip
        raise BlankInputError if trimmed.empty?

        trimmed.tr(BACKSLASH, "/")
      end
    end
  end
end
