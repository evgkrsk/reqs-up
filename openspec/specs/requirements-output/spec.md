# Requirements Output Serialization and Saving

## Purpose

`Requirements#dump` (`src/reqs-up.cr:106-119`) serializes parsed requirements as YAML for stdout or file output, and `Requirements#save!` (`src/reqs-up.cr:122-125`) writes that serialization to disk. This capability covers how each of the three formats is emitted, quirks of the current serialization (such as `original_yaml` inclusion and stale versions), and the file-writing behavior.

## Requirements

### Requirement: List-format dump serializes requirement objects
For `ReqList`, `dump` SHALL return `YAML.dump(@reqs) + "...\n"`. Because `Req` includes `YAML::Serializable` and `GitReq`/`DefaultReq` expose `original_yaml`, each non-nil property is emitted, including an `original_yaml` key holding the entry's parsed source; `nil` `name`/`version` are omitted; an empty list produces `--- []\n...\n` (`src/reqs-up.cr:109`, `:130-134`, `:275`, `:308`).

#### Scenario: List dump contains updated version and original_yaml
- **WHEN** a list-format requirement is serialized after an update
- **THEN** the output contains the serialized requirement fields, including an `original_yaml` mapping with the original entry and the updated `version` if present

#### Scenario: Empty list dump is an empty YAML sequence
- **WHEN** a list-format file has no parsed requirements
- **THEN** `dump` returns `--- []\n...\n`

#### Scenario: Re-serializing a list entry nests original_yaml
- **WHEN** a list-format dump that already contains an `original_yaml` key is parsed again and dumped
- **THEN** the entry's `original_yaml` holds the previous serialized mapping, nesting one `original_yaml` level deeper on each round trip

### Requirement: Collections and roles dumps wrap original entries
For `ReqCollections`, `dump` SHALL build `collections_yaml = @reqs.map(&.original_yaml) + @preserved_entries` and return `YAML.dump({"collections" => collections_yaml})`. For `ReqRoles`, it SHALL build `roles_yaml = @reqs.map(&.original_yaml)` and return `YAML.dump({"roles" => roles_yaml})`. Neither output ends with a `...\n` document marker (`src/reqs-up.cr:111-115`).

#### Scenario: Collections dump has only collections key
- **WHEN** a collections-format file is serialized
- **THEN** the output is a YAML mapping with a single `collections` key whose items are the original entries followed by preserved entries

#### Scenario: Roles dump has only roles key
- **WHEN** a roles-format file is serialized
- **THEN** the output is a YAML mapping with a single `roles` key whose items are the original entries

### Requirement: Collections and roles dumps emit original, non-updated versions
Because `update` mutates only `@version` and never `original_yaml` (`src/reqs-up.cr:174`), `dump` for `ReqCollections` and `ReqRoles` SHALL emit the original entry content with the version that was in the file before updating; the new version is not written for those formats.

#### Scenario: Updated version is not persisted in collections or roles output
- **WHEN** a requirement in `collections` or `roles` format is updated from an older version to a newer one and `dump` is called
- **THEN** the emitted entry still shows the version from the original file

### Requirement: In-place save writes to the source file path
`save!` SHALL write `dump` to `@file.path` and SHALL ignore its `dest` parameter, always overwriting the source file; it SHALL log `Writing requirements to <path>` at debug level (`src/reqs-up.cr:122-125`).

#### Scenario: Save overwrites the input file
- **WHEN** `save!` is called on a `Requirements` object
- **THEN** the source file's contents are replaced with the result of `dump`

#### Scenario: Save ignores an explicit destination argument
- **WHEN** `save!(other_file)` is called with a destination different from the source file
- **THEN** the source file is still the file rewritten, and the destination argument has no effect
