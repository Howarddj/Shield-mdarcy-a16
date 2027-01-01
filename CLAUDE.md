# Tracking rule
All development for this project, in any repo, is recorded here:
add an entry to LOG.md (date, repo, commit, what changed, how it was tested), then update
ROADMAP.md, REPOS.md and FINDINGS.md where affected. Say plainly what is untested.

Two branches: `main` (standard) and `ksu` (main plus KernelSU). Make shared changes on `main`, then
merge `main` into `ksu`. KernelSU code changes go on `ksu` only. Write all LOG.md entries on `main`.
