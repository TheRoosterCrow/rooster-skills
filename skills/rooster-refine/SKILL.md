---
name: rooster-refine
description: In a fresh session, reviews docs/tasks/<id>/spec.md with fresh eyes (open questions → qa.md) and splits the task into small vertical stories with acceptance criteria (stories.md). Only the "what"; no technical plan, no code.
argument-hint: <id>
disable-model-invocation: true
---

# Rooster refine

Fresh eyes on a spec, then slicing. You propose; I decide.

Always answer me in **Spanish**. Files you write are in Spanish too.

## 1. Load context

- Read `docs/tasks/$ARGUMENTS/spec.md`. If it doesn't exist, stop and tell me to run `/rooster-intake` first.
- If the source is Jira or Notion, read it again (**read-only**) and tell me if something changed since the intake.
- Read `CLAUDE.md` / `AGENTS.md` and the code areas listed in the spec.

## 2. Open questions

- Look for what we may have missed: edge cases, errors, empty states, permissions, data lifecycle, concurrency, backwards compatibility, other consumers of the code we'll touch, money/dates/time zones, contradictions inside the spec.
- Write `docs/tasks/<id>/qa.md`. **Do not modify `spec.md`**: the goal is to check, not to redefine.
- Mark each as **bloqueante** (we can't slice without it) or **a considerar**. Walk me through the bloqueantes and record my answers. 15 questions max; no filler.
- If an answer changes the problem itself, tell me; I decide whether to go back to `/rooster-intake`.

```markdown
# <id> — Preguntas abiertas
| # | Pregunta | Tipo | Por qué importa | Respuesta |
|---|---|---|---|---|
```

## 3. Stories

Split the task into stories small enough to build one per session, test-first. Even if the source is already a single Jira story, slice it into atomic increments.

- **Vertical:** each story delivers observable behavior on its own and goes through the layers it needs. Never split by layer.
- **No technical stories.** The actor is never the developer or the system. A preparatory refactor or migration lives inside the first story that needs it.
- **Only the "what".** No files, no design: that's decided in `/rooster-pair`, story by story.
- **1–3 acceptance criteria** per story, Given/When/Then, describing what the user/system observes. Every business rule in the spec ends up in at least one criterion.
- **Regression criteria** for existing behavior that must not change, when it's at real risk.
- **Don't invent requirements.** Slice only what's in the spec and the answers in `qa.md`.
- Order them so each one is buildable on top of the previous ones. `Requiere` only when strictly needed.

Iterate with me: merge tiny ones, split big ones, until I say yes. Then write `docs/tasks/<id>/stories.md` (ask before overwriting):

```markdown
# <id> — Stories

| ID | Story | Requiere | Estado |
|---|---|---|---|
| S1 | Como <actor>, quiero <acción>, para <beneficio>. | | pendiente |

## S1 — <short title>
- [ ] Dado <contexto>, cuando <acción>, entonces <resultado>.
- [ ] (regresión) Dado …, cuando …, entonces <igual que hoy>.
Fuera de alcance: <optional>
```

Estado: `pendiente` · `en curso` · `hecha`.

## Close

Tell me: **"Siguiente paso: sesión nueva y `/rooster-pair <id> S1`."**
