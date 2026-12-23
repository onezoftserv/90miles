## Context

GitHub's free plan runs 20 jobs at once for all runs of the repository together; the rest wait in line. A job that `needs` another is put in line only when the other has ended. `main` has no branch protection, so no setting of the repository names the job that is taken away.

Measured on 404 runs, 17:07 to 03:27 UTC (11,700 runner minutes of 12,600 there were): a whole run costs 57 runner minutes, 44 of them the unit tests; a merged pull request cost 100. 25% of the pull requests' minutes went to running again after main was merged in, 16% to runs that a newer push replaced, 10% to main, 5% to red runs.

| A whole run, 121 of them | median | mean |
| --- | --- | --- |
| Wait for "What changed" | 4.9 min | 5.8 |
| Then wait for the last of the unit tests | 11.4 | 12.8 |
| The unit tests | 12.7 | 12.7 |
| Then wait for the verdict | 3.2 | 4.5 |
| All of it | 35.4 | 35.5 |

## Decisions

- **No job waits for another.** All six are in line from the start, so they also show on the pull request from the start: a run cannot look finished while the unit tests have yet to appear.
- **Each long job asks for itself.** Asking takes a checkout of two commits and `git diff`, about ten seconds. A change of documents alone pays that five times, about a minute of runners, and saves two waits. If the question fails, its step fails and the job is red; if it ends well but says nothing, everything runs, because the steps are skipped for a clear `false` and for nothing else (the verdict that goes was red then).
- **The sum is taken where it is used.** A job that adds the others up needs a runner and a place in line for six seconds of work. `merge_check.py` runs on one's own machine just before the merge, so it reads the checks there. It wants each job by name, so a run that was cancelled, never started or lost a job does not pass, which is what the old verdict was for; and a red Android check stops it as well, which the verdict did not.
- **Green is asked what it did.** A long job that skips its tests ends green under the name of the one that runs them, and a commit can have two runs: one against `main`, with code, and one against the branch below it, with documents alone. The second would cover a red job of the first. So `merge_check.py` also asks GitHub for the steps of each long job and wants the one that runs the tests to have passed. This also finds a pull request whose base was changed after its run, which nobody caught before.
- **A person can still look.** Green is now "every check is green", with nothing to know about which one counts.
- **Rejected: stop testing every main.** Main's runs were 10% of the time, and they find what two pull requests break together.
- **Rejected: more runners a run, or fewer.** Four runners of four processes each keep every core busy, so another number moves the wait and not the work.
- **Rejected: a merge rule for the files that clash.** 92 of the last 198 merges of main into a pull request had clashes, in 181 files, none of them more than five times. No file is worth a rule of its own; what helps is the order pull requests go in, and a shorter wait.

## References

None borrowed: this is our own CI.
