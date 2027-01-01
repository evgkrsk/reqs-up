# Requirements YAML Parsing

## Purpose

`ReqsUp::Requirements` (`src/reqs-up.cr`) reads an Ansible requirements file, detects which of three shapes it uses — a top-level list, an object with a `collections` key, or an object with a `roles` key — and builds internal `Req` objects (`GitReq` or `DefaultReq`). This capability covers format detection, field extraction, Git versus non-git classification, and how entries lacking a source are handled.

## Requirements

### Requirement: Detect one of three YAML shapes
`Requirements#initialize` SHALL read the whole file, parse it with `YAML.parse`, and detect the format in this order: object with a `collections` key → `ReqCollections`; object with a `roles` key → `ReqRoles`; top-level array → `ReqList`; anything else SHALL raise `Unsupported YAML format: expected array or object with 'collections' or 'roles' key` (`src/reqs-up.cr:31-48`).

#### Scenario: Top-level array is treated as a list
- **WHEN** the file content is a YAML array of requirement entries
- **THEN** the format is `ReqList` and each entry with a source is parsed

#### Scenario: Object with roles key is treated as roles
- **WHEN** the file content is a YAML mapping containing a `roles` key and no `collections` key
- **THEN** the format is `ReqRoles` and the `roles` array is parsed

#### Scenario: Object with collections key is treated as collections
- **WHEN** the file content is a YAML mapping containing a `collections` key
- **THEN** the format is `ReqCollections` and the `collections` array is parsed

#### Scenario: Unsupported shape raises
- **WHEN** the file content is a mapping with neither `collections` nor `roles`, or is an empty document
- **THEN** the constructor raises `Unsupported YAML format: expected array or object with 'collections' or 'roles' key`

#### Scenario: Collections key takes precedence over roles
- **WHEN** the file content is a mapping containing both `collections` and `roles` top-level keys
- **THEN** the format is `ReqCollections`, the `roles` section is dropped, and only `collections` entries are parsed

### Requirement: Extract entry fields
`Req#initialize` SHALL take `src` from the `src` or `source` key (raising `Missing src/source key` if neither is present), read `name` and `version` when those keys are present, and populate `scm` from the `scm` or `type` key (`src/reqs-up.cr:138-148`).

#### Scenario: Source alias keys accepted
- **WHEN** an entry specifies `src` or `source`
- **THEN** the requirement's `src` field holds that value

#### Scenario: Name and version captured when present
- **WHEN** an entry includes `name` and/or `version`
- **THEN** the corresponding properties are set to the string values; when absent they stay `nil`

#### Scenario: scm/type aliases populate scm
- **WHEN** an entry uses `scm: git` or `type: git`
- **THEN** the requirement's `scm` property equals `git` regardless of which key was used

### Requirement: Classify Git versus non-git entries per format
Entries SHALL be built as `GitReq` when the format-specific key equals `"git"` — `scm` for `ReqList` and `ReqRoles`, `type` for `ReqCollections` — and as `DefaultReq` otherwise. The other key is ignored for classification in that format (`src/reqs-up.cr:61-103`).

#### Scenario: List entry classified by scm
- **WHEN** a list-format entry has `scm: git`
- **THEN** it becomes a `GitReq`; any other or missing `scm` yields a `DefaultReq`

#### Scenario: Collections entry classified by type
- **WHEN** a collections-format entry has `type: git`
- **THEN** it becomes a `GitReq`; a collections entry with only `scm: git` and no `type: git` becomes a `DefaultReq`

#### Scenario: Roles entry classified by scm
- **WHEN** a roles-format entry has `scm: git`
- **THEN** it becomes a `GitReq`; otherwise it becomes a `DefaultReq`

### Requirement: Handle entries without a source key
In `ReqList` and `ReqRoles`, entries lacking both `src` and `source` SHALL be skipped and omitted from `reqs`. In `ReqCollections`, such entries SHALL be kept in `preserved_entries` so they are not dropped (`src/reqs-up.cr:64`, `:78-87`).

#### Scenario: List entry without source is dropped
- **WHEN** a list-format entry has neither `src` nor `source`
- **THEN** it is not added to `reqs` and does not appear in output

#### Scenario: Roles entry without source is dropped
- **WHEN** a roles-format entry has neither `src` nor `source`
- **THEN** it is not added to `reqs` and does not appear in output

#### Scenario: Collections entry without source is preserved
- **WHEN** a collections-format entry has neither `src` nor `source`
- **THEN** it is retained in `preserved_entries` and is not dropped

### Requirement: Malformed container sections raise
For `ReqCollections` and `ReqRoles`, the section value SHALL be read with `as_a`, so a non-array value raises an exception (`src/reqs-up.cr:75`, `:92`).

#### Scenario: Non-array collections value raises
- **WHEN** the file has `collections:` whose value is not an array
- **THEN** parsing raises an exception

#### Scenario: Non-array roles value raises
- **WHEN** the file has `roles:` whose value is not an array
- **THEN** parsing raises an exception
