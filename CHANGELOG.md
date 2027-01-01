# Changelog

## [0.2.1] - 2027-01-01
### Fixes
- Fix: repeated --minor/--patch flags are accepted instead of failing (#50)

### Other
- Test: build the CLI binary once per spec run instead of invoking `crystal run` (#50)

## [0.2.0] - 2026-03-29
### Features
- feat: add --minor and --patch flags for version updates (#43)

## [0.1.0] - 2026-03-26
### Features
- Feat: поддержка формата зависимостей roles

## [0.0.14] - 2026-03-25
### Features
- Feat: поддержка формата зависимостей collections (#41)

## [0.0.13] - 2026-03-19
### Fixes
- Fix release workflow: rename binaries before upload (#40)

## [0.0.12] - 2026-03-19
### Other
- Update GitHub Actions workflows (#39)

## [0.0.11] - 2025-02-22
### Other
- Улучшение тестового покрытия (#38)
- Bump ncipollo/release-action from 1.20.0 to 1.21.0 (#37)
- Add baseline tests for reqs-up (#36)
- Bump actions/download-artifact from 7 to 8 (#35)
- Bump actions/upload-artifact from 6 to 7 (#34)
- Bump ncipollo/release-action from 1.18.0 to 1.20.0 (#27)
- Bump actions/upload-artifact from 5 to 6 (#32)
- Bump actions/download-artifact from 6 to 7 (#33)
- Bump actions/cache from 4 to 5 (#31)
- Bump actions/checkout from 4 to 6 (#30)

## [0.0.10] - 2025-02-22
### Other
- Technical release 0.0.10 (#21)

## [0.0.9] - 2025-02-22
### Other
- Technical release 0.0.9 (#20)
- Bump actions/cache from 3 to 4 (#16)
- Bump actions/download-artifact from 3 to 4 (#17)
- Bump actions/upload-artifact from 3 to 4 (#18)
- Bump ncipollo/release-action from 1.13.0 to 1.15.0 (#19)
- Bump actions/checkout from 3 to 4 (#15)
- Bump ncipollo/release-action from 1.12.0 to 1.13.0 (#14)
- Fix ameba compilation and run (#13)
- Fix ameba compilation and run (#12)
- Bump ncipollo/release-action from 1.11.2 to 1.12.0 (#11)

## [0.0.8] - 2022-10-08
### Other
- Technical release 0.0.8 (#9)

## [0.0.7] - 2022-10-08
### Other
- Crystal 1.6 (#8)
- Schedule perioric CICD tests
- Cleanup docker build context a bit
- Merge pull request #7 from evgkrsk/dependabot/github_actions/actions/upload-artifact-3
- Merge pull request #6 from evgkrsk/dependabot/github_actions/actions/download-artifact-3
- Bump actions/upload-artifact from 2 to 3
- Bump actions/download-artifact from 2 to 3

## [0.0.6] - 2022-04-09
### Other
- Update dockerfile
- Update ameba
- Bump actions/cache from 2 to 3 (#4)
- Bump actions/checkout from 2 to 3 (#3)
- Drop unneeded if check

## [0.0.5] - 2021-06-28
### Other
- Switch from "requirements.yaml" to "requirements.yml" by default
- Add dependabot support
- Drop unused travis-ci settings

## [0.0.4] - 2021-06-23
### Fixes
- Fix static linking with libyaml

## [0.0.3] - 2021-06-23
### Features
- Initial functional implementation (#2)

## [0.0.2] - 2021-06-19
### Other
- Speedup build by reusing fetched cache

## [0.0.1] - 2021-06-19
### Other
- Improve CI pipeline
- Merge pull request #1 from evgkrsk/improve-ci
