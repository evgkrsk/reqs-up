# Command-Line Options and Exit Behavior

## REMOVED Requirements

### Requirement: Option error exit codes

## ADDED Requirements

### Requirement: Option error exit codes and version-mode flag conflicts
The CLI SHALL exit 1 on an unknown option, exit 2 on an option missing its argument, and exit 1 when both version-mode flags are given, logging the error to stderr. Repeating the same version-mode flag SHALL count as one flag and SHALL NOT be an error. When both `-m`/`--minor` and `-p`/`--patch` are given, the conflict SHALL be reported even when `--help` or `--version` appears later on the command line.

#### Scenario: Unknown option exits 1
- **WHEN** the user passes an unrecognized option such as `--invalid-option`
- **THEN** the CLI logs `<flag> is not a valid option.` followed by the parser usage to stderr and exits with code 1

#### Scenario: Missing option argument exits 2
- **WHEN** the user passes `--file` with no value
- **THEN** the CLI logs `<flag> is missing something.` followed by the parser usage to stderr and exits with code 2

#### Scenario: Both version-mode flags exit 1
- **WHEN** the user passes both version-mode flags in either order (`-m -p` or `-p -m`)
- **THEN** the CLI logs `--minor and --patch are mutually exclusive` to stderr and exits with code 1

#### Scenario: Repeated same version-mode flag is accepted
- **WHEN** the user passes the same version-mode flag more than once (`-m -m`, `--minor --minor`, `-m --minor`, `-p -p`, `--patch --patch`, or `-p --patch`) with `--dry-run` and an existing source file
- **THEN** the CLI treats the repeated flag as one mode, does not log the mutual-exclusion error, and exits with code 0

#### Scenario: Conflict after a repeated flag exits 1
- **WHEN** the user passes a repeated version-mode flag together with the opposite flag (`-m -p -m` or `-m -m -p`)
- **THEN** the CLI logs `--minor and --patch are mutually exclusive` to stderr and exits with code 1

#### Scenario: Conflicting flags exit before help is processed
- **WHEN** the user passes conflicting version-mode flags before `--help`, as in `-m -p --help`
- **THEN** the CLI logs `--minor and --patch are mutually exclusive` to stderr and exits with code 1 instead of printing help

#### Scenario: Conflicting flags exit before version is processed
- **WHEN** the user passes conflicting version-mode flags before `--version`, as in `-m -p -v`
- **THEN** the CLI logs `--minor and --patch are mutually exclusive` to stderr and exits with code 1 instead of printing the version

#### Scenario: Repeated same version-mode flag does not block help or version
- **WHEN** the user passes `-m -m --help` or `-p -p -v`
- **THEN** the CLI prints help and exits 0 for `--help`, and prints the current version from `shard.yml` and exits 0 for `--version`
