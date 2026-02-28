# Especificação de Descoberta: Flow Care System State

## Contexto
O projeto **Flow Care** é um sistema de gestão hospitalar (SaaS) estruturado como um monorepo híbrido:
1.  **Frontend (`flowcare_app`):** Next.js 15, React, Tailwind, Shadcn/UI.
2.  **Backend (`flow_care_api`):** Node.js, Express, TypeORM, PostgreSQL.

Precisamos de um **raio-X completo (System State)** para entender o que já está implementado antes de prosseguir com novas features.

## Objetivo
Produzir um arquivo `SYSTEM_STATE.md` que responda:
- Quais **Entidades de Banco** já existem e seus relacionamentos?
- Quais **Rotas da API** estão funcionais?
- Quais **Telas/Páginas** do frontend estão implementadas?
- Qual o estado da **Autenticação** (Auth.js / Passport)?
- Quais **Integrações** (Redis, Mail, Storage) estão configuradas?

## Estrutura do `SYSTEM_STATE.md` (Output Esperado)

### 1. Visão Geral da Arquitetura
- Stack Tecnológico detalhado (versões, libs principais).
- Diagrama de diretórios (mapa mental das pastas chaves).

### 2. Backend State (`flow_care_api`)
- **Database Schema:** Lista tabular de tabelas/entidades e colunas principais.
- **API Catalog:** Lista de endpoints (GET/POST) encontrados nos Controllers/Routes.
- **Modules:** Quais módulos de domínio existem (ex: `users`, `hospitals`, `queues`)?
- **Infra:** Configuração atual de Docker, Logs (Winston), Cache (Redis).

### 3. Frontend State (`flowcare_app`)
- **Sitemap:** Lista de rotas do App Router (`/app`).
- **Components:** Inventário de componentes de UI (`/components/ui`) e de negócio.
- **API Integration:** Como o front fala com o back? (Axios, Fetch, Server Actions?).

### 4. Gaps e Technical Debt
- O que está "mockado" ou incompleto?
- `TODOs` ou `FIXMEs` críticos encontrados no código.
- Testes ausentes ou falhando.

## Regras de Execução (Ralph Loop)
1.  **Evidência Factual:** Não assuma nada. Se existe código, está implementado. Se não existe, é um GAP.
2.  **Links para Arquivos:** Sempre cite o arquivo fonte da informação (ex: `src/modules/users/infra/http/routes/users.routes.ts`).
3.  **Profundidade:**
    - **Alta:** Entidades de Banco, Rotas, Páginas.
    - **Média:** Utilitários, DTOs.
    - **Baixa:** Configurações de ESLint/Prettier.

## Artefatos
- `specs/system/SYSTEM_STATE.md`: O relatório final.