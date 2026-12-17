# git/attribution

Reusable composite action that keeps attribution lines out of agent work. A commit by an agent account, and the body of a pull request an agent account opened, carry no `Co-authored-by:` line and no vendor attribution line. The title of that pull request is a Conventional Commits subject.

> :warning: **Important**
> The lines this rejects are written by tooling, not by a person who can be asked to amend. GitHub appends a `Co-authored-by:` line to a squash commit when the commit author differs from the merger, and Claude Code appends its own trailer plus a `Generated with [Claude Code]` footer. Once either lands on `main` it is in the published history permanently, which is why the check runs before the merge.

## Scope: agent accounts only

A commit is checked when its author email (`%ae`, case-insensitive) is on `agent-accounts`, and the PR body and title when `pr-author` is on `agent-logins`. The defaults are the two shared accounts every agent commits and opens pull requests as, `qtsone-developer` and `qtsone-reviewer`, under every address they appear with. Everything else (the owner's commits, Renovate, Dependabot, `github-actions`) is skipped whole, vendor lines included, and logged as `skipped: not an agent account`.

Squash commits of agent pull requests keep the `qtsone-developer` author on `main`, so the `push` caller covers them. Scope is decided by email, not name, because `%an` is free text: a name list could be dodged by renaming, whereas putting an agent email on a commit only opts it *into* the check.

## What it does

For each agent-account commit in `base-sha..head-sha`, and for `pr-body` when `pr-author` is an agent login:

- Rejects **any** `Co-authored-by:` line, whoever it names.
- Rejects any line containing `noreply@anthropic.com` or `Generated with [Claude Code]`, and any trailer whose name starts with the word `Claude` or `Codex`.

For `pr-title`, when `pr-author` is an agent login:

- Requires a Conventional Commits subject matching [`pr-title.ere`](pr-title.ere): `type(scope): summary`, type one of `feat fix perf refactor docs chore test ci build style revert`, scope optional. The squash puts the title on `main` as the commit subject, and semantic-release's default Angular analyzer ships nothing from a title it cannot read. `feat!:` fails because that analyzer does not read `!`; a breaking change is a `BREAKING CHANGE:` paragraph in the body. `fix(auth): refresh expired sessions (QTS-123)` passes; `QTS-123: …`, `security: …` and plain English fail.

On a push to `main` (`pr-author` empty) the commits are published and nobody can amend them, so two kinds of line produce a `::warning::` instead of an error:

- A line GitHub appended to a squash for a known agent account. Its name is `qtsone-developer`, `qtsone-reviewer` or ends in ` (QTS agent)`, its email is on `agent-accounts`, and the caller sets `extra-coauthor-policy: warn`.
- A trailer that names a retired agent: a name with a `<id>+qts-<agent>[bot]@users.noreply.github.com` address, or a name with no address. A merge can bring commits with such a trailer to `main`.

Any other line fails on `main` too.

Every failure is a `::error::` annotation naming the commit sha and the offending line, and the action exits non-zero. A per-target result table goes to the step summary.

The trailer key is matched case-insensitively, so `Co-Authored-By:`, `Co-authored-by:` and `CO-AUTHORED-BY:` are the same trailer.

## Inputs

| Input | Required | Default | Description |
| --- | --- | --- | --- |
| `base-sha` | no | `github.event.pull_request.base.sha` | Exclusive start of the range. On `push`, pass `github.event.before`. |
| `head-sha` | no | `github.event.pull_request.head.sha` | Inclusive end of the range. On `push`, pass `github.event.after`. |
| `pr-body` | no | `github.event.pull_request.body` | Body text to check alongside the commits. Empty skips the body check. |
| `pr-title` | no | `github.event.pull_request.title` | Title to check against `pr-title.ere`. Empty skips the title check. |
| `pr-author` | no | `github.event.pull_request.user.login` | Login of the PR author. The body and title are checked only when it is on `agent-logins`; empty skips both and turns on the `main` tolerances. |
| `agent-accounts` | no | the two agent accounts' addresses | Newline-separated author emails (`%ae`, case-insensitive). Only commits authored by one of them are checked. An empty list is an error. |
| `agent-logins` | no | `qtsone-developer`, `qtsone-reviewer` | Newline-separated GitHub logins (case-insensitive) whose PR bodies and titles are checked. An empty list is an error. |
| `extra-coauthor-policy` | no | `fail` | `fail` or `warn`. `warn` tolerates the line GitHub appends on `main`. It changes nothing on a pull request. |

The lists are declared only in `action.yaml`: the script defaults nothing, and `tests/scripts/test_attribution.sh` reads them out of the action metadata. `.github/workflows/test-git-attribution.yml` asserts them against an explicit copy, because a dropped address silently exempts that account.

There are no outputs. The exit status *is* the result.

## Usage

On a pull request, every default is already right:

```yaml
name: Attribution

on:
  pull_request:
    # `edited` is not optional. The PR body is an input, so without it a body that fixes a
    # reported failure never re-runs the check and the PR stays red on a stale payload.
    types: [opened, synchronize, reopened, edited]

permissions:
  contents: read

jobs:
  attribution:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0
      - uses: qtsone/actions/git/attribution@main
```

On `push`, the range comes from the event instead, and there is no body to check:

```yaml
on:
  push:
    branches: [main]

jobs:
  attribution:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0
      - uses: qtsone/actions/git/attribution@main
        with:
          base-sha: ${{ github.event.before }}
          head-sha: ${{ github.event.after }}
          pr-body: ""
          extra-coauthor-policy: warn
```

`warn` on `push` because GitHub appends a `Co-authored-by:` line for each branch commit author that is not the merger, and a merge in the browser has no way to drop it.

`fetch-depth: 0` is not optional. The action walks `base..head` in the local object database, and a depth-1 clone contains neither end of that range; it fails with a message naming the fix rather than passing on an empty range.

## Fixing a failure

- **A commit carries the line.** Amend or rebase the branch to remove it, then push with `--force-with-lease`.
- **The PR body carries the line.** Edit the body. The `edited` event runs the check again.
- **The title is not a Conventional Commits subject.** `gh pr edit <n> --title 'fix(scope): summary'`.

## As a required status check

A repository that gates merges on this check needs the workflow to run on **every** pull request, so it carries no `paths` filter. A path-filtered workflow does not report at all on a pull request that misses its paths, and a required check that never reports leaves that pull request blocked rather than passing. `.github/workflows/attribution.yml` in this repository is that shape and is the pattern to copy; the check name a ruleset needs is the **job** name, `Attribution`.

## Failure modes

| Condition | Behaviour |
| --- | --- |
| `Co-authored-by:` line in an agent commit or an agent's PR body | fails: `a Co-authored-by: line is not allowed` |
| `noreply@anthropic.com`, `Generated with [Claude Code]`, or a trailer that names Claude or Codex | fails: `vendor attribution is not allowed`, on `main` too |
| Line GitHub appended on `main` for an agent account | warns with `extra-coauthor-policy: warn`, fails with `fail` |
| Retired agent trailer on `main` | warns |
| Agent PR title not matching `pr-title.ere` | fails: `not a Conventional Commits subject`, with the pattern and a correct example |
| `agent-accounts` or `agent-logins` empty or whitespace-only | fails: refusing to skip everything |
| `extra-coauthor-policy` not one of its allowed values | fails |
| `base-sha` set, `head-sha` empty | fails: the range is undefined |
| `base-sha` not present locally | fails, naming `fetch-depth: 0` as the likely cause |
| Empty range, empty `pr-body` **and** empty `pr-title` | fails: a check that inspected nothing must not report success |
| `base-sha` all zeros | the head commit alone is checked: GitHub's `before` for the first push of a branch |

A line that is both a vendor line and a trailer is reported once, not twice.

## Limits

- **The trailer must start its line.** A mid-sentence mention, such as a PR body explaining the rule, is not read as a trailer. Leading whitespace is tolerated.
- **The pull request run cannot see the squash message.** GitHub composes it at merge time and adds its co-author line then. The `push`-on-`main` caller is the only thing that observes the message that landed.
- **The author email is not verified identity.** `%ae` is whatever the committer set, so a commit can leave scope by using another email. The check keeps honest agents on the rule; it is not a security boundary.
- **Text that *describes* the rule trips it.** The vendor needles are matched as substrings on any line, so a commit message or PR body quoting `noreply@anthropic` + `.com` verbatim fails. That is the intended trade: the needles are cheap to match and should never legitimately appear in a commit message. Refer to them descriptively ("the anthropic noreply address", "the Claude Code footer") in prose, and keep the literals in files, which are never scanned.

## Requirements

- `types: [opened, synchronize, reopened, edited]` on the `pull_request` trigger. The default type list omits `edited`, and the PR body and title are inputs: a title fixed with `gh pr edit --title` re-runs the check only through `edited`.
- A checkout with `fetch-depth: 0`, so both ends of the range are in the object database.
- `git` and `bash`. No network calls, no other tooling.
- Permissions: `contents: read`.

## Running it locally

The script is callable outside Actions, which is how its behaviour tests drive it. Inputs come from the uppercased env vars (`BASE_SHA`, `HEAD_SHA`, `PR_BODY`, `PR_TITLE`, `PR_AUTHOR`, `AGENT_ACCOUNTS`, `AGENT_LOGINS`, `EXTRA_COAUTHOR_POLICY`). With `GITHUB_STEP_SUMMARY` unset the result table goes to stdout:

```bash
AGENT_ACCOUNTS=336271639+qtsone-developer@users.noreply.github.com \
AGENT_LOGINS=qtsone-developer PR_AUTHOR=qtsone-developer \
BASE_SHA=origin/main HEAD_SHA=HEAD \
  bash git/attribution/scripts/attribution.sh
```

Use it to check a branch before opening the PR. Pass `PR_AUTHOR`: without it the script applies the `main` tolerances. `AGENT_ACCOUNTS` and `AGENT_LOGINS` have no default in the script, because the lists live in `action.yaml`.
