# Architecture

`rubocop-rules-pack` is a RuboCop plugin built on LintRoller. It uses only the Ruby standard library at runtime, plus `rubocop` and `lint_roller` as declared dependencies.

- `lib/rubocop/rules/pack.rb` is the entry point. RuboCop and Bundler load it from `rubocop-rules-pack` by converting the dashes to folders.
- The gem metadata key `default_lint_roller_plugin` names the plugin class, so `plugins: rubocop-rules-pack` needs no other setting.
- `RuboCop::RulesPack::Plugin` returns `lib/config/default.yml` as the default configuration. Each cop has its section there.
- The cops live in `RuboCop::Cop::RulesPack`. `LoopHelper` finds the loop block that contains a node and stops at method boundaries.
- `Trysac::RubocopRulesPack` holds the framework-free helpers: `Text.to_posix`, `PathMatcher.matches?` (whole path segments, size limited) and the typed errors, which derive from `Error` and carry a stable `code`.

## Decisions

Cops report only what the syntax proves; there is no type analysis. The only autocorrection is `SortFirst`, because it has a single correct answer. Corrections that would change behaviour are not offered.
