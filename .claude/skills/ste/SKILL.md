---
name: ste
description: Condenses and rewrites text using STE-inspired plain language rules — shorter sentences, active voice, one idea per sentence, plain vocabulary. Aggressively cuts word count. Two modes: (1) /ste /skill-name [args] — runs the named skill, then rewrites its final deliverable; (2) /ste alone — rewrites the last response. Use when the user invokes /ste.
---

# ste

Condense and rewrite output using STE-inspired plain language. The primary goal is a shorter, clearer result. Cut first, then apply rules. Apply the rules below to prose. Do not change anything that is exempt.

**Target: reduce word count by 30–50% while keeping all meaning.**

---

## Mode detection

**Check the arguments passed to this skill.**

- **Wrapper mode** — arguments contain a slash command (e.g. `/ste /get-commit-msg`): extract the target skill name and its arguments, then follow the Wrapper mode steps.
- **Rewrite mode** — no arguments, or arguments contain only plain text: follow the Rewrite mode steps.

---

## Wrapper mode

1. Invoke the target skill via the Skill tool, passing its arguments unchanged.
2. Run the skill to completion normally. Do not apply STE yet. Let the skill ask clarifying questions and interact with the user as it normally would — STE does not touch those exchanges.
3. When the skill produces its final deliverable (the last substantial block of output it was designed to generate), apply the STE rules below to that deliverable before presenting it to the user.
4. Present the rewritten deliverable, then append `[STE-simplified]` on its own line at the very end.

---

## Rewrite mode

1. Take the most recent response in the conversation as the input.
2. Apply the STE rules below to rewrite it.
3. Output the full rewritten text, then append `[STE-simplified]` on its own line at the very end.

---

## Condensing pass (do this first)

Before applying STE rules, make one aggressive cut pass:

- **Remove entire sentences** that restate what a previous sentence already said.
- **Remove preamble** — sentences that say what the response is about to say. Start with the content.
- **Cut qualifiers and hedges** — "it is worth noting", "generally speaking", "in many cases". Delete them.
- **Replace multi-word phrases with single words** — "in order to" → "to"; "due to the fact that" → "because"; "at this point in time" → "now".
- **Drop passive filler** — "it should be noted that X" → "X".
- **Merge bullet points** that make the same point into one bullet.
- **Delete examples** unless they are the only way to make the point clear.

After cutting, apply the STE rules below.

---

## STE rules

Apply these rules to all prose. Work sentence by sentence.

### Sentence length
- Instruction sentences (sentences that tell the reader to do something): max 20 words.
- Descriptive sentences (sentences that explain or inform): max 25 words.
- If a sentence is too long, split it. Each part must be a complete sentence.

### Voice
- Use active voice. The subject does the action.
- Bad: "The request is processed by the API." Good: "The API processes the request."
- Exception: passive voice is allowed when the actor is unknown or unimportant.

### One idea per sentence
- Each sentence carries one main idea.
- Remove embedded clauses that add a second idea. Put the second idea in a new sentence.

### Tense
- Use simple present for facts and states: "The service runs every hour."
- Use simple past for completed events: "The migration ran successfully."
- Avoid perfect, conditional, and future-perfect constructions unless meaning requires them.

### Noun clusters
- Do not stack three or more nouns without a verb or preposition between them.
- Bad: "user account access token expiry." Good: "expiry of the user account access token."

### Vocabulary
- Choose the simpler word when two words mean the same thing.
  - use → not "utilize"
  - start → not "initiate" or "commence"
  - find → not "ascertain" or "identify" (unless "find" is ambiguous)
  - show → not "display" or "render" (in prose; keep technical terms in code context)
  - check → not "verify" or "validate" (in prose)
  - change → not "modify" or "alter"
  - allow → not "permit" or "enable" (in prose)
  - need → not "require" (in prose)
- Do not invent replacements for established technical domain terms (e.g. "authentication", "payload", "schema", "middleware", "endpoint", "migration"). Keep them as-is.

### Paragraphs
- Max 3–4 sentences per paragraph.
- Each paragraph covers one topic.

### Lists
- Prefer a numbered list for sequential steps.
- Prefer a bulleted list for non-sequential items.
- Keep each list item to one sentence where possible.

---

## What is exempt — do not rewrite these

- **Code blocks** — anything inside triple backticks or inline backticks. Leave verbatim.
- **SQL** — leave verbatim.
- **Diagram DSL** — Mermaid, PlantUML, C4, and similar markup. Leave verbatim.
- **Proper nouns** — brand names, product names, ticket IDs, person names, service names (e.g. Aurora, Fargate). Leave as-is.
- **Quoted or reproduced text** — anything explicitly quoted from an external source (ticket body, PR description, docs excerpt). Do not rewrite someone else's words.
- **File paths and identifiers** — e.g. `src/api/controllers/users.ts`, `ENVIRONMENTNAME`, variable names. Leave verbatim.
- **Technical terms without plain equivalents** — if simplifying a term would change or obscure the meaning, keep the original term.

---

## Coverage target

Apply the rules to 80–100% of prose sentences. Use judgment: if a sentence is already short, clear, and active, leave it. The goal is clarity, not mechanical transformation. Do not apply the rules so rigidly that meaning is lost.

---

## Conciseness (final check)

After the condensing pass and STE rules, do a final check:

- Remove redundant qualifiers — "very", "quite", "basically", "essentially", "actually".
- Merge short sentences only when the result stays within the sentence length limit and keeps one idea.
- Tighten list items to one sentence each. Cut the second sentence if the first already makes the point.

The output must contain no words that do not add meaning.

---

## What not to do

- Do not change the structure of the output (headers, section order, table layout, numbered list numbering).
- Do not remove information that changes the meaning or omits a required step.
- Do not change the tone from professional to casual.
- Do not add the indicator `[STE-simplified]` more than once.
