---
name: implement-specs
description: "Implements specs from a feature folder produced by to-specs. Reads the feature index, runs specs strictly in order, one minimalist-implementer agent per spec."
allowed-tools: Read, Glob, Grep, Bash, Edit, Write, Agent
disable-model-invocation: true
---

You have been given a feature folder containing specs produced by the `to-specs` skill. Each spec is self-contained and has all the information a single minimalist-implementer agent needs to execute it.

---

## Input

The user provides one of:
- **A feature folder** — `specs/<feature>/` — run all specs in that folder in order.
- **A single spec file** — `specs/<feature>/NN-<slug>.md` — run only that spec.

---

## Steps

### 1 — Read the feature index

Read `specs/<feature>/README.md`. It contains:
- The business motivation behind the feature.
- The ordered list of specs.
- Feature-wide constraints that apply to every spec.

If no README.md exists, sort the spec files by numeric prefix to determine run order.

### 2 — Identify gaps (optional exploration)

Scan each spec's `## Current state` section. If any entry says *"Not discussed in grill — exploration agent will discover"*, or if the `## References` section names files you haven't read, spawn a single **exploration subagent** before any implementation begins.

The exploration subagent must:
- Read every file listed in the `## References` sections across all specs.
- Investigate every gap flagged in `## Current state`.
- Save a single markdown notes file to the session scratchpad (outside the repo) so all subsequent agents can read it.
- Return the scratchpad path.

Skip this step if no gaps or unread references exist.

### 3 — Run specs strictly in order

For each spec file, in numeric prefix order:

**a. Check the `depends-on` frontmatter.** If present, confirm the named spec's `status` is `done` before proceeding. (When running a full folder sequentially this will always be true; it is a safety check.)

**b. Spawn one minimalist-implementer subagent.** Pass it:
- The full content of the spec file.
- The feature-wide constraints from the README.
- The scratchpad notes path (if an exploration subagent ran).

The subagent implements everything in the spec — code, tests, migrations — and reports done. Wait for it to complete before starting the next spec.

**c. Mark the spec done.** After the subagent reports success, update the spec file's frontmatter:

```yaml
---
status: done
completed: <YYYY-MM-DD>
depends-on: ...   # unchanged
---
```

### 4 — Report

List each spec that was run and whether it completed successfully. If a subagent failed, report what it reported and stop — do not proceed to the next spec.
