---
name: domain-modeling
description: Build and sharpen the project's domain model. Use when discussing domain terminology or business rules, or writing/editing the glossary or any business doc.
allowed-tools: Read
---

# Domain Modeling

## Setup

Read `.claude/skills/domain-modeling/CONFIG.md` before doing anything else. It defines the project-specific docs root, glossary path, decision tree location, and file structure.

Handle the three cases:

1. **CONFIG.md does not exist** — Tell the user the config is missing and offer to create it together. Invoke `/grilling` to ask pointed questions about their docs structure (where docs live, whether they have a glossary, how they organise concept-specific vs. entity-specific content, etc.). Once answers crystallise, write the CONFIG.md together with the user, then continue.

2. **CONFIG.md exists but is empty** — the project has opted out of domain modeling. Do nothing and do not continue.

3. **CONFIG.md exists and has content** — read it and use whatever it defines. Continue as normal.

## Concepts

There are two kinds of domain files:

- **Glossary** — one file, canonical terms only. Nothing else.
- **Business documents** — every other file under the docs root. Each describes one concept, lifecycle, or process at the business level.

To decide *which* file a fact belongs in, follow the decision tree defined in CONFIG.md: a canonical term → the glossary; everything else → the appropriate business doc under the docs root.

Create files lazily: only when you have something to write. If the right concept doc doesn't exist yet, create it when the first durable fact about it is resolved.

Actively build and sharpen the project's domain model as you design. This is the *active* discipline: challenging terms, inventing edge-case scenarios, and writing the glossary and business docs down the moment a decision crystallises. (Merely *reading* the docs for vocabulary is not this skill: that's a one-line habit any skill can do. This skill is for when you're changing the model, not just consuming it.)

## During the session

### Challenge against the glossary and the business docs

When the user uses a term that conflicts with the existing language in the glossary, call it out immediately. "Your glossary defines X as Y, but you seem to mean Z. Which is it?"

Do the same against the business docs. When the user states a rule that contradicts an existing domain doc, surface it: "That doc says X, but you just described Y. Which is right?"

### Sharpen fuzzy language

When the user uses vague or overloaded terms, propose a precise canonical term. "You're using 'X' — do you mean A or B? Those are different things in this model."

### Discuss concrete scenarios

When domain relationships are being discussed, stress-test them with specific scenarios. Invent scenarios that probe edge cases and force the user to be precise about the boundaries between concepts.

### Cross-reference with code

When the user states how something works, check whether the code agrees. If you find a contradiction, surface it: "The code does X, but you just said Y is possible. Which is right?"

### Update the docs inline

When a fact is resolved, write it down right there — don't batch these up. Capture them as they happen:

- A resolved **term** → update the glossary.
- A resolved **business rule, lifecycle, or process fact** → update the relevant business doc.

Both must stay at the business level — *what* the product does, not *how* the code implements it. The glossary is a glossary and nothing else: do not treat it as a spec, a scratch pad, or a repository for implementation decisions. Business docs describe behaviour, not code.
