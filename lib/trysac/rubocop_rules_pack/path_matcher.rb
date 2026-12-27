# frozen_string_literal: true

module Trysac
  module RubocopRulesPack
    # Decides whether a file lives under a folder, comparing whole path segments.
    module PathMatcher
      # @param file [String, nil] the file path; nil never matches
      # @param folder [String] the folder, for example "app/domain"
      # @return [Boolean] true when the folder segments appear in the directory part of the file path
      # @raise [BlankInputError] when the file or folder is blank
      # @raise [InputTooLargeError] when the file or folder is too long
      def self.matches?(file, folder)
        return false if file.nil?

        path = Text.to_posix(file).delete_prefix("./")
        dir = Text.to_posix(folder).delete_prefix("./")
        dir = dir.chomp("/") while dir.end_with?("/")
        raise BlankInputError if dir.empty?

        path.start_with?("#{dir}/") || path.include?("/#{dir}/")
      end
    end
  end
end
