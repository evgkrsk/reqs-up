# Proposal

## Why

The baseline spec `openspec/specs/cli-options/spec.md` records a known deviation: repeating the same version-mode flag (`-m -m`, `-p -p`) fails with the mutual-exclusion error even though it names only one mode. Users who repeat a flag by accident get an error that describes a conflict that does not exist. Fixing this now removes the deviation before the baseline spec is archived, so the delta and the main spec agree on one behavior.

## What Changes

- Treat repeated occurrences of the same version-mode flag as one flag: `-m -m`, `--minor --minor`, `-m --minor`, `-p -p`, `--patch --patch`, `-p --patch` exit 0 instead of failing.
- Keep conflicting combinations fatal: `-m -p`, `-p -m`, `-m -p -m`, `-m -m -p` log `--minor and --patch are mutually exclusive` and exit 1.
- Resolve the conflict in the option handler as today, so `-m -p --help` and `-m -p -v` exit 1, while `-m -m --help` prints help and exits 0 and `-p -p -v` prints the current version from `shard.yml` and exits 0.
- Add offline CLI specs in `spec/main_spec.cr` that cover these combinations against `spec/fixtures/requirements_empty.yml`.
- Remove the known-deviation paragraph from `openspec/specs/cli-options/spec.md:7`.
- In the delta spec, replace the requirement `Option error exit codes` with `Option error exit codes and version-mode flag conflicts` (via `## REMOVED Requirements` + `## ADDED Requirements`) so the new repeated-flag scenarios replace the old failing scenario.

## Capabilities

### Modified Capabilities

- `cli-options`: option error exit codes and version-mode flag conflict handling change; repeated same-mode flags become accepted while conflicting flags stay an error.

## Impact

- `src/main.cr`: the two guards at lines 22 and 29 compare against the opposite mode instead of `Latest`.
- `spec/main_spec.cr`: new offline CLI examples; the existing mutual-exclusion example keeps its behavior and gains an exit-code assertion.
- `openspec/specs/cli-options/spec.md`: the known-deviation paragraph at line 7 is removed during apply.
- No new dependencies; option help text, error message text, and exit codes (1 for conflict/unknown option, 2 for missing argument, 3 for missing file) are unchanged.

## Risk review

- **Non-functional behavior**: Out of scope. The change only alters a flag guard; startup time, file I/O, and output formats are untouched.
- **Security and privacy**: Out of scope. No new input handling, no file access, no logging of user data.
- **Compatibility and migration**: Applicable. Constraint: the deliberate behavior change is that duplicate version-mode flags exit 0 instead of 1, while every other option error keeps its existing exit code and message; no migration is required because existing valid invocations are unaffected. Acceptance scenario: `Repeated same version-mode flag is accepted` (`-m -m` and `-p -p` exit 0) and `Both version-mode flags exit 1` (`-m -p`, `-p -m`, `-m -p -m`, `-m -m -p` exit 1 with the unchanged message).
- **Concurrency**: Out of scope. The CLI is a single-process, single-threaded option parser; no shared state is introduced.
- **Observability**: Out of scope. No new logs or metrics; the existing error log line is unchanged.
- **Accessibility**: Out of scope. No UI, output format of help text, or interaction surface changes.

ASSUMPTION: Tests can assert version-mode behavior offline using `spec/fixtures/requirements_empty.yml` — tested `crystal run src/main.cr -- --dry-run --file spec/fixtures/requirements_empty.yml → exit=0 stdout="--- []|...|" stderr=""`.
