## 2.0.0 - 2026-12-07

- chore: ignore and remove generated build files
- refactor: simplify censoring logic and word masking
- refactor: simplify library structure and scripts
- feat: add multi-language support and release tooling
- build: introduce deploy.sh
- refactor: update analysis_options.yaml
- refactor: add types
- refactor: update analysis_options.yaml
- refactor: update profanity tr list
- refactor: minor code improvements
- refactor: expand with turkish tests
- refactor: add string extension with normalize function
- fix: github workflow
- fix: pass static analysis
- build: add github actions workflow file
- build: add github actions workflow file
- fix: update algorithm chore: add test for censoring profanity in long texts
- Bump version to 1.0.1
- doc: update README.md
- doc: update pubspec.yaml
- doc: update pubspec.yaml homepage
- doc: update pubspec.yaml description
- doc: add LICENSE file
- doc: update CHANGELOG.md doc: add homepage in pubspec.yaml
- refactor: remove comments
- refactor: algorithm improvements
- refactor: sort parameters
- docs: update README.md
- refactor: rename characters to random
- .^.    .^.         (   \  (   \          \   }  \   }         ( `  { ( `  {          \   }  \   }          ( `  \ ( `  \           \   }  \   }          ( `  { ( `  {         .-\   |-^-. /        (  .\ /     '.         '/  O _______\          | .-'#### ###        ,-./  # / \ / \___       { ,-     \@/_\@'   '.       { `.       .'        }        `._   /    )._     _"           \   `--' __"---"            `. /  ,'  \  \              /  /     |  )             |  /      ; /              \/ '-,,-'\/
- refactor: asterix to asteriks ¯\_(ツ)_/¯
- chore: remove git_toolbox_prj.xml
- chore: add test.dart snapshot chore: add incremental_kernel
- style: update currentProfanityList for each loop
- refactor: update en list
- refactor: improve CensorType
- refactor: improve CensorBleepType
- refactor: update README.md
- refactor: update tests
- refactor: update example
- refactor: update algorithm
- refactor: update profanity logic
- refactor: update tests
- refactor: code cleanup
- chore: add string_helper.dart documentation
- chore: update README.md
- clean up test
- chore: update documentation of code
- update index.dart
- add toString methods to censor_type.dart and censor_bleep_type.dart
- chore: add more linting rules in analysis_options.yaml
- update swear word lists
- chore updates
- refactor: move CensorBleepType and CensorType to own files
- feat: Add en swear words
- feat: Add en swear words
- feat: Add swear words
- feat: minor improvements
- feat: minor improvements
- feat: add tr language
- fix: CensorType firstLetter
- fix: CensorTyoe firstLetter
- fix: minor improvements
- fix: tests
- pref: minor code cleanup
- pref: logic improvements
- perf: minor improvements
- refactor: update languages
- refactor: some algorithm experiments
- chore: create files to languages folder
- feat: add StringHelper with random characters method
- add first test
- first commit
- first commit

## 1.1.0

- Added support for new languages: Spanish (`es`), French (`fr`), Italian (`it`), Portuguese (`pt`), and Dutch (`nl`).
- Significantly expanded and refined the profanity lists for English (`en`), German (`de`), and Turkish (`tr`).
- Improved dictionary matching and Turkish character normalization (`ş`/`ș`, `ı`/`i`, `ç`/`c`).
- Added comprehensive unit tests for all supported languages and multi-language combinations.

## 1.0.1

- Updating project information
- Updating README.md

## 1.0.0

- Initial version.
- Censors profanity in words for the languages english, german and turkish.
- You can enable the first letter and censor the rest.
