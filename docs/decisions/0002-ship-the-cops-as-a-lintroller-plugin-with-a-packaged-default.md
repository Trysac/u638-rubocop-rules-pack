# Ship the cops as a LintRoller plugin with a packaged default configuration

Status: accepted (generated, pending human review)

## Context

The pack needs architecture and performance cops that RuboCop lacks, configurable per project, loaded with `plugins: rubocop-rules-pack`, and with corrections only where there is one correct answer.

## Decision

Implement each rule as a RuboCop::Cop::Base subclass in RuboCop::Cop::RulesPack, register them through a LintRoller plugin that returns lib/config/default.yml, use syntax-only detection, scope rules to folders by comparing whole path segments, and autocorrect only sort.first/last to min/max.

## Consequences

Projects enable the pack with one line and tune it in .rubocop.yml. Detection is heuristic (local variables and constants only), which avoids type analysis but misses indirect cases. DirectClock is off by default to avoid flagging whole projects. The default.yml must be added to the gem file list by a human maintainer before publication.
