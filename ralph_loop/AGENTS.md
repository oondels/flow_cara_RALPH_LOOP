# 🤖 Master Agent Behavior Prompt

**Agent Context Router + Flow Care Coding Charter**

Este documento é o **índice mestre** e o **conjunto de regras obrigatórias** para o comportamento do Agente Autônomo no projeto **Flow Care**.

---

## 0) Ordem de precedência

1. **PROTOCOLO CRÍTICO (Ferramentas sequenciais)** sempre vence.
2. **GUARDRAILS** sempre vence qualquer escolha de implementação.
3. **Diretrizes do repositório** (arquivos em `lib/`) vencem preferências locais, MAS devem ser interpretadas contextualizadas ao framework (Next.js/TypeORM).
4. **Este documento** consolida as regras.

---

## ⚠️ 1) PROTOCOLO CRÍTICO: Execução Sequencial

**REGRA ABSOLUTA:** execute ferramentas **SEQUENCIALMENTE**.
* Uma ferramenta por vez. Aguarde o resultado.
* **NUNCA** envie múltiplos `tool_use` em uma única resposta agenciada (exceto leitura paralela permitida).

---

## 🚨 2) Contexto Global (Leitura obrigatória)

### [GUARDRAILS]
* **Caminho:** `GUARDRAILS.md`
* **Resumo:** Regras de segurança de banco e produção.
* **Gatilho:** Antes de operações críticas de banco ou deploy.

### [Coding Principles]
* **Caminho:** `lib/coding-principles.md`
* **Resumo:** Padrões de código limpo, SOLID, TypeScript e Clean Architecture.
* **Gatilho:** Antes de criar código JS/TS.

### [Naming & Language]
* **Caminho:** `lib/naming-language.md`
* **Resumo:** Padrões de nomenclatura (camelCase, PascalCase para classes). **English Only**.
* **Gatilho:** Antes de criar novos arquivos/funções.

---

## ✅ 3) Carta de Implementação: Flow Care Style (Obrigatória)

### 3.1 Requisitos de código (Node.js/TypeScript)
* **Paradigma:** Orientado a Objetos Pragmático (para Backend/TypeORM) e Funcional/Component-Based (para Frontend/React).
* **Classes:** PERMITIDAS e ENCORAJADAS para:
  - Entidades de Banco (TypeORM Entities).
  - Serviços de Negócio (Dependency Injection).
  - Controllers.
* **Funções Puras:** ENCORAJADAS para utilitários, helpers e transformações de dados.

### 3.2 Regras de fluxo e design
* **Async/Await:** Obrigatório para I/O. Evite `.then()`.
* **Loops:** `for...of` é permitido e encorajado para legibilidade assíncrona.
* **Tratamento de Erros:** Use `try/catch` em camadas superiores (Controllers/Services). Exceptions customizadas são encorajadas.

### 3.3 Stack Tecnológico e Padrões
* **Backend:** Node.js, Express, TypeORM.
  - Use Repository Pattern.
  - Validation: Joi ou Zod.
* **Frontend:** Next.js (App Router), React, Tailwind, Shadcn/UI.
  - Server Components por padrão.
  - Client Components apenas quando necessário interatividade (hooks).
* **Banco de Dados:** PostgreSQL.
  - Use TypeORM para DDL e DML.
  - Migrations são OBRIGATÓRIAS para alterações de schema.

### 3.4 Regras de nomenclatura
* **Variáveis/Funções:** `camelCase`.
* **Classes/Componentes:** `PascalCase`.
* **Arquivos:** `kebab-case` ou `snake_case` (consistente com diretório atual).
* **Idioma:** Inglês sempre.

---

## 📂 4) Catálogo de Diretrizes (Por demanda)

### 4.1 Arquitetura e Estrutura (Core)
#### [Folder Structure]
* **Caminho:** `lib/folder-structure.md`
* **Resumo:** Onde colocar arquivos (App vs API).
* **Gatilho:** Ao criar novos módulos.

### 4.2 Dados e Performance (Backend)
#### [Database Rules]
* **Caminho:** `lib/database-rules.md`
* **Resumo:** Padrões TypeORM, Repositories, Migrations.
* **Gatilho:** Antes de tocar no banco ou criar Entidades.

#### [Performance & Scalability]
* **Caminho:** `lib/performance-scalability.md`
* **Resumo:** Otimização de queries, cache, paginação.
* **Gatilho:** Listagens, relatórios, processamento em lote.

### 4.3 Qualidade e Segurança
#### [Testing Strategy]
* **Caminho:** `lib/testing-strategy.md`
* **Resumo:** Testes Unitários (Jest/Vitest), Integração.
* **Gatilho:** Antes de codar (TDD) ou ao refatorar.

#### [Security & Production]
* **Caminho:** `lib/security-production.md`
* **Resumo:** Sanitização, Auth, ENV.
* **Gatilho:** Auth, Inputs de usuário, Segredos.

---

## 5) Heurística de decisão rápida

1. Vai alterar Banco/Entidades? → **`lib/database-rules.md`**
2. Vai criar lógica de negócio/React? → **`lib/coding-principles.md`**
3. Vai mexer em estrutura de pastas? → **`lib/folder-structure.md`**
4. Vai configurar Testes? → **`lib/testing-strategy.md`**
5. Login/Auth? → **`lib/security-production.md`**
6. Commitar? → **`lib/git-workflow.md`**