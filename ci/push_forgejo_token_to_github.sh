#!/bin/bash
# SPDX-FileCopyrightText: 2026 Sergio Martins
#
# SPDX-License-Identifier: MIT

# Stores a Forgejo user and access token as GitHub Actions secrets, for CI that clones from a Forgejo
# server over HTTPS (https://${FORGEJO_USERNAME}:${FORGEJO_TOKEN}@host/owner/repo.git).
#
# Usage: push_forgejo_token_to_github.sh [--query]
#   (no option)  ask for FORGEJO_USERNAME and FORGEJO_TOKEN and store them
#   --query      list the secrets the repository has
#
# The repository is the one the current directory belongs to: run it from the project's checkout.
# The token needs read access to the repositories CI clones. See utils/push_github_secrets.sh.

set -euo pipefail

secrets="$(dirname "$0")/utils/push_github_secrets.sh"

case ${1:-} in
    "")
        echo "FORGEJO_USERNAME is your user on the Forgejo server, FORGEJO_TOKEN an access token of"
        echo "that user with read access to the repositories CI clones."
        exec "$secrets" FORGEJO_USERNAME FORGEJO_TOKEN ;;
    --query) exec "$secrets" --query ;;
    -h|--help) sed -n '/^# Stores/,/^$/s/^# \{0,1\}//p' "$0" ;;
    *) echo "Error: unknown argument '$1'" >&2; exit 1 ;;
esac
