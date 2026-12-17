#!/usr/bin/env bash
#
# Keeps co-author and vendor attribution out of the history agents write. A commit by an agent
# account and the body of a pull request it opened carry no `Co-authored-by:` line and no vendor
# attribution line. The title of that pull request is a Conventional Commits subject, because the
# squash makes it the release subject. Commits and pull requests by anyone else are skipped.
#
# ⚠️ Scope is decided by author email (`%ae`), never by name: `%an` is free text, so a name
# allowlist could be dodged by renaming, while setting an agent email only opts into checks.
#
# ⚠️ The checks run before the merge because the lines this rejects are written by tooling,
# not by a person who can be asked to amend. Once such a line lands on `main` it is in the
# published history for good.
#
# ⚠️ Written for bash 3.2 (no `mapfile`, no associative arrays, no `${var,,}`) so the same
# script and its tests run on a macOS workstation as well as on a runner. Keep it that way:
# a bash 4 builtin here is only caught when someone runs the tests locally.

set -euo pipefail

# Keeps tr's character classes and every comparison below off the runner's locale.
export LC_ALL=C

# Lines that mean a vendor claimed authorship, matched as literal substrings anywhere in the
# message rather than only in a trailer, because the Claude Code footer is prose, not a
# trailer, and the anthropic address also arrives as the email half of someone else's line.
VENDOR_NEEDLES=(
  'noreply@anthropic.com'
  'Generated with [Claude Code]'
)

# The address of a retired `qts-<agent>` GitHub App. In a variable because bash 3.2 and 5
# disagree on quoting a regex literal after `=~`.
RETIRED_AGENT_EMAIL_RE='^[0-9]+\+qts-[a-z]+\[bot\]@users\.noreply\.github\.com$'

# The one definition of a title semantic-release's Angular analyzer reads.
TITLE_PATTERN_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/pr-title.ere"

# GitHub sends this as `before` for the first push of a branch: there is no range to walk.
ZERO_SHA="0000000000000000000000000000000000000000"

fatal() {
  printf 'ERROR: %s\n' "$1" >&2
  exit 1
}

ERRORS=0
WARNINGS=0

# ::error:: / ::warning:: go to stdout: that is where GitHub reads workflow commands from,
# and it is also what the behaviour tests grep.
emit_error() {
  printf '::error::%s\n' "$1"
  ERRORS=$((ERRORS + 1))
}

emit_warning() {
  printf '::warning::%s\n' "$1"
  WARNINGS=$((WARNINGS + 1))
}

trim() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

lower() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]'
}

# A global is how a bash 3.2 function returns a list.
PARSED_LIST=()
parse_list() {
  PARSED_LIST=()
  local line entry
  while IFS= read -r line; do
    entry="$(trim "$line")"
    [ -n "${entry}" ] || continue
    PARSED_LIST+=("${entry}")
  done <<< "${1:-}"
}

# Case-insensitive: emails and GitHub logins both are.
list_contains() {
  local needle
  needle="$(lower "$1")"
  shift
  local item
  for item in "$@"; do
    [ "$(lower "${item}")" = "${needle}" ] || continue
    return 0
  done
  return 1
}

# GitHub appends the branch author's identity to a squash when someone else merges. Accept only
# the shared account names or an agent's git author name, paired with an agent-account email.
is_github_agent_author() {
  local name="$1" email="$2"
  list_contains "${email}" "${AGENT_ACCOUNT_LIST[@]}" || return 1
  case "${name}" in
    qtsone-developer | qtsone-reviewer | *' (QTS agent)') return 0 ;;
  esac
  return 1
}

# Commits written while every agent commit named its agent carry `<Name>` alone or with the
# address of that agent's app. A push to `main` can bring such commits in, and published history
# cannot be amended.
is_retired_agent() {
  local name="$1" email="$2"
  [ -n "${name}" ] || return 1
  [ -z "${email}" ] || [[ "${email}" =~ ${RETIRED_AGENT_EMAIL_RE} ]]
}

# The first word decides, because tooling adds a model name after it. Without this a vendor
# trailer with no address would pass on `main` as a retired agent's.
is_vendor_name() {
  case "$(lower "$1")" in
    claude | 'claude '* | codex | 'codex '*) return 0 ;;
  esac
  return 1
}

CHECK_LABEL=""
CHECK_ERRORS=0
CHECK_RESULT=""

