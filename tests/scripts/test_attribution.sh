#!/usr/bin/env bash
#
# Behavioural tests for git/attribution. The check decides whether a PR can be merged, so the
# cases that matter are the shapes real tooling produces: the Claude Code trailer and footer,
# the host-identity co-author GitHub appends to a squash commit, and commits and PRs by people
# and bots, which are not agent work and are not checked at all.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ATTRIBUTION_SCRIPT="$ROOT_DIR/git/attribution/scripts/attribution.sh"
ACTION_YAML="$ROOT_DIR/git/attribution/action.yaml"

# The agent-account and agent-login lists are declared once, in action.yaml, and read from there
# rather than copied here. The script deliberately defaults neither, so the action metadata is
# the only definition — and a test that hard-coded its own copy would keep passing after the
# list callers actually get had changed.
action_default_list() {
  awk -v key="  $1:" '
    $0 == key { in_input = 1; next }
    in_input && $0 ~ /^    default: \|/ { in_block = 1; next }
    in_block {
      if ($0 ~ /^      [^ ]/) { sub(/^      /, ""); print; next }
      exit
    }
    in_input && $0 ~ /^  [^ ]/ { in_input = 0 }
  ' "$ACTION_YAML"
}

DEFAULT_AGENT_ACCOUNTS="$(action_default_list agent-accounts)"
DEFAULT_AGENT_LOGINS="$(action_default_list agent-logins)"

AGENT_AUTHOR="qtsone-developer <336271639+qtsone-developer@users.noreply.github.com>"
OWNER_AUTHOR="Iulian Bacalu <ibacalu@icloud.com>"

# Trailer shapes that published history carries from retired agents.
RETIRED="Co-authored-by: Atlas <340611218+qts-atlas[bot]@users.noreply.github.com>"
RETIRED_OTHER="Co-authored-by: John <340610452+qts-john[bot]@users.noreply.github.com>"
RETIRED_NAME_ONLY="Co-Authored-By: Atlas"

STRANGER="Co-authored-by: someone <someone@example.invalid>"
FOOTER='🤖 Generated with [Claude Code](https://claude.com/claude-code)'

FAILURES=0
pass() { printf 'PASS: %s\n' "$1"; }
fail() { printf 'FAIL: %s\n' "$1" >&2; FAILURES=$((FAILURES + 1)); }

TEMP_DIR_TO_CLEANUP=""
cleanup_tempdir() {
  if [[ -n "$TEMP_DIR_TO_CLEANUP" && -d "$TEMP_DIR_TO_CLEANUP" ]]; then
    rm -rf "$TEMP_DIR_TO_CLEANUP"
  fi
}
trap cleanup_tempdir EXIT

setup_repo() {
  local tempdir
  tempdir="$(mktemp -d)"
  TEMP_DIR_TO_CLEANUP="$tempdir"
  REPO="$tempdir/repo"

  mkdir -p "$REPO"
  git -C "$REPO" init -q
  git -C "$REPO" config user.email "contracts@example.invalid"
  git -C "$REPO" config user.name "contract-test"
  git -C "$REPO" commit -q --allow-empty -m "seed"
}

# Appends one commit whose message is $1, authored by $2 (`Name <email>`, default an agent).
# --allow-empty keeps the fixtures about the message and author, which is all the script reads.
commit_msg() {
  local message="$1" author="${2:-$AGENT_AUTHOR}"
  git -C "$REPO" commit -q --allow-empty --author="${author}" -F - <<< "$message"
}

