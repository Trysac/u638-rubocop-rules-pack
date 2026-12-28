# Security notes

## Threat model

`rubocop-rules-pack` is a pure library without I/O. It reads syntax trees that RuboCop passes to it and returns offences or corrections.

### Defended

- **Supply chain**: the gem uses the standard library only, plus `rubocop` and `lint_roller`. Every gem is pinned by the committed `Gemfile.lock`, installs are frozen, and bundler-audit and OSV-Scanner check the lock file in the gates. Dependabot updates run weekly and actions are pinned by commit SHA. Workflow permissions are minimal, and publishing requires MFA (`rubygems_mfa_required`).
- **Leaked secrets**: `gitleaks` runs in the local gates and in CI. `.env` files and RubyGems credentials are never committed.
- **Insecure code in the repository**: RuboCop's Security and Lint cops and the factory's Semgrep rules (`.semgrep/factory-rules.yml`) run in the gates. Findings are fixed in the code, not silenced.
- **Untrusted input**: invalid input raises explicit, documented typed errors. The library never deserializes data with `Marshal` and never builds a shell command from data.

### Not defended

- The cops work on syntax only. Constants reached through aliases, dynamic calls or `send` are not seen by `LayerDependency` or `QueryInLoop`.
- `DirectClock` with an empty `Folders` list checks every file.
- A cop that reports nothing is not evidence that the code is correct; the cops cover only the patterns they name.

## Publishing

Releases are git tags. Publishing to RubyGems requires an account with MFA, whose credentials are never stored in the repository. The package has not been uploaded to any registry.

To report a vulnerability, see [SECURITY.md](../SECURITY.md).