add_result() {
  case "; ${CHECK_RESULT}; " in
    *"; $1; "*) return 0 ;;
  esac
  if [ -n "${CHECK_RESULT}" ]; then
    CHECK_RESULT="${CHECK_RESULT}; $1"
  else
    CHECK_RESULT="$1"
  fi
}

target_error() {
  emit_error "${CHECK_LABEL}: $1"
  CHECK_ERRORS=$((CHECK_ERRORS + 1))
  add_result "$2"
}

target_warning() {
  emit_warning "${CHECK_LABEL}: $1"
  add_result "warned: $2"
}

# Inspects one commit message or PR body. Sets CHECK_RESULT for the summary row the caller
# appends.
check_message() {
  CHECK_LABEL="$1"
  CHECK_ERRORS=0
  CHECK_RESULT=""
  local message="$2"
  local line trimmed value name email is_vendor needle

  while IFS= read -r line; do
    is_vendor=0
    for needle in "${VENDOR_NEEDLES[@]}"; do
      if [[ "${line}" == *"${needle}"* ]]; then
        target_error "vendor attribution is not allowed: ${line}" "vendor attribution"
        is_vendor=1
        break
      fi
    done
    # A vendor trailer is one line to remove, so it is one error.
    [ "${is_vendor}" -eq 0 ] || continue

    trimmed="$(trim "${line}")"
    case "$(lower "${trimmed}")" in
      co-authored-by:*) ;;
      *) continue ;;
    esac

    value="$(trim "${trimmed#*:}")"
    name="${value}"
    email=""
    case "${value}" in
      *'<'*)
        name="$(trim "${value%%<*}")"
        email="${value#*<}"
        email="$(lower "$(trim "${email%%>*}")")"
        ;;
    esac

    if is_vendor_name "${name}"; then
      target_error "vendor attribution is not allowed: ${line}" "vendor attribution"
    elif [ "${MAIN_PUSH}" = true ] && is_retired_agent "${name}" "${email}"; then
      target_warning "retired agent co-author: ${trimmed}" "retired agent co-author"
    elif [ "${MAIN_PUSH}" = true ] && [ "${POLICY}" = warn ] \
      && is_github_agent_author "${name}" "${email}"; then
      target_warning "GitHub-appended agent-account co-author: ${trimmed}" "GitHub-appended co-author"
    else
      target_error "a Co-authored-by: line is not allowed, remove it: ${trimmed}" "co-author line"
    fi
  done <<< "${message}"

  if [ "${CHECK_ERRORS}" -gt 0 ]; then
    CHECK_RESULT="fail: ${CHECK_RESULT}"
  elif [ -z "${CHECK_RESULT}" ]; then
    CHECK_RESULT="pass"
  else
    CHECK_RESULT="pass (${CHECK_RESULT})"
  fi
}

ROWS=""
add_row() {
  ROWS="${ROWS}| $1 | $2 | $3 |
"
}

# An empty allowlist would skip every commit and pass everything, silently.
parse_list "${AGENT_ACCOUNTS:-}"
[ "${#PARSED_LIST[@]}" -gt 0 ] || fatal "agent-accounts lists no emails — refusing to skip every commit"
AGENT_ACCOUNT_LIST=("${PARSED_LIST[@]}")

parse_list "${AGENT_LOGINS:-}"
[ "${#PARSED_LIST[@]}" -gt 0 ] || fatal "agent-logins lists no logins — refusing to skip every PR body"
AGENT_LOGIN_LIST=("${PARSED_LIST[@]}")

POLICY="$(trim "${EXTRA_COAUTHOR_POLICY:-fail}")"
case "${POLICY}" in
  fail | warn) ;;
  *) fatal "extra-coauthor-policy must be fail or warn, got '${POLICY}'" ;;
esac

base_sha="$(trim "${BASE_SHA:-}")"
head_sha="$(trim "${HEAD_SHA:-}")"
pr_body="${PR_BODY:-}"
pr_title="${PR_TITLE:-}"
pr_author="$(trim "${PR_AUTHOR:-}")"
MAIN_PUSH=false
[ -n "${pr_author}" ] || MAIN_PUSH=true

[ -s "${TITLE_PATTERN_FILE}" ] || fatal "cannot read the PR title pattern from ${TITLE_PATTERN_FILE}"
title_re="$(cat "${TITLE_PATTERN_FILE}")"

