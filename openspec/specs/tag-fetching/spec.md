# Requirement Version Tag Fetching

## Purpose

To decide which version a requirement can move to, `reqs-up` asks each `Req` for its available versions via `versions : Array(String)`. `GitReq#versions` (`src/reqs-up.cr:283-303`) discovers tags by running `git ls-remote --tags --refs <src>`; `DefaultReq#versions` (`src/reqs-up.cr:315-318`) has no remote and reports only the current version. This capability covers tag discovery and its error handling.

## Requirements

### Requirement: Git tags fetched via ls-remote
`GitReq#versions` SHALL locate `git` with `Process.find_executable("git")` and run `git ls-remote --tags --refs <src>`, capturing its stdout. For each output line it SHALL take the tag as the third `/`-separated segment, log it at trace level, and strip a leading `v` or `V` before returning the tags (`src/reqs-up.cr:283-297`).

#### Scenario: Fetched tags have leading v stripped
- **WHEN** `git ls-remote` returns lines such as `<sha>\trefs/tags/v1.2.3`
- **THEN** `versions` returns `1.2.3` with the leading `v` removed

#### Scenario: Uppercase V prefix stripped
- **WHEN** a tag is `V2.0.0`
- **THEN** `versions` returns `2.0.0`

#### Scenario: Tag without v or V prefix is returned unchanged
- **WHEN** a fetched tag has no leading `v`/`V`, such as `1.2.3`
- **THEN** `versions` returns `1.2.3` unchanged

### Requirement: Missing git executable yields no versions
If `git` cannot be found, `GitReq#versions` SHALL log the error `Cant find git executable` and return an empty array (`src/reqs-up.cr:285-289`).

#### Scenario: Missing git logs error and returns empty list
- **WHEN** `Process.find_executable("git")` returns `nil`
- **THEN** an error is logged and `versions` returns `[]`

### Requirement: Failed git command still returns collected tags
`GitReq#versions` SHALL wait for the process and, if its status is not successful, log `Running "<cmd>" failed`; it SHALL still return whatever tags were collected from output (`src/reqs-up.cr:298-302`).

#### Scenario: Non-zero git exit logs error but returns partial tags
- **WHEN** `git ls-remote` exits with a non-zero status after emitting some lines
- **THEN** an error line `Running "<cmd>" failed` is logged and the already-collected tags are returned

### Requirement: Non-git requirements report only their current version
`DefaultReq#versions` SHALL return `[@version]` when `@version` is set and `[]` otherwise (`src/reqs-up.cr:315-318`).

#### Scenario: Default requirement with version returns that version
- **WHEN** a non-git requirement has a `version` value
- **THEN** `versions` returns a one-element array containing that value

#### Scenario: Default requirement without version returns empty list
- **WHEN** a non-git requirement has no `version` value
- **THEN** `versions` returns an empty array
