---
name: to-specs
description: Distills the current grill-with-domain conversation into decomposed spec files. Presents a decomposition recap for confirmation, then writes the files. Invoke at the end of a grill session, before clearing context. Stops before implementing.
allowed-tools: Read, Glob, Grep, Bash, Edit, Write
disable-model-invocation: true
---

# to-specs

Distill what was settled in the grill conversation into spec files. **Do not interview the user.** The design work already happened; this skill captures it.

The only planned pause is a single confirmation in Phase 1. After that, write the files. The one exception: if a spec needs a detail the grill never settled, **stop and ask** rather than inventing it.

---

## Phase 0 — Derive scope from context

Derive everything from the current conversation.

**Derive:**
- **Feature name** — a short kebab-case slug describing the feature (e.g. `user-export-csv`)
- **Ticket number** — if the grill mentioned a ticket id prefix the folder with it
- **Folder path** — `specs/<feature>/` or `specs/<ticket-id>-<feature>/` if a ticket was mentioned

**Guard against clobbering:** check whether the target folder already exists. If it does, stop and tell the user — name the collision and let them decide (overwrite, pick a new slug, or abort). Never overwrite silently.

**Refuse if the conversation is too thin:** a spec captures a design, it does not invent one. If the conversation never settled at least one concrete approach or decision, say so and stop:

> This conversation discussed the problem but never settled on an approach. I'd be inventing the design, not capturing it. Tell me the direction and I'll spec it.

---

## Phase 1 — Decompose, recap, confirm

### Step 1 — Determine the specs

Decide how many specs to write and what each covers. Apply these rules:

- **One minimalist-implementer agent executes each spec independently** — scope each spec to what one focused agent can complete without coordinating with others.
- **Split on real seams** — split when two units can be implemented and reviewed independently. If splitting creates cross-spec coupling, merge instead.
- **Keep implementation with its tests** — unit tests belong in the same spec as the code they test.
- **Merge tightly-coupled files** — files that share types, identifiers, or contracts belong in one spec.
- **Absorb thin scaffolding** — a step that is only a config file or single command folds into the first spec that builds on it.
- **Aim for the minimum number of specs** that preserves real seams.

Assign each spec:
- A **domain-action slug** — what it achieves, not the layer (e.g. `create-audit-log-entry`, not `db-migration`)
- A **numeric prefix** that encodes run order (`01`, `02`, …)
- A **one-line description** of what it covers

### Step 2 — Recap, then pause for confirmation

Present:

```
Feature folder: specs/<folder>/
Complexity: Small / Medium / Large

Specs (run in order):
  01-<slug>.md — <one-line description>
  02-<slug>.md — <one-line description>

Feature-wide constraints:
  - <anything that applies to every spec in this feature>
```

Then **stop and wait.** This is the only planned pause.

- If the user **approves**, go to Phase 2.
- If the user **corrects** you, fold in the correction and recap again. Repeat until approved.

---

## Phase 2 — Write the files

Write all files inline — do not delegate to a subagent. The decomposition quality depends on the full grill context you hold right now.

### Step 1 — Write the feature index

Write `specs/<feature>/README.md`:

```markdown
# <TICKET-NUMBER: >Feature Name

<2–4 sentences: what this feature does, why it exists, the business motivation or stakeholder context.
This is the reasoning behind the feature — not a summary of the specs.>

## Specs (run in order)
1. [01-<slug>.md](01-<slug>.md) — <one-line description>
2. [02-<slug>.md](02-<slug>.md) — <one-line description>

## Feature-wide constraints
- <constraint that applies to every spec in this feature; omit section if none>
```

Keep the index small. Agents read it once to orient; it must not duplicate what is in the individual specs.

### Step 2 — Write each spec file

Write `specs/<feature>/NN-<domain-action-slug>.md` for each spec:

```markdown
---
status: pending
depends-on: <NN-filename.md>   # omit this line entirely if no dependency
---

# <domain-action-slug>

**Goal**: short summary — what this spec achieves and why.

## Domain
3–5 terms used in this spec that an agent reading cold might misread. One sentence each.
Inline — do not reference docs/.

## Current state
What exists in the codebase today that this spec changes or extends.
Distill from the grill transcript where it was discussed.
For anything not discussed, write: "Not discussed in grill — exploration agent will discover."

## Requirements
Numbered list of what must be true when this spec is complete.

## Constraints / Non-goals
What not to do, and why. Source: decisions settled in the grill.

## Architecture decisions
Non-obvious choices settled during the grill — rejected alternatives, agreed patterns,
the "why" behind a constraint. If a fact is the reason for a decision, state both inline.

## References
File paths, schema names, domain doc links — derivable facts the agent should read.
Only include what the agent would not easily find on its own.
```

**Content rules:**
- **Inline** anything a cold agent cannot find by reading the repo: rejected alternatives, agreed constraints, non-obvious why's.
- **Reference** anything that already exists in the repo: file paths, schema, existing patterns.
- **Exception**: if a fact is the reason for a decision, inline both.
- Do **not** read `docs/` to populate references unless the grill explicitly pointed there.

**Stop on assumptions:** if a spec needs a detail the grill never settled, stop and ask the user for that specific point. Do not invent it.

### Step 3 — Report

List the files written and one sentence per file describing what it covers. The skill ends here — no branching or implementation.

---

## Guardrails

- **No interview** — synthesize from the grill conversation. A targeted question to resolve an undiscussed detail is not an interview.
- **Recap gate** — the Phase 1 confirmation is the only planned pause. Corrections re-trigger it.
- **Stop on assumptions** — whenever a spec needs a detail the grill never settled, stop and ask. Do not invent it, default it, or mark it as open and continue.
- **No clobber** — if the target folder exists, stop and let the user decide.
- **Refuse when too thin** — if no concrete approach was settled, say so and stop.
 **No docs/ reading** unless the grill explicitly pointed there.
- **Write inline** — do not delegate to a subagent.
- **No commits, pushes, or branch creation.**
- **No implementation** — this skill produces specs only.
