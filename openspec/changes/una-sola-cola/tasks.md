## 1. The workflow

- [x] The jobs `gut` and `coop` ask `changed.py` themselves and skip their other steps for documents alone; `changes` and `headless` go
- [x] `test_changed.py`: no job waits for another, the first one skips nothing, and each long job asks before anything it may skip

## 2. The sum of the checks

- [x] `merge_check.py` asks GitHub for the pull request's checks and wants every job of `ci.yml` green; documents alone need the first
- [x] `test_merge_check.py`: its list of jobs is `ci.yml`'s, and one missing, cancelled, skipped, red or still running stops the merge
- [x] It wants the step that runs the tests to have passed in each long job, so a green run that saw documents alone never stands for one with code
- [x] `CLAUDE.md` says so

## 3. Seen on GitHub

- [x] This change's own pull request runs all six jobs at once, with every unit test script dealt
- [ ] A pull request of documents alone goes green in one wait
