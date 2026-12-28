# Testing

## Running

```sh
bundle exec rspec        # specs, property specs included
ruby scripts/check.rb    # every gate, as CI and the factory run it
```

## Policy

- Line coverage of `lib/` (measured by SimpleCov) must stay at or above 80 %. The gate fails below it, and `# :nocov:` or `# simplecov:disable` comments in `lib/` also fail it.
- Specs exercise the public API and assert observable effects: returned values, raised errors (`raise_error`) and their messages.
- Each cop has `expect_offense` and `expect_no_offenses` specs with exact message and column. Corrections are checked with `expect_correction`, and running a correction twice must give the same text.
- The RuboCop integration spec starts real RuboCop in a separate process with `Open3` on a fixture project and checks that `RulesPack/SortFirst` is reported.
- Property specs check invariants such as idempotence over inputs generated with a seeded `Random`, so every run checks the same cases.
- Each bug fix starts with a failing spec that reproduces it.
- Specs are deterministic: no network, no wall clock, no dependence on order (RSpec runs them in random order).

## Tiers

- Local tier (every gate run, coverage measured here): unit and property specs, plus conformance on small fixtures kept in the repository.
- CI tier: conformance that needs an external tool or a download. Such examples are tagged `:conformance`. The tests gate excludes the tag (`--tag ~conformance`) unless `scripts/check.rb` runs with `FABRICA_CI=1`. The CI `conformance` job sets `FABRICA_CI=1` and runs the full suite. The optional `ci/conformance-setup.sh` installs the tools in CI only, and verifies every download against a pinned SHA-256. Specs call `skip` with a clear message when their tool is missing.

## Layout

Specs live in `spec/`, mirroring `lib/` (`spec/trysac/rubocop_rules_pack/*_spec.rb`), and start with `require "spec_helper"`. Fixtures and golden files go in `spec/fixtures/` and are read with `File.join(__dir__, "fixtures", ...)` relative to the spec.
