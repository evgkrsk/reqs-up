# Tasks

## 1. Accept repeated version-mode flags and cover them with offline CLI specs

- [x] 1.1 In `src/main.cr`, change the `-m`/`--minor` guard (line 22) to `if version_mode == ReqsUp::Versions::Patch` and the `-p`/`--patch` guard (line 29) to `if version_mode == ReqsUp::Versions::Minor`; keep the error message, exit codes, and help text unchanged. Verify: `shards build` exits 0.
- [x] 1.2 In `spec/main_spec.cr`, add offline examples that run `crystal run src/main.cr -- ... 2>&1` against `spec/fixtures/requirements_empty.yml` (with `--dry-run`):
  - repeated same flag accepted, exit 0 with no `mutually exclusive` log: `-m -m`, `--minor --minor`, `-m --minor`, `-p -p`, `--patch --patch`, `-p --patch`;
  - conflict after a repeated flag, exit 1 with `mutually exclusive`: `-m -p -m`, `-m -m -p`;
  - conflict ordering, without a source file: `-m -p --help` and `-m -p -v` exit 1 with `mutually exclusive`, `-m -m --help` exits 0 with `Usage:`, `-p -p -v` exits 0 with the current version from `shard.yml`.
  Verify: `crystal spec spec/main_spec.cr:<new example lines>` passes offline.
- [x] 1.3 In `spec/main_spec.cr`, the existing mutual-exclusion example (lines 102-108) asserts `$?.exit_code.should eq(1)` in addition to `mutually exclusive`, keeping `-m -p --file spec/fixtures/requirements.yml` as its input. Verify: `crystal spec spec/main_spec.cr:<line>` passes offline (`-m -p` exits in the option handler before the source file is opened, `src/main.cr:17-58`).
- [x] 1.4 Add a `-p -m` case to the conflict examples in `spec/main_spec.cr` expecting exit 1 and `mutually exclusive` against `spec/fixtures/requirements_empty.yml`. Verify: `crystal spec spec/main_spec.cr:<new example line>` passes offline.
- [x] 1.5 Run the targeted offline examples: `crystal spec spec/main_spec.cr:<lines from 1.2 and 1.4>` passes with zero failures.

## 2. Remove the known-deviation note from the main cli-options spec

- [x] 2.1 Delete the `Known deviation ...` paragraph at `openspec/specs/cli-options/spec.md:7` so the main spec no longer documents the old repeated-flag error. Verify: `grep -n "Known deviation" openspec/specs/cli-options/spec.md` returns no matches and `openspec validate --all` reports VALID.

## 3. Verification gates

- [x] 3.1 Run `crystal spec --order=random --error-on-warnings`; all examples pass (existing CLI examples at `spec/main_spec.cr:24-41,43-59` and `spec/reqs-up_spec.cr:226-260,372-383` need network access to GitHub).
- [x] 3.2 Run `crystal tool format --check` and `./bin/ameba src spec` (or `crystal bin/ameba.cr`); both exit 0 with no offenses.
- [x] 3.3 Run `openspec validate fix-repeated-version-mode-flags` and `openspec validate --all`; both report VALID.

## Scenario verification

| Scenario | Method | Expected evidence |
|---|---|---|
| Unknown option exits 1 | test | Task 3.1: existing `spec/main_spec.cr:70-77` example passes: exit 1 and `is not a valid option` in output |
| Missing option argument exits 2 | test | Task 3.1: existing `spec/main_spec.cr:79-86` example passes: exit 2 and `is missing something` in output |
| Both version-mode flags exit 1 | test | Existing `-m -p` example strengthened in task 1.3 and new `-p -m` example in task 1.4 pass: exit 1 and `mutually exclusive` in output |
| Repeated same version-mode flag is accepted | test | New `-m -m`, `--minor --minor`, `-m --minor`, `-p -p`, `--patch --patch`, `-p --patch` examples pass: exit 0, stderr has no `mutually exclusive`, stdout is `--- []\n...\n` |
| Conflict after a repeated flag exits 1 | test | New `-m -p -m` and `-m -m -p` examples pass: exit 1 and `mutually exclusive` in output |
| Conflicting flags exit before help is processed | test | New `-m -p --help` example passes: exit 1 and `mutually exclusive` in output |
| Conflicting flags exit before version is processed | test | New `-m -p -v` example passes: exit 1, `mutually exclusive` in output, no version printed |
| Repeated same version-mode flag does not block help or version | test | New `-m -m --help` (exit 0, `Usage:`) and `-p -p -v` (exit 0, current version from `shard.yml`) examples pass |
