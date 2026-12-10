---
name: get-commit-msg
description: Analyzes uncommitted and staged changes in the working tree and generates a commit message without committing. Use when the user invokes /get-commit-msg, or asks to generate a commit message, create a commit summary, or draft a commit for pending changes.
allowed-tools: Bash, Read
---

# get-commit-msg

Scan all uncommitted and staged changes in the working tree, then generate a well-formed commit message that can be used directly or adapted by the user. Do **not** create the commit — only output the message.

## What to do

1. Gather the scope of changes in the working tree:
   - `git diff HEAD` — all changes (staged and unstaged) relative to HEAD
   - `git status --short` — which files are modified, added, deleted, or untracked
   - `git diff --cached` — staged changes only (if relevant)
   - Only read the modified source files if the diff alone does not make intent clear

2. Identify the ticket number from the current branch name by extracting the leading `WORD-NUMBER` pattern (e.g. a branch named `ABC-123-some-feature` yields `ABC-123`). If the branch name contains no such pattern, omit the ticket reference entirely — do not look for it elsewhere.

3. Understand what the changes accomplish and *why*, not just which lines moved

4. If there are both staged and unstaged changes, focus on the staged changes as those are intended for commit. Mention unstaged changes only if they are relevant context.

5. Produce a commit message in the format below, wrapped in a fenced code block for easy copying:

## Output format

A well-formed commit message consists of:
- **First line**: subject (50 chars max, imperative mood, no period). Prefix with the ticket ID if one was found in the branch name; omit otherwise.
- **Blank line**
- **Body**: (optional, but include if the change needs context) 1–3 short paragraphs explaining *why* the change was made and what it accomplishes. Keep each paragraph to 1–3 sentences. Describe intent and behavior, not line-by-line diffs.

### Examples

**Simple change** (one-liner fix, config tweak, small refactor):
````
TICKET-42: Fix off-by-one error in pagination helper
````

**Moderate change** (single concern, but needs context):
````
TICKET-87: Cache user preferences at login instead of per-request

Move preference loading from each API call into the login flow. This reduces database reads on hot paths and ensures preferences are consistent throughout the session.
````

**Complex change** (multiple concerns, new behavior):
````
TICKET-213: Add rate limiting to public search endpoint

Introduce a sliding-window rate limiter on the public search API to prevent abuse. Requests exceeding the limit receive a 429 with a Retry-After header.

The limiter uses Redis for distributed state and falls back to in-memory counts if Redis is unavailable. Limits are configurable per environment via feature flags.
````

## Style rules

- **Subject line**: Imperative mood ("Add", "Fix", "Refactor", not "Added", "Fixed", "Refactoring"). 50 chars max. If a ticket ID was found, place it first; otherwise start directly with the verb.
- **Body**: Explain *why* and *what*, not *how* (the diff shows how). Use 1–3 short paragraphs; leave business value to the ticket tracker.
- **Scale to change size**: Trivial changes get no body; small changes get one sentence or short paragraph; complex changes get multiple focused paragraphs.
- **Describe behavior and intent**, not line-by-line diffs.
- **If no staged or uncommitted changes exist**, say so instead of inventing content.
- **Never include unrelated changes** — if both staged and unstaged changes exist, focus on staged unless the user indicates otherwise.
