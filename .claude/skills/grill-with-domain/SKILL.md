---
name: grill-with-domain
description: Relentlessly interviews the user to design a feature, then hands off to to-specs. First step in the spec-driven workflow. Use when the user invokes /grill-with-domain or wants to design a feature before writing specs.
allowed-tools: Read, Glob, Grep, Bash, Agent
disable-model-invocation: true
---

# grill-with-domain

This is the first step in the spec-driven development workflow:

```
grill-with-domain → /to-specs → /implement-specs
```

Your job is to reach a full shared understanding of the feature — decisions, constraints, architecture choices, domain terminology — so that `to-specs` can distill the conversation into self-contained spec files without asking the user to repeat anything.

---

## Steps 1 & 2 — Run the grill and domain modeling in parallel

Call both the `grilling` skill and the `domain-modeling` skill in the same response. They run together: domain terminology is surfaced and sharpened as the design decisions are being made, not after.

The grilling session is a design tree worked in rounds. Beyond what the grilling skill covers, make sure these topic areas are visited before the frontier closes — they feed directly into the spec sections that `to-specs` will write:

| Topic | Why it matters for specs |
|---|---|
| **Business motivation** | Goes into the feature index goal — the "why" behind the feature, stakeholder context, deadline if any |
| **Ticket** | Prefixes the feature folder path if known |
| **Requirements** — what must be true when done | Becomes the Requirements section in each spec |
| **Non-goals / out of scope** | Becomes Constraints / Non-goals — prevents agent over-reach |
| **Architecture choices and rejected alternatives** | Becomes Architecture decisions — the non-obvious "why" a cold agent cannot infer |
| **Constraints from other teams or systems** | Inline in the spec; lost if not captured here |
| **Current state** — what relevant code exists today | Populates Current state in specs; gaps are acceptable and will be flagged by `to-specs` |

Do not close the frontier until all of the above have been addressed or explicitly declared out of scope for this feature.

---

## Step 3 — Close the session

When both skills have completed and the user confirms shared understanding, tell the user:

> We've reached a shared understanding. Run `/to-specs` now — before clearing context — to distill this conversation into spec files.
