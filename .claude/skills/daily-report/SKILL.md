---
name: daily-report
description: Generates or updates the daily engineering report in docs/reports/YYYY-MM-DD.md. Records what was done, what changed, why, impact on the main goal, reasoning followed, DoD alignment, and metrics. Use at the end of a work session, when completing a significant task, or when the user asks to document what was done.
---

## Daily Report Generator

Report file: `docs/reports/!`date +%Y-%m-%d``.md`

Generate or update the daily report based on the current session's work.

### Step 1 — Gather context
```bash
# What changed today
git log --since="midnight" --oneline --author-date-order

# Current diff from base
git diff origin/master...HEAD --stat
```

### Step 2 — Read existing report (if today's already exists)
Check if `docs/reports/CURRENT_DATE.md` exists. If yes, append to it. If no, create it.

### Step 3 — Build the report

```markdown
# Relatorio Diario — YYYY-MM-DD

## Objetivo da Sessao
<The main goal of today's work session>

---

## O que foi Feito

### [HH:MM] <Task description>
**Acao**: <What was done>
**Arquivos alterados**:
- `<file>` — <why it was changed>

**Resultado**: <outcome — did it work? what changed?>

---

## Impacto no Produto

### Metricas
| Metrica | Antes | Depois | Delta |
|---------|-------|--------|-------|
| Hard rules testadas | X | Y | +Z |
| Endpoints implementados | X | Y | +Z |
| Cobertura de testes | X% | Y% | +Z% |
| Componentes UI criados | X | Y | +Z |

### Modulos afetados
- `<module>`: <how its behavior changed>

### Efeitos em cascata
- <Downstream modules that benefit or are at risk>

---

## Raciocinio e Bases

### Hipotese seguida
<What was the root cause theory?>

### Referencias
- CLAUDE.md §<X>: <rule followed>
- DESIGN_SPEC.md: <requirement referenced>
- HR-XXX: <hard rule applied>

### Trade-offs avaliados
- <Option A> vs <Option B>: <why A was chosen>

---

## Definition of Done

- [ ] Testes criados e passando
- [ ] Hard rules envolvidas verificadas (HR-XXX)
- [ ] Codigo revisado pelo code-reviewer
- [ ] Seguranca LGPD verificada
- [ ] PR revisado e aprovado
- [ ] Sem efeitos colaterais confirmados

Status: COMPLETO | EM PROGRESSO | BLOQUEADO

---

## Proximos Passos
1. <Next immediate action>
2. <Following task>

---

## Notas Tecnicas (opcional)
<Any technical decisions, gotchas, or important context for future sessions>
```

### Step 4 — Write the report
Write the complete report to `docs/reports/YYYY-MM-DD.md`.
If the file already exists, append the new session below a `---` separator.

The report must be honest: if something failed or was blocked, document it clearly with the reason.
