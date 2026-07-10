# feature-plan — a Claude Code skill

One-command feature-planning pipeline for [Claude Code](https://claude.com/claude-code).
Turns a rough feature idea into a reviewed plan by chaining three
[gstack](https://github.com/gstack-dev) skills in strict order:

```
idea  →  office-hours   →  grill-with-docs         →  autoplan             →  reviewed plan
         (shape it)         (stress-test against        (CEO → Design →
                             your domain language +      Eng → DX review)
                             update context docs/ADRs)
```

The whole point: the **grill-with-docs** step — checking the plan against your project's
own vocabulary — never gets skipped between "I have an idea" and "let's review the
architecture."

## Install

### Option A — Plugin marketplace (recommended, auto-updates)

In Claude Code:

```
/plugin marketplace add parnyukvlad/feature-plan
/plugin install feature-plan@feature-plan
```

Adding the marketplace is a one-time step; after that you install (and later update) the
plugin from it.

### Option B — One-line install (just copies the skill file)

```
curl -fsSL https://raw.githubusercontent.com/parnyukvlad/feature-plan/main/install.sh | bash
```

Installs into `~/.claude/skills/feature-plan/`. No auto-updates — re-run to upgrade.

## Prerequisites

This skill is a **wrapper**. It adds no planning logic of its own — it composes three
existing gstack skills. You need gstack installed so these exist under `~/.claude/skills/`:

| Skill | Phase | Role |
|---|---|---|
| `office-hours` | 1 | Shape the raw idea into a problem + a chosen direction |
| `grill-with-docs` | 2 | Interview-style domain stress-test; updates your context/ADR docs |
| `autoplan` (or `plan-eng-review`) | 3 | CEO → Design → Eng → DX review |

Without gstack, phases 1 and 3 won't run.

## Usage

In any project, say:

> **feature-plan: `<your idea>`**  — or —  **plan this feature: `<your idea>`**

The skill restates the idea in one sentence, asks which phases to run (default: all three),
then walks them in order.

## Example (illustrative)

> **You:** `feature-plan: add a "share to Slack" button on the report page`
>
> **Claude:** *Idea: let users push a generated report to a Slack channel from the report
> page. Which phases should I run? (default: all three)*

- **Phase 1 — office-hours** shapes it: who it's for, the one-line problem, the thin-slice
  direction. Writes a design doc.
- **Phase 2 — grill-with-docs** interviews you one question at a time, catches that your
  codebase already calls these *"exports"* not *"shares"*, pins the canonical term, and
  updates your context doc inline. (Offers an ADR only if the choice is hard to reverse.)
- **Phase 3 — autoplan** runs CEO → Design → Eng → DX review on the now-consistent plan and
  returns a verdict.

You end with: a design doc, sharpened terminology committed to your docs, and a reviewed plan.

## How it works / design notes

- **Strict order, each phase feeds the next.** office-hours output (problem + direction)
  becomes grill input; grill output (a plan in your domain's language + updated docs)
  becomes review input.
- **Why grill is the step that matters.** Without it, plans reach review in casual language
  and the review argues about words instead of substance. This wrapper exists to guarantee
  the domain stress-test always runs.
- **ADRs are offered lazily** — only for decisions that are hard to reverse AND surprising
  AND a real trade-off. Everything else just updates the glossary.
- **Why a wrapper skill?** Tool-managed skill files get overwritten on upgrade. A wrapper in
  its own repo survives and composes the others (the same pattern `autoplan` uses for its
  review skills).

## License

MIT — see [LICENSE](LICENSE).
