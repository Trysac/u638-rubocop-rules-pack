# Project record

## Objective

RuboCop cops for architecture and performance. RuboCop checks style, but not that a domain class uses a persistence layer, or that a loop searches an array on every pass. This pack adds those rules through configuration, with clear messages and safe corrections where only one correct answer exists.

## Scope

- In scope: the public API documented in [README.md](../README.md), documented and tested.
- Out of scope: type analysis; cops that RuboCop already provides; corrections that change behaviour; anything that needs dependencies or I/O without an accepted ADR.

## Timeline

| Date | Event                                                 |
| ---- | ----------------------------------------------------- |
| 2026 | Repository created from the factory utility template. |

## Effort metrics

Measured values only; a value that has not been measured stays "pending measurement".

| Metric                  | Value               |
| ----------------------- | ------------------- |
| Tokens (input / output) | 272513 / 67012      |
| Hours (human)           | pending measurement |
| Cost (USD)              | 0.4445              |
