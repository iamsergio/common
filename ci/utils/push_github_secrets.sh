#!/bin/bash
# SPDX-FileCopyrightText: 2026 Sergio Martins
#
# SPDX-License-Identifier: MIT

# Stores GitHub Actions secrets in a repository, asking for their values.
#
# Usage: push_github_secrets.sh NAME...
#        push_github_secrets.sh --query
#   NAME...   ask for each secret's value, without echoing it, and store it with 'gh secret set'.
#             An empty answer skips that secret and keeps what is stored.
#   --query   list the secrets the repository has (names and dates; GitHub never returns values)
#
# The repository is the one the current directory belongs to: run it from the project's checkout.
#
# Needs the GitHub CLI (gh), logged in as someone with admin rights on the repository.
#
# Environment:
#   GH_SECRETS_REPO  owner/repo to use instead (default: taken from the 'origin' git remote)

set -euo pipefail

die() {
    echo "Error: $*" >&2
    exit 1
}

usage() {
    sed -n '/^# Stores/,/^$/s/^# \{0,1\}//p' "$0"
}

# Prints owner/repo from GH_SECRETS_REPO or the origin remote (git@github.com:o/r.git,
# https://github.com/o/r).
repo_slug() {
    if [ -n "${GH_SECRETS_REPO:-}" ]; then
        echo "$GH_SECRETS_REPO"
        return
    fi
    local url slug
    url=$(git remote get-url origin) || die "no 'origin' git remote; set GH_SECRETS_REPO=owner/repo"
    slug=$(printf '%s\n' "$url" | sed -E 's#^(git@|ssh://git@|https?://)[^/:]+[:/]##; s#(\.git)?/?$##')
    [[ $slug =~ ^[^/]+/[^/]+$ ]] || die "cannot get owner/repo from remote '$url'; set GH_SECRETS_REPO=owner/repo"
    echo "$slug"
}

query=0
names=()
for arg in "$@"; do
    case $arg in
        --query) query=1 ;;
        -h|--help) usage; exit 0 ;;
        -*) die "unknown option '$arg'" ;;
        *) names+=("$arg") ;;
    esac
done

if [ "$query" = 1 ]; then
    [ ${#names[@]} -eq 0 ] || die "--query takes no secret names"
elif [ ${#names[@]} -eq 0 ]; then
    usage >&2
    exit 1
fi

command -v gh >/dev/null 2>&1 || die "the GitHub CLI (gh) is needed"
slug=$(repo_slug)

if [ "$query" = 1 ]; then
    gh secret list --repo "$slug"
    exit 0
fi

[ -t 0 ] || die "asks for the values on a terminal; run it interactively"

echo "Storing GitHub Actions secrets in the GitHub repository $slug."
echo "Typing doesn't show. An empty value skips that secret and keeps what is stored."
for name in "${names[@]}"; do
    read -rsp "Value of $name: " value
    echo
    if [ -z "$value" ]; then
        echo "Skipped $name."
        continue
    fi
    # On stdin rather than --body, so that the value doesn't show in the process list.
    printf '%s' "$value" | gh secret set "$name" --repo "$slug"
done
