# rubocop-rules-pack

RuboCop cops for architecture and performance: forbidden constants per folder, swallowed errors, repeated queries and slow array use.

## Install

The gem is not published to RubyGems yet. Install it from the repository:

```ruby
# Gemfile
gem "rubocop-rules-pack", git: "https://github.com/Trysac/u638-rubocop-rules-pack"
```

The gemspec packages only `lib/**/*.rb`, so `lib/config/default.yml` is not included in a built gem until the gemspec glob is widened.

## Usage

Enable the plugin and configure the cops in `.rubocop.yml`:

```yaml
# .rubocop.yml
plugins: rubocop-rules-pack

RulesPack/LayerDependency:
  Rules:
    - Path: app/domain
      Forbidden:
        - ActiveRecord

RulesPack/DirectClock:
  Enabled: true
  Folders:
    - app/services
```

| Cop | What it flags |
|---|---|
| `RulesPack/LayerDependency` | A constant that a folder may not use. |
| `RulesPack/SwallowedError` | `rescue StandardError` (or bare, or `Exception`) with an empty or `nil` body. |
| `RulesPack/ArrayIncludeInLoop` | `ids.include?(x)` in a loop when `ids` is a local array; suggests `to_set`. |
| `RulesPack/QueryInLoop` | `User.find(id)` or `User.where(...)` inside a loop. |
| `RulesPack/DirectClock` | `Time.now`, `Date.today`, `DateTime.now` in configured folders. Disabled by default. |
| `RulesPack/SortFirst` | `list.sort.first` and `list.sort.last`; autocorrected to `min` and `max`. |
| `RulesPack/LongParameterBoolean` | Two or more literal `true`/`false` positional arguments. |

From Ruby:

```ruby
require "rubocop/rules/pack"

puts RuboCop::Cop::RulesPack::SortFirst.cop_name
puts Trysac::RubocopRulesPack::PathMatcher.matches?("app/domain/order.rb", "app/domain")
```

## Public API

- `RuboCop::Cop::RulesPack::*`: the seven cops listed above.
- `RuboCop::RulesPack::Plugin`: returns `lib/config/default.yml` as the default configuration, loaded through LintRoller.
- `Trysac::RubocopRulesPack::Text.to_posix`: converts a path to POSIX form.
- `Trysac::RubocopRulesPack::PathMatcher.matches?(path, folder)`: true when the folder matches whole path segments. The input size is limited.
- Errors: invalid input raises typed errors that derive from `Trysac::RubocopRulesPack::Error`; each has a stable `code`.

## Limits

- Cops report only what the syntax proves. There is no type analysis.
- `RulesPack/DirectClock` with an empty `Folders` list applies to every file.
- `RulesPack/SwallowedError` flags only a bare `rescue`, `StandardError` and `Exception`. Empty rescues of specific classes are left to `Lint/SuppressedException`.
- `SortFirst` is the only cop with an autocorrection.

## How to verify

```sh
bundle install
bundle exec rspec
ruby scripts/check.rb
```

The specs include a run of real RuboCop in a separate process on a temporary fixture project. No conformance suite is used. The package is not uploaded to any registry.

## Security

See [docs/SECURITY.md](docs/SECURITY.md) for the threat model and the limits of the library.
