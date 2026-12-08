# bad-gha-reusable-cannot-start

Two calls GitHub refuses to start, both reported as `CICD-OPS-006`:

- `lint` calls `./.github/workflows/lint.yml`, which is not in the repo (renamed or
  deleted in a shared-workflow repo is the usual cause).
- `checks` calls `checks.yml`, whose `plan` job requests `id-token: write`, while the
  caller grants only `contents: read`.

Either way the run ends in `startup_failure` with 0 jobs, so no check appears on the
pull request and a reviewer sees green. Everything else is correct so nothing else
fires: SHA-pinned actions, a `contents: read` baseline, a concurrency group, a timeout
on the only job that runs steps, and OIDC instead of static keys.
