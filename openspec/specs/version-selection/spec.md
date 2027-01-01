# Version Parsing, Filtering, and Selection

## Purpose

`Req#update` (`src/reqs-up.cr:164-181`) decides whether a requirement can move to a newer version. It parses the current version with `SemanticVersion`, filters fetched tags to stable semver, selects the highest candidate allowed by the chosen mode (`Latest`, `Minor`, `Patch`), refuses downgrades, and logs the outcome. This capability covers parsing, selection rules, and the returned/logged results.

## Requirements

### Requirement: Current version parsed as semver
`update` SHALL parse `@version` with `SemanticVersion.parse`. When `@version` is missing, `update` SHALL return `nil` immediately without logging the semver-skip message or fetching tags. When `@version` is present but not valid semver, `update` SHALL log `<version> is not semver, skipping` at debug level and return `nil` without info or warn output (`src/reqs-up.cr:166-167`, `:183-190`).

#### Scenario: Non-semver current version is skipped quietly
- **WHEN** a requirement has a `version` that `SemanticVersion.parse` cannot parse
- **THEN** `update` logs the debug line `<version> is not semver, skipping` and returns `nil` without fetching tags or warning

#### Scenario: Requirement without version is skipped without a semver message
- **WHEN** a requirement has no `version`
- **THEN** `update` returns `nil` immediately without logging the semver skip message

### Requirement: Tags filtered to stable semver
Before selection, `update` SHALL parse each fetched tag as `SemanticVersion` and keep only stable versions. Prerelease tags SHALL be dropped silently; tags that fail to parse SHALL be skipped with a warning `skipping non-semver tag '<tag>' for repository '<src>'` (`src/reqs-up.cr:218-228`).

#### Scenario: Prerelease tag ignored
- **WHEN** the fetched tags include `1.2.3-beta`
- **THEN** that tag is excluded from candidates without a warning

#### Scenario: Non-semver tag warns and is skipped
- **WHEN** a fetched tag is not valid semver, such as `release`
- **THEN** a warning `skipping non-semver tag 'release' for repository '<src>'` is logged and the tag is excluded

### Requirement: Latest mode selects the highest stable version above current
With `Versions::Latest` (the default), `update` SHALL select the maximum stable version and return it only if it is strictly greater than the current version (`src/reqs-up.cr:208-210`, `:230-233`).

#### Scenario: Latest selects the maximum stable version
- **WHEN** the stable tags are `1.0.0`, `1.4.0`, `2.1.0` and the current version is `1.0.0`
- **THEN** `update` selects `2.1.0`

#### Scenario: Equal version is not an update
- **WHEN** the maximum stable tag equals the current version
- **THEN** no update is selected

### Requirement: Minor and Patch modes constrain candidates
With `Versions::Minor`, `update` SHALL consider only stable tags sharing the current major version and pick the maximum strictly greater than current. With `Versions::Patch`, it SHALL consider only tags sharing both current major and minor and pick the maximum strictly greater than current (`src/reqs-up.cr:211-214`, `:235-249`).

#### Scenario: Minor mode stays within the same major
- **WHEN** mode is `Minor`, current is `1.2.0`, and tags include `1.3.0` and `2.0.0`
- **THEN** `update` selects `1.3.0`

#### Scenario: Patch mode stays within the same major and minor
- **WHEN** mode is `Patch`, current is `1.2.0`, and tags include `1.2.5` and `1.3.0`
- **THEN** `update` selects `1.2.5`

#### Scenario: No downgrade in any mode
- **WHEN** the best candidate is lower than or equal to the current version
- **THEN** no downgrade is selected

### Requirement: No-update outcome per mode
When no suitable version is selected, `update` SHALL behave according to the mode: `Patch` SHALL log `no suitable versions found for '<name or src>' within patch version (current: <current>)` and return `nil`; `Minor` SHALL log the analogous warning `within minor version` and return `nil`; `Latest` SHALL return the current `@version` as-is with no warning. With zero stable tags, `Latest` returns the current version and `Minor`/`Patch` warn and return `nil` (`src/reqs-up.cr:192-206`).

#### Scenario: Minor no-update warns and returns nil
- **WHEN** mode is `Minor` and no newer stable tag exists within the current major
- **THEN** a warning `no suitable versions found for '<name or src>' within minor version (current: <current>)` is logged and `update` returns `nil`

#### Scenario: Patch no-update warns and returns nil
- **WHEN** mode is `Patch` and no newer stable tag exists within the current major and minor
- **THEN** a warning `no suitable versions found for '<name or src>' within patch version (current: <current>)` is logged and `update` returns `nil`

#### Scenario: Latest no-update returns current version without warning
- **WHEN** mode is `Latest` and no update is selected, including when there are no stable tags
- **THEN** `update` returns the current version string and logs no warning

### Requirement: Successful update mutates version and logs explanation
When a candidate is selected, `update` SHALL set `@version` to the selected version's normalized string (without any tag `v` prefix), log the info line `<name or src>: <previous> → <new> (<explanation>)` where `explanation` is `latest`, `max minor version for <major>.x`, or `max patch version for <major>.<minor>.x` by mode, and return the new `@version` (`src/reqs-up.cr:173-178`, `:259-269`).

#### Scenario: Update writes normalized version and returns it
- **WHEN** a newer stable version is selected from a tag that had a `v` prefix
- **THEN** `@version` becomes the normalized semver string without the prefix, and `update` returns that string

#### Scenario: Update logs info line with explanation
- **WHEN** a requirement is updated in `Minor` mode
- **THEN** an info log `<name or src>: <old> → <new> (max minor version for <major>.x)` is written to stderr
