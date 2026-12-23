## MODIFIED Requirements

### Requirement: Continuous integration gate
Every push to `main` and every pull request SHALL run the import, the smoke run and the unit tests on Linux, and the check SHALL fail if any of them fails. A pull request whose every changed file is a document (under `docs/`, `openspec/` or `tasks/`, or a Markdown file at the top of the repository) SHALL run the import, the smoke run and the tool tests and MAY skip the unit tests and the co-op full run; a pull request that changes any other file, and every push to `main`, SHALL skip nothing. No job SHALL wait for another job to end, so that a run joins the queue for runners once.

#### Scenario: Passing change
- **WHEN** a pull request whose smoke run and tests pass is opened
- **THEN** the CI check reports success

#### Scenario: Failing change
- **WHEN** a commit that makes a unit test fail is pushed to `main`
- **THEN** the CI check reports failure and shows the failing test

#### Scenario: Documents only
- **WHEN** a pull request changes only `TASKS.md` and files under `openspec/`
- **THEN** the import, the smoke run and the tool tests run, the jobs of the unit tests and the co-op run end without running them, and the CI check reports the result of what ran

#### Scenario: One script among the documents
- **WHEN** a pull request changes ten files under `docs/` and one script under `game/`, or moves a script from `game/` to `docs/`
- **THEN** the unit tests and the co-op run run too

#### Scenario: Nobody could tell what changed
- **WHEN** the list of changed files cannot be read
- **THEN** the unit tests run, or the CI check reports failure

#### Scenario: A full queue
- **WHEN** a pull request is pushed while every runner is busy
- **THEN** all of its jobs are waiting from that moment, and each shows on the pull request

## ADDED Requirements

### Requirement: Only a green pull request is called ready
The check a developer runs just before merging a pull request SHALL read the pull request's own checks and SHALL call it ready only when every job of the CI workflow is there and has passed, the unit tests and the co-op run really ran in theirs, and no other check of it has failed or is still running. A pull request of documents alone needs the job that runs for every change, and none of its other checks failed or running.

#### Scenario: Every job green
- **WHEN** the check is run on a pull request that works with main and whose jobs have all passed
- **THEN** it says that the pull request can be merged now

#### Scenario: One job missing
- **WHEN** one of the unit test jobs was cancelled, failed, is still waiting or never started
- **THEN** the check names it, does not call the pull request ready and ends with a failure

#### Scenario: Green, and nothing ran
- **WHEN** a pull request changes code and the newest unit test jobs of its commit are green because that run saw documents alone (it was run against the branch below it)
- **THEN** the check says that they are green without running their tests, does not call the pull request ready and ends with a failure

#### Scenario: GitHub does not answer
- **WHEN** the pull request's checks cannot be read
- **THEN** the check says so and ends with a failure
