# Coding Constitution & Guidelines (Flow Care)

Este documento dita a qualidade e padrões de código para o projeto **Flow Care** (Next.js + Node.js/TypeORM).

---

## 0. Contexto Global: Leia Antes de Escrever

### 0.1 Análise Prévia
**Obrigatório:** Entenda a estrutura existente e padrões do contexto (Frontend vs Backend) antes de adicionar código.
* **Frontend:** Functional Components, Hooks, Context.
* **Backend:** Classes (Services/Controllers), Repository Pattern, Decorators.

### 0.2 Seamless Integration
Seu código deve parecer parte natural do projeto. Use os mesmos linters (ESLint/Prettier) e convenções de nomenclatura.

---

## 1. Paradigma: Pragmatic OOP & Functional (Híbrido)

### 1.1 Classes e Objetos
* **Backend:** O fluxo usa NestJS-like patterns (Express com Decorators/Services).
  - Use Classes para **Serviços**, **Controladores** e **Entidades**.
  - Injete dependências via construtor (DI).
* **Frontend:** Use Functional Components (React). Evite Class Components a menos que forcejado por lib legada (improvável).

### 1.2 Imutabilidade e Estado
* Prefira `const` sempre que possível. Use `let` apenas se reassignment for necessário.
* Evite mutação de parâmetros de função. Retorne novos objetos/arrays (spread operator `...`).

---

## 2. Gerenciamento de Dados

### 2.1 Tipagem (TypeScript Strict)
* **Sem `any`:** Evite `any` a todo custo. Tipagem deve ser explícita ou inferida fortemente.
* Interfaces/Types: Defina contratos claros para DTOs, Props e Responses.
* **Generics:** Use Generics para componentes reutilizáveis e utilitários.

---

## 3. Fluxo de Controle e Assincronismo

### 3.1 Async/Await Obrigatório
* Use `async/await` para todas as chamadas `Promise`.
* **Tratamento de Erro:** Envolva operações assíncronas em blocos `try/catch` nas camadas de Controller/Handler.
* **Não Ignore Promises:** Não deixe Promises "soltas" (floating promises). Use `await` ou `void` explicitamente.

### 3.2 Loops e Iteração
* **`for...of`:** Permitido e encorajado, especialmente com `await`.
* **Funcional (`map`, `filter`, `reduce`):** Preferível para transformações puras de dados em memória.
* **`forEach`:** Permitido, mas cuidado com async dentro dele (não espera Promises).

---

## 4. Tratamento de Erros

### 4.1 Exceções Estruturadas
* Lance erros (`throw new AppError(...)`) que a aplicação saiba tratar (middleware de erro global).
* Não retorne objetos de erro "mudos" (ex: `{ error: 'msg' }`) a menos que a API exija esse formato específico. Use `throw` para interromper fluxo.

### 4.2 Fail Fast
Valide inputs (Joi/Zod) no início. Lance erro imediatamente se inválido.

---

## 5. Padrões de Reuso e Estrutura (SOLID & DRY)

### 5.1 Single Responsibility Principle (SRP)
* Cada classe/função/componente deve ter um motivo para mudar.
* Separe lógica de UI (React) de lógica de negócio (Hooks/Utils).
* Separe rotas (Controller) de regras (Service) e dados (Repository).

### 5.2 Dependency Inversion Principle (DIP)
* Dependa de abstrações (Interfaces), não de implementações concretas (no Backend).
* Injete Services nos Controllers, Repositories nos Services.

### 5.3 Don't Repeat Yourself (DRY)
* Extraia lógica repetida para:
  - **Shared Utils/Helpers** (funções puras).
  - **Hooks Personalizados** (React).
  - **Middlewares** (Express).

---

## 6. Nomenclatura (Padrão JS/TS)

* **Variáveis/Funções/Métodos:** `camelCase` (ex: `getUserById`).
* **Classes/Interfaces/Types/Componentes:** `PascalCase` (ex: `UserService`, `ButtonPrimary`).
* **Arquivos:** `kebab-case` ou `snake_case` (verifique o diretório local).
* **Constantes Globais:** `UPPER_SNAKE_CASE` (ex: `MAX_RETRIES`).
* **Booleanos:** Prefixo `is`, `has`, `should` (ex: `isActive`, `hasPermission`).

---

## 7. Estilo de Código (Linting)

* Configure seu editor para usar o `.eslintrc` e `.prettierrc` do projeto.
* Rode `npm run lint` antes de considerar a tarefa pronta.
* Corrija todos os warnings de linter (não use `eslint-disable` levianamente).

---

## 8. Referência Rápida: O que NÃO fazer

1.  ❌ **NUNCA** deixe `any` no código final.
2.  ❌ **NUNCA** ignore erros de Promise (`.catch()` vazio ou sem `await`).
3.  ❌ **NUNCA** misture lógica de banco (SQL/TypeORM) diretamente na View/Controller.
4.  ❌ **NUNCA** hardcode segredos/chaves no código; use variáveis de ambiente.
5.  ❌ **NUNCA** use `var`. Use `const` ou `let`.
