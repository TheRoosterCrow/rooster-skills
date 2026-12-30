# rooster-skills

> **English summary.** Claude Code skills for working on **existing codebases** with AI while the developer stays in control: small steps, explicit checkpoints, and you own every change. The flow is `/rooster-intake` (define the problem from a Jira ticket, Notion page or free text → `spec.md`) → `/rooster-refine` (open questions and small vertical stories with Given/When/Then criteria) → `/rooster-pair` (one story per session: agree the approach, test-first in small steps, then explain the diff; Claude never touches git). `/rooster-owasp` is an on-demand, read-only OWASP Top 10 review. The skill instructions are in English, and Claude replies in Spanish.
>
> Install with `npx skills add TheRoosterCrow/rooster-skills -a claude-code`, or clone the repo and run `./install.sh` to symlink it into `~/.claude/skills`. MIT licensed.

Skills de Claude Code para trabajar tareas sobre **código existente** con IA **sin soltar el volante**: pasos chicos, checkpoints explícitos y el desarrollador como dueño de cada cambio.

Basado en:
- La forma de trabajo de Nico Schurmann (Hola Mundo): primero el problema, después la spec, preguntas abiertas, historias e implementación historia por historia, **cada fase en una sesión nueva**, revisando el diff a mano antes de commitear.
- Las skills de [nschurmann/hola-ai](https://github.com/nschurmann/hola-ai): historias verticales, criterios Given/When/Then, TDD de a un paso y nunca commitear.

## El flujo

```
/rooster-intake  →  /rooster-refine  →  /rooster-pair S1 → S2 → …
   el problema        qué construir       cómo + TDD, una story por sesión
   spec.md            qa.md, stories.md   código + diff explicado → commiteás vos

/rooster-owasp       revisión de seguridad bajo demanda, cuando quieras
```

| Skill | Entrada | Hace | Escribe en `docs/tasks/<id>/` |
|---|---|---|---|
| `/rooster-intake` | Link de Jira, clave de Jira, link de Notion o texto libre | Lee la fuente, junta el contexto (docs del repo, Confluence, código), conversa el **problema** sin solución y explora el código en modo lectura. Si la fuente es Notion, primero clasifica las tareas y pendientes que ya tiene la página | `spec.md` |
| `/rooster-refine <id>` | El `id` del intake | Ojos frescos: preguntas abiertas **sin tocar la spec**. Después corta la tarea en stories atómicas y verticales, con 1–3 criterios G/W/T cada una. Solo el **qué** | `qa.md`, `stories.md` |
| `/rooster-pair <id> <S#>` | Una story | Acuerda el **cómo técnico** (5 puntos como máximo), mide el estado inicial de los tests, arma la lista de tests (con caracterización si no hay cobertura), hace TDD de a un paso y cierra **explicando el diff por criterio** para que lo revises, con commit sugerido y **título + cuerpo de PR recomendados** | código, `progress/<S#>.md` |
| `/rooster-owasp [diff\|ruta\|rama]` | Opcional | Revisión OWASP Top 10, solo lectura. Nunca la llama otra skill: la invocás vos | — (reporte en el chat) |

`<id>` es la clave de Jira (`PAY-482`) o un slug corto que Claude propone y vos confirmás (`grafico-mensual`).

## Principios

- **No inventar.** Lo que falta se pregunta, no se completa.
- **Primero el problema, después la técnica.** Intake y refine no hablan de archivos ni de diseño; el cómo se decide en `/rooster-pair`, story por story y con el código a la vista.
- **Una fase, una sesión.** Cada fase lee lo que escribió la anterior: el contexto vive en disco y no en el chat. Una sesión nueva revisa sin el sesgo de quien escribió.
- **Lo más simple que funcione**, siguiendo las convenciones del repo.
- **Sugerir, no decidir.** Patrones, refactors y commits los decidís vos.
- **Claude nunca toca git** (solo lecturas: `status`, `diff`, `log`, `show`). Revisás el diff y commiteás vos.
- **Jira, Confluence y Notion: solo lectura.**
- **`docs/tasks/` no se versiona:** `/rooster-intake` pide permiso para agregarlo a `.git/info/exclude`, que es local, así que no toca el `.gitignore` del repo.
- Las instrucciones están en inglés y Claude responde y escribe los archivos en **español**.
- Todas las skills tienen `disable-model-invocation: true`: solo se ejecutan cuando las invocás con `/nombre`.

## De dónde sale el contexto

`/rooster-intake` usa lo que exista, en este orden, y lo deja escrito en `spec.md` con sus fuentes. Las fases siguientes no vuelven a buscar.

1. Lo que trae la fuente: links, epic, issues vinculados, comentarios, subpáginas.
2. `CLAUDE.md` / `AGENTS.md`.
3. Docs del repo: `README`, `docs/`, ADRs.
4. Confluence: páginas enlazadas en la fuente. Si quiere buscar por términos, primero te muestra la búsqueda y espera tu OK.
5. Links o notas que le pases.
6. **El código**, que es la verdad sobre cómo funciona hoy. Si los docs y el código no coinciden, reporta ambos y no elige.

Conviene que el `CLAUDE.md` del repo sea corto y estable (comandos, convenciones, punteros a docs) porque se carga siempre. Cuando en `/rooster-pair` aprendés algo que vale para todo el repo, la skill propone agregar una línea y vos decidís.

## Requisitos

- **MCP de Atlassian** conectado, para leer Jira y Confluence.
- **MCP de Notion** conectado, para tareas que vienen de Notion.
- Sin MCP, la skill te pide que pegues el contenido.

---

## Ejemplos

### 1. Ticket de Jira

> `https://miempresa.atlassian.net/browse/PAY-482`: "Los reembolsos parciales no actualizan el saldo disponible del comercio".

```text
# Sesión 1
> /rooster-intake https://miempresa.atlassian.net/browse/PAY-482
Claude: Leí PAY-482 (Bug, epic PAY-400) y la página de Confluence enlazada "Liquidaciones".
        Regla: el saldo disponible se recalcula al confirmar un reembolso.
        Hoy el código solo recalcula en reembolsos totales (refund_service.go:88).
        Preguntas:
        1. ¿Un reembolso parcial *pendiente* descuenta saldo o solo el confirmado?
        2. ¿Puede haber varios parciales sobre la misma transacción?
> (iteramos hasta que el problema queda claro)
Claude: Escribí docs/tasks/PAY-482/spec.md.
        Siguiente paso: sesión nueva y /rooster-refine PAY-482.

# Sesión 2
> /rooster-refine PAY-482
Claude: qa.md: 2 bloqueantes (ej. ¿qué pasa si la suma de parciales supera el pago?) …
        Stories:
        S1 Como comercio, quiero que un reembolso parcial confirmado descuente mi saldo, …
           - [ ] Dado un pago de $100, cuando confirmo un parcial de $30, entonces el saldo baja $30.
           - [ ] (regresión) Dado un reembolso total, … entonces el saldo se comporta igual que hoy.
        S2 Como comercio, quiero que no se acepten parciales que superen lo pagado, …
> ok → docs/tasks/PAY-482/stories.md

# Sesión 3
> /rooster-pair PAY-482 S1
Claude: Enfoque: 1) mover el recálculo de saldo de RefundTotal a ConfirmRefund … ¿Aprobás?
> sí
Claude: Estado inicial: 212 verdes, 1 rojo previo (TestLegacyExport).
        Tests: 0. (caracterización) reembolso total recalcula saldo [integración]
               1. parcial confirmado descuenta saldo               [integración]
> dale
Claude: ✅ Pasa "reembolso total recalcula saldo" …
> hacé 1
Claude: ✅ Pasa "parcial confirmado descuenta saldo" … Lista en verde.
        ## Cambios de S1
        ### Criterio: parcial de $30 descuenta $30
        - refund_service.go:92 — el recálculo pasa a ConfirmRefund …
        Commit sugerido: fix(refunds): descontar saldo en reembolsos parciales [PAY-482]
        PR sugerido:
          deduct partial refunds from the merchant's available balance

          - Recalculate the available balance when a refund is confirmed, not
            only on total refunds, so partial refunds no longer leave the
            balance stale.
> (revisás el diff, commiteás vos) listo, revisado
Claude: S1 → hecha. Siguiente: sesión nueva y /rooster-pair PAY-482 S2.
```

### 2. Página de Notion con pendientes

```text
> /rooster-intake https://www.notion.so/Mejoras-savings-manager-…
Claude: La página tiene 7 ítems. Clasifiquemos:
        | Exportar a CSV               | ¿dentro del alcance?                               |
        | Gráfico mensual de ahorro    | dentro                                             |
        | Arreglar fecha en resumen    | ya hecho (summary.go:31 ya usa la zona local) ✔︎    |
        | "Ver lo de categorías"       | pregunta: ¿qué querías con esto?                   |
> CSV fuera por ahora; categorías: que el gráfico se pueda filtrar por categoría.
Claude: Slug propuesto: "grafico-mensual". ¿OK?
> ok
(problema → spec.md → sesión nueva /rooster-refine grafico-mensual → /rooster-pair grafico-mensual S1 …)
```

### 3. Pedido libre

```text
> /rooster-intake quiero que me avise cuando un gasto supera el promedio del mes
Claude: ¿"Avisar" es una notificación, un mail o una marca en la pantalla? ¿El promedio es por
        categoría o general? …
```

### Seguridad, cuando quieras

```text
> /rooster-owasp              # cambios sin commitear
> /rooster-owasp internal/api # una carpeta
> /rooster-owasp main         # lo que tu rama agrega sobre main
```

---

## Complemento: `/code-review` (integrado en Claude Code)

No es parte de este repo: viene con Claude Code. Sirve para pedir **una segunda opinión** sobre el diff antes de commitear, además de tu revisión manual del cierre de `/rooster-pair`.

- Revisa el diff actual (o un PR, rama o ruta) buscando **errores de correctness** y, según el nivel, oportunidades de simplificar o de reutilizar código.
- Recibe un nivel de esfuerzo: `low` da pocos hallazgos de alta confianza; `medium`, `high` y `xhigh` dan más, algunos inciertos. `max` y `ultra` son los más costosos; `ultra` corre una revisión multiagente en la nube y se factura aparte.
- Flags útiles: `--fix` aplica los arreglos al working tree, `--comment` publica los hallazgos como comentarios en el PR y `--max-findings <n>` limita la cantidad de hallazgos.

```text
> /code-review medium          # el diff actual
> /code-review high 123        # el PR #123
```

Recomendación: corrélo en una **sesión nueva** al terminar una story o el ticket. No uses `--fix` si querés seguir siendo dueño de cada cambio: mejor que te reporte y decidas vos.

---

## Instalación

Hay dos vías. Elegí según si querés **usar** las skills o **editarlas**.

| | `npx skills add` | `./install.sh` |
|---|---|---|
| Para qué | **Usar** las skills | **Desarrollar o editar** las skills |
| De dónde salen | Descarga una copia desde GitHub | Tu clon local del repo |
| Cómo se actualiza | `npx skills update` | Al instante: son symlinks al clon (con `git pull` traés lo nuevo) |

### Con el CLI de skills ([skills.sh](https://skills.sh))

```bash
npx skills add TheRoosterCrow/rooster-skills -a claude-code        # en el proyecto actual
npx skills add TheRoosterCrow/rooster-skills -a claude-code -g     # global
npx skills add TheRoosterCrow/rooster-skills --skill rooster-pair  # una sola skill
npx skills add TheRoosterCrow/rooster-skills --list                # ver las skills sin instalar
npx skills update                                                  # actualizar
```

El CLI guarda una copia descargada y la enlaza al directorio del agente. Editar tu clon de este repo no cambia esa copia.

### Con `install.sh` (desde un clon)

Crea symlinks en `~/.claude/skills`, así que si editás el repo se actualizan las skills. No sobrescribe nada que no sea un symlink propio.

```bash
./install.sh                                   # global
./install.sh --target <repo>/.claude/skills    # solo para un repo
./install.sh --uninstall                       # quitar
```

## Validación del formato

Las skills siguen el [spec de Agent Skills](https://agentskills.io/specification). Se pueden validar con [`skills-ref`](https://github.com/agentskills/agentskills/tree/main/skills-ref), una herramienta en Python que no está en npm:

```bash
skills-ref validate ./skills/rooster-intake
```

El único error esperado es `Unexpected fields in frontmatter: argument-hint, disable-model-invocation`. Son campos propios de Claude Code que el spec genérico no contempla, y se mantienen a propósito: sin `disable-model-invocation` las skills podrían ejecutarse solas.

## Licencia y créditos

[MIT](LICENSE). Basado en [nschurmann/hola-ai](https://github.com/nschurmann/hola-ai) (MIT, © 2026 Nicolas Schurmann). Su aviso de licencia está en [`THIRD_PARTY_NOTICES`](THIRD_PARTY_NOTICES).

## Estructura

```
rooster-skills/
├── skills/
│   ├── rooster-intake/SKILL.md
│   ├── rooster-refine/SKILL.md
│   ├── rooster-pair/SKILL.md
│   └── rooster-owasp/SKILL.md
├── install.sh
├── LICENSE
├── THIRD_PARTY_NOTICES
└── README.md
```
