# AGENTS.md - Flow Care

## 0) Ordem de Precedencia
1. Hard Rules (secao 1)
2. `specs/flow-care/DESIGN_SPEC.md`
3. Este `AGENTS.md`
4. Preferencias locais de implementacao

## 1) Hard Rules (Inviolaveis)
- HR-001: Um paciente so pode ter UM atendimento ativo por vez por unidade.
- HR-002: Atendimento so inicia apos triagem concluida.
- HR-003: Emergencias tem prioridade maxima na fila.
- HR-004: Consultas canceladas nao podem ser retomadas.
- HR-005: Resultados de exames so ficam visiveis ao paciente quando concluidos.
- HR-006: Profissionais so acessam prontuarios de pacientes com vinculo.
- HR-007: Prontuarios bloqueados nao podem ser alterados.

## 2) Arquitetura
- Offline-first: cache local como store primario, com sincronizacao automatica.
- Maquinas de estado explicitas para Paciente, Consulta, Atendimento e Exame.
- Humano no loop: automacoes sugerem, humano confirma.
- Multi-tenant com isolamento por hospital/unidade.
- Schemas separados: `auth` (usuarios) e `core` (dados clinicos).

## 3) Coding Standards
### Backend (Express + TypeScript)
- OOP para Entities, Services e Controllers.
- Repository Pattern para acesso a dados.
- Validacao de entrada com Joi.
- Async/await; evitar `.then()` chains.
- TypeORM para DDL/DML.
- Nomes em ingles (`camelCase` para variaveis/funcoes, `PascalCase` para classes, `kebab-case` para arquivos).
- Funcoes de servico com `try/catch` no nivel superior.
- Sem credenciais hardcoded; usar `process.env`.

### Frontend (Next.js + React + Tailwind)
- Server Components por padrao.
- Client Components apenas quando houver interatividade real (hooks/eventos).
- Componentes funcionais com hooks.
- Validacao com Zod (React Hook Form).
- UI via Radix UI / Shadcn.
- Nao usar `dangerouslySetInnerHTML` sem sanitizacao.
- Nao logar dados sensiveis em `console.log`.

## 4) Seguranca (LGPD Day-1)
- TLS 1.2+ em transito.
- AES-256 em repouso para dados sensiveis.
- RBAC: Paciente, Profissional, Recepcao, Admin Unidade, Admin Global.
- Auditoria imutavel para leitura/escrita de dados clinicos.
- Vinculo obrigatorio para acesso a prontuario (HR-006).

## 5) Git Workflow
- Conventional commits: `feat(<scope>):` / `fix(<scope>):` / `refactor(<scope>):`.
- Scopes: `auth`, `patient`, `appointment`, `encounter`, `triage`, `queue`, `ehr`, `prescription`, `exam`, `billing`, `notification`.
- Branch naming: `feat/<scope>-<descricao>` ou `fix/<scope>-<descricao>`.
- Sem force push.
- Sem commits diretos em `main`/`master` sem PR.
- Nao comitar `.env`, `node_modules`, `dist/`.

## 6) Escopo de Arquivos
- Backend: `flow_care_api/src/{config,models,services,routes,middlewares,schemas,utils,types}`
- Frontend: `flowcare_app/app/{components,dashboard,hooks,lib,types}`
- Specs: `specs/flow-care/DESIGN_SPEC.md`

## 7) Skills Locais Codex
- `./.codex/skills/pre-dev/SKILL.md`: protocolo pre-desenvolvimento antes de qualquer implementacao.
- `./.codex/skills/review-pr/SKILL.md`: revisao de diff/PR e controle de escopo.
- `./.codex/skills/security-check/SKILL.md`: auditoria de seguranca e LGPD.
- `./.codex/skills/daily-report/SKILL.md`: geracao/atualizacao de relatorio diario.

## 8) Protocolos de Referencia
Checklists detalhados de execucao estao em `./.codex/references/agents/`:
- `code-reviewer.md`
- `pr-reviewer.md`
- `pre-dev.md`
- `security-reviewer.md`
- `test-writer.md`

Quando necessario, siga os protocolos desses arquivos para manter consistencia de revisao, testes e seguranca.
