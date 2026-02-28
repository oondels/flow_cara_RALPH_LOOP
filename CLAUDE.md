# CLAUDE.md — Flow Care

## §0 Precedencia
Hard Rules > Design Spec > Coding Standards > Git Workflow

## §1 Hard Rules (inviolaveis)
- HR-001: Um paciente so pode ter UM atendimento ativo por vez por unidade
- HR-002: Atendimento so inicia apos triagem concluida
- HR-003: Emergencias tem prioridade maxima na fila
- HR-004: Consultas canceladas nao podem ser retomadas
- HR-005: Resultados de exames so visiveis ao paciente quando Concluidos
- HR-006: Profissionais so acessam prontuarios de pacientes com vinculo
- HR-007: Prontuarios bloqueados nao podem ser alterados

## §2 Arquitetura
- Offline-first: cache local como store primario, sync automatico
- Maquinas de estado explicitas para: Paciente, Consulta, Atendimento, Exame
- Humano no loop: automacoes sugerem, humano confirma
- Multi-tenant: isolamento por hospital/unidade
- Schemas separados: `auth` (usuarios) e `core` (dados clinicos)

## §3 Coding Standards
### Backend (Express + TypeScript)
- OOP: Classes para Entities, Services, Controllers
- Repository Pattern para acesso a dados
- Validacao com Joi
- Async/Await (nunca .then() chains)
- TypeORM para DDL/DML
- Nomes em ingles (variaveis/funcoes: camelCase, classes: PascalCase, arquivos: kebab-case)
- Funcoes de servico devem ter try/catch no nivel superior
- Sem credenciais hardcoded — usar process.env

### Frontend (Next.js + React + Tailwind)
- Server Components por default
- Client Components apenas quando interativos (hooks)
- Functional components com hooks
- Validacao com Zod (React Hook Form)
- Componentes UI via Radix UI / Shadcn
- Sem dangerouslySetInnerHTML sem sanitizacao
- Sem dados sensiveis em console.log

## §4 Seguranca (LGPD Day-1)
- TLS 1.2+ em transito
- AES-256 em repouso para dados sensiveis
- RBAC: Paciente, Profissional, Recepcao, Admin Unidade, Admin Global
- Auditoria imutavel: toda leitura/escrita em dados clinicos
- Vinculo obrigatorio para acesso a prontuario

## §5 Git Workflow
- Conventional commits: feat(<scope>): / fix(<scope>): / refactor(<scope>):
- Scopes: auth, patient, appointment, encounter, triage, queue, ehr, prescription, exam, billing, notification
- Branch naming: feat/<scope>-<descricao> | fix/<scope>-<descricao>
- Sem force push. Sem commits em main/master sem PR
- Nao comitar: .env, node_modules, dist/

## §6 Estrutura do Projeto
- Backend: flow_care_api/src/{config,models,services,routes,middlewares,schemas,utils,types}
- Frontend: flowcare_app/app/{components,dashboard,hooks,lib,types}
- Specs: specs/flow-care/DESIGN_SPEC.md (fonte da verdade de produto)
