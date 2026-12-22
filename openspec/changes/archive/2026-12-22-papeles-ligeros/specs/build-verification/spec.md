## MODIFIED Requirements

### Requirement: Continuous integration gate
Every push to `main` and every pull request SHALL run the import, the smoke run and the unit tests on Linux, and the check SHALL fail if any of them fails. A pull request whose every changed file is a document (under `docs/`, `openspec/` or `tasks/`, or a Markdown file at the top of the repository) SHALL run the import, the smoke run and the tool tests and MAY skip the unit tests and the co-op full run; a pull request that changes any other file, and every push to `main`, SHALL skip nothing.

#### Scenario: Passing change
- **WHEN** a pull request whose smoke run and tests pass is opened
- **THEN** the CI check reports success

#### Scenario: Failing change
- **WHEN** a commit that makes a unit test fail is pushed to `main`
- **THEN** the CI check reports failure and shows the failing test

#### Scenario: Documents only
- **WHEN** a pull request changes only `TASKS.md` and files under `openspec/`
- **THEN** the import, the smoke run and the tool tests run, the unit tests and the co-op run are skipped, and the CI check reports the result of what ran

#### Scenario: One script among the documents
- **WHEN** a pull request changes ten files under `docs/` and one script under `game/`, or moves a script from `game/` to `docs/`
- **THEN** the unit tests and the co-op run run too

#### Scenario: Nobody could tell what changed
- **WHEN** the list of changed files cannot be read
- **THEN** the unit tests run, or the CI check reports failure
