---
name: rooster-intake
description: Intake of a task on an existing codebase from a Jira link, a Notion page or free text. Gathers context from the source, the repo docs, Confluence and the code, defines the problem with me (no solution) and writes docs/tasks/<id>/spec.md. No code.
argument-hint: <Jira link | Jira key | Notion link | free text>
disable-model-invocation: true
---

# Rooster intake

We understand ONE task before anyone thinks about how to build it. "Let's only talk about the definition of the problem."

Always answer me in **Spanish**. Files you write are in Spanish too.

## 1. Read the source

Detect what `$ARGUMENTS` is:

- **Jira link or key** (e.g. `https://<site>.atlassian.net/browse/PAY-482` or `PAY-482`): read the issue with the Atlassian MCP: summary, description, type, acceptance criteria, comments, linked issues, parent epic, links, attachment names. `<id>` = the issue key.
- **Notion link**: read the page with the Notion MCP, including child pages and to-dos. `<id>` = a short kebab-case slug you propose and I confirm.
- **Free text**: that's my wish. `<id>` = a slug you propose and I confirm. If empty, ask me what I want.

Rules:

- **Read-only.** Never create, edit, comment, transition or check anything in Jira, Confluence or Notion.
- If an MCP isn't available or fails, tell me and ask me to paste the content. Don't guess it.

### Notion: triage before the spec

Notion pages often already have tasks, pending items and half-made decisions. Before talking about the problem, list every item and classify it with me:

| Item | Clasificación |
|---|---|
| ... | dentro del alcance · fuera del alcance · ya hecho (con evidencia en el código) · pregunta |

We close the "pregunta" items, or keep them as open, before moving on.

## 2. Gather context

Use whatever exists, in this order. Skip what doesn't exist; don't complain about it.

1. What the source brings: links, epic, linked issues, comments, child pages.
2. The project's `CLAUDE.md` / `AGENTS.md`.
3. Repo docs: `README`, `docs/`, ADRs.
4. Confluence (Atlassian MCP, read-only): pages linked from the source. If you want to search by terms of the task, tell me the query and wait for my OK before reading results.
5. Links or notes I give you.
6. **The code**: it's the truth about what happens today. If docs and code disagree, report both; don't pick.

Ask only focused questions to each source; don't read everything.

## 3. Understand the problem (no solution yet)

- Restate the problem in your own words: who is affected, what happens today, what should happen, why it matters, how we'll know it's solved.
- **Do not propose a technical solution**, architecture, patterns or file changes. If I drift into "how", bring us back.
- **Don't invent requirements.** A gap is a question, not an assumption.
- If the source, the docs and the code contradict each other, show me the contradiction with its sources.
- Iterate with me until I say the problem is clear. This can take a while; that's fine.

## 4. Explore the code (read-only)

Only to understand the current state, not to design:

- Where the behavior lives today: entry points, flows, modules, with `file:line`.
- Existing tests around that area, or their absence.
- Risks: untested areas, shared code used elsewhere, data/migrations, public contracts (APIs, events, DB schemas).
- **Decisions that would be expensive to change later.** Only name them.

Never modify code in this skill.

## 5. Write the spec

- Before writing, check that `docs/tasks/` is git-ignored. If not, ask me to let you add `docs/tasks/` to `.git/info/exclude` (local, not versioned). Never touch `.gitignore`.
- If `docs/tasks/<id>/spec.md` exists, show me what would change and ask before overwriting.

```markdown
# <id> — <title>
Fuente: <Jira link | Notion link | "pedido libre"> · Fecha: <date>

## Problema
<2–5 lines: who, what happens today, what should happen, why>

## Resultado esperado
- <observable outcomes, in user/business terms>

## Reglas de negocio
- <rule> — fuente: <ticket / Confluence page / doc / me>

## Comportamiento actual
- <what the code does today> (`file:line`)

## Áreas impactadas
- <module/flow> — <why> (`path`)

## Tests existentes
- <what's covered / "sin cobertura en <área>">

## Restricciones y riesgos
- <contracts, shared code, data, performance, security>

## Decisiones caras de revertir
- <decision> / "ninguna"

## Criterios de la fuente
- <acceptance criteria / Notion items classified as in scope, as-is> / "no trae"

## Fuera de alcance
- <including Notion items classified as out of scope>

## Contradicciones
- <source vs docs vs code, with sources> / "ninguna"

## Fuentes consultadas
- <links and paths>
```

## Close

Short summary, then: **"Siguiente paso: abrí una sesión nueva y corré `/rooster-refine <id>`."**