# Runs the script over HEAD~1..HEAD with the default lists and a PR opened by an agent. Extra
# NAME=VALUE arguments override anything set here, because env applies assignments left to
# right.
LAST_OUT=""
attribution() {
  local base head rc
  base="$(git -C "$REPO" rev-parse HEAD~1)"
  head="$(git -C "$REPO" rev-parse HEAD)"
  set +e
  LAST_OUT="$(
    cd "$REPO" || exit 1
    : > "$TEMP_DIR_TO_CLEANUP/summary"
    env -u GITHUB_OUTPUT GITHUB_STEP_SUMMARY="$TEMP_DIR_TO_CLEANUP/summary" \
      AGENT_ACCOUNTS="$DEFAULT_AGENT_ACCOUNTS" \
      AGENT_LOGINS="$DEFAULT_AGENT_LOGINS" PR_AUTHOR=qtsone-developer \
      BASE_SHA="$base" HEAD_SHA="$head" "$@" \
      bash "$ATTRIBUTION_SCRIPT" 2>&1
    script_rc=$?
    cat "$TEMP_DIR_TO_CLEANUP/summary"
    exit "$script_rc"
  )"
  rc=$?
  set -e
  return $rc
}

# What the main-push-attribution callers pass.
PUSH=(PR_AUTHOR='' PR_BODY='' EXTRA_COAUTHOR_POLICY=warn)

assert_ok() {
  local label="$1"
  shift
  if attribution "$@"; then
    pass "$label"
  else
    fail "$label (expected exit 0, got non-zero with: $LAST_OUT)"
  fi
}

assert_ok_with() {
  local needle="$1" label="$2"
  shift 2
  if ! attribution "$@"; then
    fail "$label (expected exit 0, got non-zero with: $LAST_OUT)"
  elif [[ "$LAST_OUT" != *"$needle"* ]]; then
    fail "$label (missing '$needle' in: $LAST_OUT)"
  else
    pass "$label"
  fi
}

assert_fails_with() {
  local needle="$1" label="$2"
  shift 2
  if attribution "$@"; then
    fail "$label (expected non-zero exit, got 0 with: $LAST_OUT)"
  elif [[ "$LAST_OUT" != *"$needle"* ]]; then
    fail "$label (missing '$needle' in: $LAST_OUT)"
  else
    pass "$label"
  fi
}

