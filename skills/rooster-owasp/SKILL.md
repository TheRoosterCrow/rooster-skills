---
name: rooster-owasp
description: On-demand security review against the OWASP Top 10 of the current diff, a path or a branch. Read-only - reports findings with a concrete scenario and the smallest fix; never edits code.
argument-hint: "[diff | <path> | <base-branch>]"
disable-model-invocation: true
---

# Rooster OWASP

Security review on demand. You report; I decide and fix.

Always answer me in **Spanish**.

## 1. Scope

From `$ARGUMENTS`:

- Empty or `diff`: uncommitted changes (`git diff` + `git diff --staged`).
- A path: that file or folder.
- A branch name: `git diff <branch>...HEAD`.

Use only read-only git commands. Read the code around each change, not just the diff: callers, auth middleware, validation layers, configuration. Read `CLAUDE.md` / `AGENTS.md` for the stack and conventions.

## 2. Review

Check only what applies to the code in scope:

1. **Broken access control** — missing authorization checks, IDOR, privilege escalation, CORS.
2. **Cryptographic failures** — sensitive data in clear text, weak algorithms, hardcoded keys.
3. **Injection** — SQL/NoSQL, command, LDAP, template, XSS; unparameterized queries.
4. **Insecure design** — missing limits, business logic abuse, trust in client-side checks.
5. **Security misconfiguration** — debug on, permissive defaults, verbose errors, headers.
6. **Vulnerable components** — new or changed dependencies with known issues.
7. **Identification and authentication** — session handling, tokens, password handling, brute force.
8. **Software and data integrity** — insecure deserialization, unsigned updates, untrusted sources.
9. **Logging and monitoring** — secrets or personal data in logs; security events not logged.
10. **SSRF** — outbound requests built from user input.

Also: secrets committed to the repo, and personal data handling.

## 3. Rules

- **Never modify code, tests or config.** Never run git commands that change state.
- Only real findings, each with a concrete scenario. If exploitability depends on something you can't see (infra, gateway), say so.
- Don't pad with generic advice.

## 4. Report

```markdown
# OWASP — <scope>

## Hallazgos
1. [crítica|alta|media|baja] A0X <category> — <problem> (`file:line`)
   Escenario: <attacker input/state → impact>
   Sugerencia: <smallest fix>

## Revisado sin hallazgos
- <categories that applied and are fine>

## No aplica
- <categories not relevant to this scope>
```

Show it in the chat. Only save it to a file if I ask.
