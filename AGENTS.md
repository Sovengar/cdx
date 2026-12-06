# cdx-rs — Agent Instructions

## Build & Deploy

After making source changes, you MUST build the release binary and copy it to `~/.local/bin/` so the user can test it.

The `cdx` shell command calls `~/.local/bin/cdx`. Source changes alone won't be visible until the binary is deployed there.

```bash
cargo build --release
cp target/release/cdx ~/.local/bin/cdx
```

If the copy fails with **"file in use"**, the user has `cdx` open — ask them to close it first (Ctrl+C / Ctrl+Q), then retry.

## New feature → docs/FEATURES.md + skill

Any **new feature** — and any user-visible change to an existing one — must be
documented in `docs/FEATURES.md` **in the same change**: add or update its entry with
what it does and how it is triggered (key, flag or command). A feature that is
not in `docs/FEATURES.md` does not exist for the next reader. Keep it a concise
inventory, not a tutorial: the details live in `README.md`.

The same change must also update the global skill
**`~/.agents/skills/cdx/SKILL.md`** — trigger, commands/flags, keybindings and
config keys that changed. The skill is the runtime contract agents load before
working on cdx; a feature absent from it does not exist for them.

## CI and branch protection

CI lives in `.github/workflows/ci.yml` and runs on **every PR** and **every push
to `master`** (no `paths` filters: a skipped workflow leaves the required checks
pending forever and deadlocks every PR). Four jobs:

- **`Build`**: `make build` → `cargo build --locked --all-targets`.
- **`Lint`**: `make fmt-check` → `cargo fmt --all -- --check`, then `make lint` →
  `cargo clippy --locked --all-targets -- -D warnings` (warnings are errors).
  Formatting is its own step so a rustfmt break is named before clippy can fail for an
  unrelated reason.
- **`Vuln`**: `make audit` → `cargo audit --deny warnings`. **Not a required check**: it
  needs the advisory database over the network.
- **`Test`**: `make test` → `cargo test --locked`.

The commands live in the root `Makefile`, and CI invokes those same targets, so
the local gate (`make check` = fmt-check → build → lint → audit → test, so
`make audit` needs `cargo install cargo-audit --locked` once) and the CI gate are identical
by construction.

`--locked` is intentional: a `Cargo.lock` that drifts from `Cargo.toml` fails
loudly instead of silently re-resolving dependencies.

Rules for the `master` branch (ruleset **`protect-master`**, reproducible with
`scripts/setup-repo-protection.sh`):

- Merge **only via PR**, with the three checks green; force-push and deletion of
  `master` are blocked.
- There is an **admin bypass** and it is **deliberate**: an admin *could* push
  directly, but the working intent is always the PR path. No non-admin actor can.
- `delete_branch_on_merge=true`: GitHub deletes the remote branch on merge.

Re-apply protection with `scripts/setup-repo-protection.sh` (idempotent; supports
`--dry-run`). It derives the default branch from the repo, so it is not tied to
`main`.