main() {
  [[ -f "$ATTRIBUTION_SCRIPT" ]] || { printf 'FAIL: missing %s\n' "$ATTRIBUTION_SCRIPT" >&2; exit 1; }
  [[ -f "$ACTION_YAML" ]] || { printf 'FAIL: missing %s\n' "$ACTION_YAML" >&2; exit 1; }
  # A reader that silently returned nothing would make every case below fail on an empty
  # agent list rather than on the behaviour it is testing.
  local agent_email="${AGENT_AUTHOR#*<}"
  [[ $'\n'"$DEFAULT_AGENT_ACCOUNTS"$'\n' == *$'\n'"${agent_email%>}"$'\n'* ]] \
    || { printf 'FAIL: could not read the agent-accounts default out of %s\n' "$ACTION_YAML" >&2; exit 1; }
  [[ "$DEFAULT_AGENT_LOGINS" == *qtsone-developer* ]] \
    || { printf 'FAIL: could not read the agent-logins default out of %s\n' "$ACTION_YAML" >&2; exit 1; }
  setup_repo

  # The shape every agent commit is supposed to have.
  commit_msg "feat: a change

Adds the thing."
  assert_ok_with "0 warning(s)" "an agent commit with no attribution line passes"
  assert_ok_with "$(git -C "$REPO" rev-parse --short=9 HEAD)" "the summary row names the commit"
  assert_ok "the same commit passes on main" "${PUSH[@]}"

  # On a pull request no co-author line is accepted, whoever it names.
  local line
  for line in "$RETIRED" "$RETIRED_NAME_ONLY" "$STRANGER" \
    'Co-authored-by: qtsone-developer <developer@qts.one>' \
    'Co-authored-by: iulian <iulian@iulian-macbook.local>' \
    'Co-Authored-By: Paperclip <noreply@paperclip.ing>' \
    'Co-authored-by:'; do
    commit_msg "feat: a change

$line"
    assert_fails_with "a Co-authored-by: line is not allowed" "an agent commit with '$line' fails"
    assert_fails_with "a Co-authored-by: line is not allowed" \
      "extra-coauthor-policy=warn does not let a pull request commit carry '$line'" EXTRA_COAUTHOR_POLICY=warn
  done
  # The sha has to be in the annotation, or a failing PR with twenty commits says nothing
  # about which one to amend.
  assert_fails_with "::error::$(git -C "$REPO" rev-parse HEAD)" "the co-author error names the sha"

  local key
  for key in 'Co-authored-by' 'Co-Authored-By' 'CO-AUTHORED-BY' '  co-authored-by'; do
    commit_msg "feat: key spelling

$key: someone <someone@example.invalid>"
    assert_fails_with "a Co-authored-by: line is not allowed" "the key '$key' is recognised"
  done

  # What Claude Code writes unless told otherwise.
  commit_msg "feat: vendor trailer

Co-Authored-By: Claude <noreply@anthropic.com>"
  assert_fails_with "vendor attribution is not allowed" "a vendor trailer fails"
  # The line matches the anthropic needle and the co-author key; a doubled annotation would read
  # as two separate problems to fix.
  assert_fails_with "1 error(s)" "a vendor trailer carrying the anthropic address is reported once"
  assert_fails_with "vendor attribution is not allowed" "a vendor trailer fails on main" "${PUSH[@]}"

  # Without an address the line has the shape of a retired agent's, which `main` tolerates.
  for line in 'Co-Authored-By: Claude' 'Co-Authored-By: Claude Opus 4.5' 'Co-authored-by: Codex' \
    'Co-authored-by: Codex <codex@example.invalid>'; do
    commit_msg "feat: vendor trailer without the anthropic address

$line"
    assert_fails_with "vendor attribution is not allowed" "'$line' fails"
    assert_fails_with "vendor attribution is not allowed" "'$line' fails on main" "${PUSH[@]}"
  done

  commit_msg "feat: vendor footer

$FOOTER"
  assert_fails_with "vendor attribution is not allowed" "the Claude Code footer in a commit fails"
  assert_fails_with "vendor attribution is not allowed" "the Claude Code footer fails on main" "${PUSH[@]}"

  commit_msg "feat: clean commit"
  assert_ok "a PR body with no attribution line passes" PR_BODY='Adds the thing.'
  for line in "$RETIRED" "$RETIRED_NAME_ONLY" "$STRANGER"; do
    assert_fails_with "PR body: a Co-authored-by: line is not allowed" "a PR body carrying '$line' fails" \
      PR_BODY=$'Adds the thing.\n\n'"$line"
  done
  assert_fails_with "PR body: a Co-authored-by: line is not allowed" "a body edited in the browser, with CRLF line ends, is read" \
    PR_BODY=$'Adds the thing.\r\n\r\n'"$STRANGER"$'\r\n'
  # The footer lands in the PR body far more often than in a commit message.
  assert_fails_with "PR body: vendor attribution is not allowed" "the Claude Code footer in the PR body fails" \
    PR_BODY=$'Adds the thing.\n\n'"$FOOTER"
  assert_ok "an empty pr-body skips the body check" PR_BODY=''

  # A reference to the trailer in prose is not a trailer; only a line that starts with the
  # key counts, or a PR body explaining the rule could never pass.
  commit_msg "feat: prose mention

The rule asks for a Co-Authored-By: Claude line to be absent."
  assert_ok "a mid-line mention of the key is not treated as a trailer" \
    PR_BODY='The rule asks for no Co-authored-by: line in this body.'

  # What GitHub appends to a squash commit when the commit author is not the merger.
  for line in 'Co-authored-by: qtsone-developer <developer@qts.one>' \
    'Co-authored-by: qtsone-reviewer <336273553+qtsone-reviewer@users.noreply.github.com>' \
    'Co-authored-by: Atlas (QTS agent) <developer@qts.one>'; do
    commit_msg "feat: merged in the web UI (#99)

Adds the thing.

$line"
    assert_ok_with "::warning::" "the GitHub-appended '$line' is tolerated on main" "${PUSH[@]}"
    assert_fails_with "a Co-authored-by: line is not allowed" "the same line fails on main under the default policy" \
      PR_AUTHOR='' PR_BODY=''
  done
  for line in 'Co-authored-by: stranger <developer@qts.one>' \
    'Co-authored-by: qtsone-developer <stranger@example.invalid>' \
    'Co-authored-by: iulian <iulian@iulian-macbook.local>' \
    'Co-authored-by: Paperclip <noreply@paperclip.ing>' \
    'Co-authored-by:'; do
    commit_msg "feat: stranger on main (#100)

$line"
    assert_fails_with "a Co-authored-by: line is not allowed" "'$line' fails on main" "${PUSH[@]}"
  done

  # A push to main can bring in commits that carry the trailer of a retired agent, one or
  # several, and nobody can amend them.
  commit_msg "feat: from a retired agent (#101)

$RETIRED
$RETIRED_OTHER
$RETIRED"
  assert_ok_with "::warning::" "retired agent trailers only warn on main" "${PUSH[@]}"
  assert_ok_with "3 warning(s)" "each retired agent trailer is reported on main whatever the policy" \
    PR_AUTHOR='' PR_BODY=''
  commit_msg "feat: from a retired agent, name only (#102)

$RETIRED_NAME_ONLY"
  assert_ok_with "::warning::" "a retired agent trailer without an address only warns on main" "${PUSH[@]}"
  commit_msg "feat: retired agent beside a stranger (#103)

$RETIRED
$STRANGER"
  assert_fails_with "1 error(s)" "a retired agent trailer does not cover a stranger beside it" "${PUSH[@]}"

  # Only agent work is checked. A person's or a bot's commit is skipped whole, vendor lines
  # included.
  commit_msg "feat: the owner's own change

$STRANGER" "$OWNER_AUTHOR"
  assert_ok_with "skipped: not an agent account" "an owner commit with a co-author passes"
  commit_msg "feat: the owner's own change

$FOOTER

Co-Authored-By: Claude <noreply@anthropic.com>" "$OWNER_AUTHOR"
  assert_ok "an owner commit carrying the Claude Code footer passes"
  commit_msg "chore(deps): bump something

$STRANGER" "renovate[bot] <29139614+renovate[bot]@users.noreply.github.com>"
  assert_ok "a renovate commit passes"
  # The squash identity of an agent PR on `main`, and the email matched case-insensitively.
  commit_msg "feat: squashed agent PR (#101)

$STRANGER" "qtsone-developer <developer@qts.one>"
  assert_fails_with "a Co-authored-by: line is not allowed" "a developer@qts.one commit is checked"
  commit_msg "feat: shouted email

$STRANGER" "qtsone-developer <Developer@QTS.one>"
  assert_fails_with "a Co-authored-by: line is not allowed" "the author email is matched case-insensitively"
  # Scope follows the email: a name is free text, so renaming must neither dodge nor trigger it.
  commit_msg "feat: agent account under a person's name

$STRANGER" "Iulian Bacalu <developer@qts.one>"
  assert_fails_with "a Co-authored-by: line is not allowed" "an agent email under another name is still checked"
  commit_msg "feat: a person under an agent's name

$STRANGER" "qtsone-developer <ibacalu@icloud.com>"
  assert_ok_with "skipped: not an agent account" "an agent name on a person's email is skipped"
  assert_fails_with "a Co-authored-by: line is not allowed" "agent-accounts replaces the default list" \
    AGENT_ACCOUNTS='ibacalu@icloud.com'

  # The PR body is checked only on a PR an agent account opened.
  commit_msg "feat: clean commit"
  local body=$'Adds the thing.\n\n'"$STRANGER"
  assert_ok_with "skipped: not an agent account" "a body co-author on a PR opened by the owner passes" \
    PR_AUTHOR=ibacalu PR_BODY="$body"
  assert_fails_with "PR body: a Co-authored-by: line is not allowed" "the same body on a PR opened by qtsone-developer fails" \
    PR_AUTHOR=qtsone-developer PR_BODY="$body"
  assert_fails_with "PR body: a Co-authored-by: line is not allowed" "the PR author login is matched case-insensitively" \
    PR_AUTHOR=QTSone-Reviewer PR_BODY="$body"
  assert_ok_with "skipped: not an agent account" "an empty pr-author skips the body check" \
    PR_AUTHOR='' PR_BODY="$body"

  # The squash makes the title the subject on main, so it decides the release; a title the
  # Angular analyzer cannot read, '!' included, ships nothing.
  local title
  for title in 'QTS-1: add x' 'security: x' 'feat!: x' 'Add x'; do
    assert_fails_with "not a Conventional Commits subject" "the PR title '$title' fails" PR_TITLE="$title"
  done
  assert_fails_with "fix(auth): refresh expired sessions (QTS-123)" "the title error gives a correct example" \
    PR_TITLE='Add x'
  for title in 'feat(ui): add x (QTS-1)' 'fix: x' 'chore(release): 1.2.3'; do
    assert_ok "the PR title '$title' passes" PR_TITLE="$title"
  done
  # Scoped like the body: the owner's and the dependency bots' titles are theirs to choose.
  local author
  for author in ibacalu 'renovate[bot]' 'dependabot[bot]'; do
    assert_ok_with "PR title ($author): skipped: not an agent account" "a $author PR title is not checked" \
      PR_AUTHOR="$author" PR_TITLE='Update dependency x to v2'
  done
  assert_ok "a title alone is something to check" \
    BASE_SHA="$(git -C "$REPO" rev-parse HEAD)" PR_TITLE='fix: x'

  # Configuration mistakes must be loud: each of these would otherwise pass a PR the rule
  # was meant to stop.
  assert_fails_with "must be fail or warn" "an unknown extra-coauthor-policy is an error" \
    EXTRA_COAUTHOR_POLICY=ignore
  assert_fails_with "agent-accounts lists no emails" "an empty agent-accounts list is an error, not 'skip everything'" \
    AGENT_ACCOUNTS='   '
  assert_fails_with "agent-logins lists no logins" "an empty agent-logins list is an error, not 'skip every body'" \
    AGENT_LOGINS='   '
  assert_fails_with "nothing to check" "an empty range with an empty body is an error" \
    BASE_SHA="$(git -C "$REPO" rev-parse HEAD)"
  assert_fails_with "fetch-depth" "a sha that is not present locally names the likely cause" \
    BASE_SHA=0123456789012345678901234567890123456789
  assert_fails_with "head-sha is empty" "a base without a head is an error" HEAD_SHA=''

  # First push of a branch: GitHub's all-zero `before` must check the head commit, not die.
  commit_msg "feat: first push on a new branch"
  assert_ok "an all-zero base-sha checks the head commit alone" \
    BASE_SHA=0000000000000000000000000000000000000000
  commit_msg "feat: first push, with a co-author

$STRANGER"
  assert_fails_with "a Co-authored-by: line is not allowed" "an all-zero base-sha still checks the head commit" \
    BASE_SHA=0000000000000000000000000000000000000000

  # A range, not just a tip: an offending commit in the middle of a PR must be caught.
  local range_base
  range_base="$(git -C "$REPO" rev-parse HEAD)"
  commit_msg "feat: one"
  commit_msg "feat: two, with a co-author

$STRANGER"
  commit_msg "feat: three"
  assert_fails_with "a Co-authored-by: line is not allowed" "every commit in the range is checked, not only the head" \
    BASE_SHA="$range_base"
  assert_fails_with "across 3 commit(s)" "the range failure reports all three commits as checked" \
    BASE_SHA="$range_base"

  if [[ $FAILURES -gt 0 ]]; then
    printf '\n%d attribution assertion(s) failed\n' "$FAILURES" >&2
    exit 1
  fi
  printf '\nAll attribution behaviour contracts hold\n'
}

main "$@"