pr_by_agent=false
if [ -n "${pr_author}" ] && list_contains "${pr_author}" "${AGENT_LOGIN_LIST[@]}"; then
  pr_by_agent=true
fi

if [ -n "${base_sha}" ] && [ -z "${head_sha}" ]; then
  fatal "base-sha is set but head-sha is empty — the range to check is undefined"
fi

commits=""
if [ -n "${head_sha}" ]; then
  git rev-parse --git-dir >/dev/null 2>&1 || fatal "not inside a git repository — the action needs a checkout"
  if [ -z "${base_sha}" ] || [ "${base_sha}" = "${ZERO_SHA}" ]; then
    # First push of a branch: GitHub's `before` is all zeros, so `${base}..${head}` would
    # die on `bad object` exactly when a new branch appears. Check the pushed commit alone.
    commits="$(git rev-list -n 1 "${head_sha}")"
  elif ! commits="$(git rev-list "${base_sha}..${head_sha}" 2>&1)"; then
    fatal "cannot walk ${base_sha}..${head_sha}: ${commits} — check out with fetch-depth: 0 so both ends are present"
  fi
fi

# A check that inspected nothing and reported success is worse than no check: it reads as a
# green tick on a PR whose range or body never reached the script.
if [ -z "${commits}" ] && [ -z "$(trim "${pr_body}")" ] && [ -z "$(trim "${pr_title}")" ]; then
  fatal "nothing to check: the commit range, pr-body and pr-title are all empty"
fi

commit_count=0
skipped_count=0
while IFS= read -r sha; do
  [ -n "${sha}" ] || continue
  commit_count=$((commit_count + 1))
  author="$(git log -1 --format='%an <%ae>' "${sha}")"
  if ! list_contains "$(git log -1 --format='%ae' "${sha}")" "${AGENT_ACCOUNT_LIST[@]}"; then
    skipped_count=$((skipped_count + 1))
    printf '%s (%s): skipped: not an agent account\n' "${sha}" "${author}"
    add_row "\`${sha:0:9}\`" "${author}" "skipped: not an agent account"
    continue
  fi
  check_message "${sha}" "$(git log -1 --format='%B' "${sha}")"
  add_row "\`${sha:0:9}\`" "${author}" "${CHECK_RESULT}"
done <<< "${commits}"

body_checked=0
if [ -n "$(trim "${pr_body}")" ]; then
  if [ "${pr_by_agent}" = "true" ]; then
    body_checked=1
    check_message "PR body" "${pr_body}"
    add_row "PR body" "${pr_author}" "${CHECK_RESULT}"
  else
    printf 'PR body (%s): skipped: not an agent account\n' "${pr_author:-no PR author}"
    add_row "PR body" "${pr_author:-—}" "skipped: not an agent account"
  fi
fi

title_checked=0
if [ -n "$(trim "${pr_title}")" ]; then
  if [ "${pr_by_agent}" = "true" ]; then
    title_checked=1
    if [[ "${pr_title}" =~ ${title_re} ]]; then
      add_row "PR title" "${pr_author}" "pass"
    else
      emit_error "PR title: '${pr_title}' is not a Conventional Commits subject, so semantic-release ships nothing from it. It must match ${title_re}, e.g. 'fix(auth): refresh expired sessions (QTS-123)'. A breaking change is a 'BREAKING CHANGE:' paragraph in the body, not '!'."
      add_row "PR title" "${pr_author}" "fail: not a Conventional Commits title"
    fi
  else
    printf 'PR title (%s): skipped: not an agent account\n' "${pr_author:-no PR author}"
    add_row "PR title" "${pr_author:-—}" "skipped: not an agent account"
  fi
fi

{
  printf '### Attribution check\n\n'
  printf '| Target | Author | Result |\n'
  printf '| --- | --- | --- |\n'
  printf '%s' "${ROWS}"
} >> "${GITHUB_STEP_SUMMARY:-/dev/stdout}"

if [ "${ERRORS}" -gt 0 ]; then
  printf 'attribution failed: %d error(s) across %d commit(s), %d PR body and %d PR title\n' \
    "${ERRORS}" "${commit_count}" "${body_checked}" "${title_checked}" >&2
  exit 1
fi

printf 'attribution ok: %d commit(s) (%d skipped: not an agent account), %d PR body and %d PR title checked, %d warning(s)\n' \
  "${commit_count}" "${skipped_count}" "${body_checked}" "${title_checked}" "${WARNINGS}" >&2
