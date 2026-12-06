# cdx build/test gates.
#
# CI invokes these exact targets, so the local gate and the CI gate are the same
# by construction. Keep them in sync with .github/workflows/ci.yml.

.PHONY: build fmt-check lint audit test check

build:
	cargo build --locked --all-targets

# Formatting only: no compile, no network. Runs FIRST so a rustfmt break is named
# before clippy can fail for an unrelated reason.
fmt-check:
	cargo fmt --all -- --check

lint:
	cargo clippy --locked --all-targets -- -D warnings

# Dependency advisories. Needs the network (the advisory database), so it is its own
# command and its own non-required CI job, never mixed into lint/format.
audit:
	# Vulnerabilities deny (exit 1). Unmaintained/yanked advisories stay informational:
	# they have no fix to apply, and a gate that cannot be satisfied blocks forever.
	cargo audit

test:
	cargo test --locked

check: fmt-check build lint audit test
