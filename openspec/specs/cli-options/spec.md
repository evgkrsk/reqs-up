# Command-Line Options and Exit Behavior

## Purpose

`reqs-up` is a single-command CLI (`src/main.cr`) that parses command-line options with Crystal's `OptionParser`, opens an Ansible requirements file, updates each requirement, and either prints the result to stdout (`--dry-run`) or rewrites the file in place. This capability covers option parsing, help/version output, exit codes, dry-run versus in-place behavior, and diagnostic logging to stderr.

## Requirements

### Requirement: Supported command-line options
The CLI SHALL accept `-n`/`--dry-run`, `-f FILE`/`--file=FILE`, `-m`/`--minor`, `-p`/`--patch`, `-h`/`--help`, and `-v`/`--version` options. `--file` SHALL default the source file to `requirements.yml` (`src/main.cr:11,19-42`).

#### Scenario: Long and short file option forms are accepted
- **WHEN** the user passes `-f PATH`, `-fPATH`, `--file=PATH`, or `--file PATH`
- **THEN** the CLI uses the given path as the source file instead of `requirements.yml`

#### Scenario: Help prints usage and exits 0
- **WHEN** the user passes `-h` or `--help`
- **THEN** the CLI prints the option parser banner and options to stdout and exits with code 0

#### Scenario: Version prints the shard version and exits 0
- **WHEN** the user passes `-v` or `--version`
- **THEN** the CLI prints the compile-time `VERSION` string (from `shards version`, the current version in `shard.yml`) to stdout and exits with code 0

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

### Requirement: Option exits happen before the source file is opened
The CLI SHALL finish parsing options before opening the source file. Help, version, option-error, and mutual-exclusion exits SHALL occur without opening the source file and SHALL NOT report a missing source file (they exit before `src/main.cr:53-58`).

#### Scenario: Help works without a requirements file
- **WHEN** the user runs `--help` or `--version` in a directory with no `requirements.yml`, or passes an invalid option
- **THEN** the CLI exits with the option-parsing outcome and never reports a missing file

### Requirement: Missing source file exits 3
When the source file does not exist (`File::NotFoundError`), the CLI SHALL log `<file> not found` to stderr and exit with code 3 (`src/main.cr:53-58`).

#### Scenario: Nonexistent file exits 3
- **WHEN** the user passes `--file` pointing at a file that does not exist
- **THEN** the CLI logs `<path> not found` to stderr and exits with code 3

### Requirement: Dry-run versus in-place output
After updating every requirement, the CLI SHALL print `requirements.dump` to stdout when `-n`/`--dry-run` is set, and otherwise SHALL write the result back to the source file via `requirements.save!` (`src/main.cr:65-68`).

#### Scenario: Dry-run prints YAML and leaves the file untouched
- **WHEN** the user runs the CLI with `--dry-run` and a valid file
- **THEN** the YAML output is printed to stdout and the source file contents are not modified

#### Scenario: Default run rewrites the source file
- **WHEN** the user runs the CLI without `--dry-run`
- **THEN** the CLI writes the serialized requirements back to the source file

#### Scenario: Successful run exits 0
- **WHEN** the CLI runs with `--dry-run` or in-place mode and all options and the file are valid
- **THEN** the CLI exits with code 0

### Requirement: Diagnostic log goes to stderr
The CLI SHALL configure logging via `Log.setup_from_env` with default level `:info` and an `IOBackend` bound to `STDERR`, so log messages do not mix with YAML printed to stdout (`src/main.cr:10,15`).

#### Scenario: Log messages do not pollute dry-run stdout
- **WHEN** the user runs with `--dry-run` and requirements emit log messages
- **THEN** the log lines appear on stderr while the YAML document appears on stdout
