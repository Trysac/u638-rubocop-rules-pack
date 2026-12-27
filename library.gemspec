# frozen_string_literal: true

# Factory-owned file: agents must not edit it. The gem's runtime dependencies are added by
# `ruby scripts/add_dependency.rb`; its version lives in the file read below (the release manager).
#
# The version is read from the file, not required: Bundler evaluates this gemspec before SimpleCov starts, and a
# required version.rb would count as uncovered. The optional carriage return keeps the match on a CRLF checkout.
Gem::Specification.new do |spec|
  spec.name = "rubocop-rules-pack"
  version_file = File.join(__dir__, "lib/trysac/rubocop_rules_pack/version.rb")
  spec.version = File.read(version_file)[/^\s*VERSION = "([^"]+)"\r?$/, 1]
  spec.authors = ["Miguel Gomez"]
  spec.summary = <<~SUMMARY.split.join(" ")
    RuboCop cops for architecture and performance: forbidden constants per folder, rescued errors,
    repeated queries and slow array use
  SUMMARY
  # `gem build --strict` (the lint gate) warns when the description repeats the summary.
  spec.description = "#{spec.summary} A Ruby library built by the Trysac software factory."
  spec.homepage = "https://github.com/Trysac/u638-rubocop-rules-pack"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 4.0"

  spec.metadata["source_code_uri"] = "https://github.com/Trysac/u638-rubocop-rules-pack"
  spec.metadata["changelog_uri"] = "https://github.com/Trysac/u638-rubocop-rules-pack/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"
  # RuboCop finds the class of `plugins: rubocop-rules-pack` through the gem of that name and this key.
  spec.metadata["default_lint_roller_plugin"] = "RuboCop::RulesPack::Plugin"

  spec.files = Dir["lib/**/*.rb", "lib/config/default.yml", "CHANGELOG.md", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "rubocop", ">=1.80", "<2"

  spec.add_dependency "lint_roller", ">=1.1", "<2"
end
