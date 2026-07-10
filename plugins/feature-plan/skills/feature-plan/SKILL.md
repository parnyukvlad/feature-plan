---
name: feature-plan
version: 1.0.0
description: |
  One-command feature-planning pipeline that chains three gstack skills in strict order:
  office-hours (shape the idea) → grill-with-docs (stress-test the plan against your
  project's own domain language and update its context docs / ADRs) → autoplan (full
  CEO → Design → Eng → DX review). Use when you have a NEW FEATURE IDEA and say
  "plan this feature", "feature-plan", or want the office-hours → grill → review
  sequence in one go.
triggers:
  - feature-plan
  - plan this feature
  - plan a feature
allowed-tools:
  - Read
  - Write
  - Edit
  - Bash
  - Grep
  - Glob
  - AskUserQuestion
  - Skill
---

# /feature-plan — Feature Planning Pipeline

Rough idea in, reviewed plan out. Three phases, strict order. Each builds on the previous.
This skill exists so the **grill-with-docs** step (domain-language stress-test) is never
skipped between ideation and architecture review.

## Prerequisites

This is a thin **wrapper** — it does no planning of its own. It composes three gstack
skills by reading their files from disk and following them inline. You need these
installed under `~/.claude/skills/`:

- `office-hours` — Phase 1 (idea shaping)
- `grill-with-docs` — Phase 2 (domain stress-test) + its `CONTEXT-FORMAT.md` / `ADR-FORMAT.md`
- `autoplan` (or `plan-eng-review`) — Phase 3 (review)

If a required skill isn't found, tell the user which prerequisite is missing instead of
guessing your way through the phase.

> Why a wrapper and not an edit to those skills: tool-managed skill files get overwritten
> on upgrade. This wrapper lives in its own repo / your `~/.claude/skills/` and survives,
> composing the others the same way `autoplan` composes its review skills.

## Phase 0: Intake

State the feature idea back in one sentence. Then ask the user (AskUserQuestion) which
phases to run — default is all three:
- Skip Phase 1 if a design doc already exists or the idea is already well-shaped.
- Phase 2 (grill) is the reason this skill exists — only skip if the user explicitly says so.

## Phase 1: Shape the idea — office-hours

Read `~/.claude/skills/gstack/office-hours/SKILL.md` (fallback `~/.claude/skills/office-hours/SKILL.md`).
Follow it at full depth, **skipping** its Preamble, Telemetry, AskUserQuestion-Format,
and "Step 0 / base branch" sections (housekeeping, not needed here).

Output: a design doc (office-hours writes it under `~/.gstack/projects/<slug>/`). Carry the
problem statement and chosen direction forward.

## Phase 2: Grill against the domain — grill-with-docs  ← THE STEP THAT MATTERS

This is the glue. Before following the skill, ground it in THIS project's domain. If the
project keeps domain docs, read them first so the grilling challenges the plan against
terms that actually exist:

1. If present, read a domain/context map (e.g. `./CONTEXT-MAP.md`, `docs/context/**`, ADRs,
   or `CLAUDE.md`) to see the bounded contexts and their relationships.
2. Decide which context(s) the feature touches. If unclear, ask.
3. Read the matching glossary doc(s) so the grilling uses the project's real vocabulary.
   If the project has no such docs, grill against the code and the office-hours doc instead.

Then read `~/.claude/skills/grill-with-docs/SKILL.md` and follow it exactly:
- Interview one question at a time, each with a recommended answer.
- When a term conflicts with the glossary, call it out. When language is fuzzy, propose
  a canonical term. Stress-test relationships with concrete scenarios. Cross-reference
  claims against the code.
- When a term resolves, update the project's glossary/context doc **inline**, using
  `~/.claude/skills/grill-with-docs/CONTEXT-FORMAT.md`. Glossary only — no
  implementation detail.
- Offer an ADR (created lazily, per `~/.claude/skills/grill-with-docs/ADR-FORMAT.md`)
  ONLY when the decision is hard to reverse AND surprising AND a real trade-off.
  Otherwise skip it.

Output: a plan now phrased in the project's canonical language, with its context docs
(and maybe an ADR) updated. Carry the sharpened terminology into Phase 3.

## Phase 3: Review the plan — /autoplan

Hand off to the review pipeline. Invoke `/autoplan` via the Skill tool. It auto-discovers
the office-hours design doc and runs CEO → Design → Eng → DX review. The eng phase reads
the project context, so the now-consistent terminology lands in the review for free.

If the user prefers an interactive review instead of auto-decisions, invoke
`/plan-eng-review` rather than `/autoplan`.

## Done

Report: which phases ran, the design doc path, which context docs / ADRs changed,
and the review verdict. Note anything the user still needs to decide.
