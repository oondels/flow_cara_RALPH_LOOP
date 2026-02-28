# Testing Strategy (Flow Care)

Este documento define a estratégia de testes automatizados para o projeto **Flow Care**.

---

## 1. Filosofia de Testes

### 1.1 Objetivo
Garantir que funcionalidades críticas estejam sempre funcionando e cobertas por regressão.
Previna bugs antes que cheguem a produção.

### 1.2 Pirâmide de Testes (Recomendada)
1. **Unit Tests (Base):** Rápidos, isolados, focados em lógica de negócio pura (Services, Utils).
2. **Integration Tests (Meio):** Validam a comunicação entre componentes (Controller -> Service -> Repo -> DB em memória).
3. **E2E Tests (Topo):** Validam fluxos completos do usuário (Playwright/Cypress).

---

## 2. Padrões de Implementação (Jest/Vitest)

### 2.1 Localização
* Testes devem estar próximos ao código fonte (`__tests__`) ou em `src/tests`.
* Sufixo do arquivo: `.spec.ts` ou `.test.ts`.

### 2.2 Estrutura do Teste
* **Arrange:** Configurar mocks e dados iniciais.
* **Act:** Executar a função/método sob teste.
* **Assert:** Verificar o resultado esperado e efeitos colaterais.

### 2.3 Mocks
* Use mocks para dependências externas (ex: TypeORM Repositories, APIs externas).
* Use `jest.spyOn()` ou `vitest.spyOn()` para verificar chamadas.
* Em testes de Integração, prefira usar um banco em memória ou container Docker temporário se possível.

---

## 3. Cobertura

### 3.1 O que testar?
* **Obrigatório:** Services (Lógica de Negócio), Utils (Complexidade Algorítmica).
* **Recomendado:** Controllers (Validação de Input/Output). Repositories (Queries Customizadas).
* **Opcional:** DTOs simples, Getters/Setters triviais.

### 3.2 Métricas
* Busque cobertura > 80% em lógica crítica.
* Não persiga 100% cegamente; foque em caminhos críticos e edge cases.

---

## 4. Execução

### 4.1 Scripts
* `npm test`: Roda todos os testes unitários.
* `npm run test:watch`: Roda em modo watch (TDD).
* `npm run test:cov`: Roda com coverage report.

### 4.2 CI/CD
* Testes devem rodar automaticamente em Pull Requests.
* Falha nos testes deve bloquear o merge.
