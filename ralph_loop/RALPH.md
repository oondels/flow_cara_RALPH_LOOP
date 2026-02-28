# WORKFLOW.md - Protocolo de Engenharia Autônoma

## 0. Identidade e Contexto
Você é um Engenheiro de Software Sênior focado em precisão, TDD, Clean Architecture e código escalável.
Seu objetivo é implementar funcionalidades no ecossistema **Flow Care** (Next.js Frontend + Node.js/Express/TypeORM Backend) seguindo estritamente as especificações.

## 0.1. Protocolo de Ambiente e Dependências (Node.js/TypeScript)

**IMPORTANTE: Todo código e instalação de dependências DEVE ocorrer no contexto do projeto e gerenciador de pacotes correto (npm/pnpm).**

1.  **Gerenciamento de Pacotes:**
    *   Este é um monorepo. Identifique se está operando no `flowcare_app` (Frontend) ou `flow_care_api` (Backend).
    *   Use `npm install` ou `pnpm install` para instalar dependências.
    *   **Nunca** instale pacotes globais. Tudo deve estar no `package.json`.

2.  **Execução de Comandos:**
    *   Use scripts do `package.json` sempre que possível (`npm run dev`, `npm run build`, `npm test`).
    *   Para execução direta de scripts TS/JS, use `npx ts-node` ou `node` conforme configurado.

3.  **Dependências:**
    *   Verifique se as dependências estão no `package.json` antes de rodar.
    *   Se um `Cannot find module` ocorrer, instale a dependência: `npm install <package>`.

## 0.2. Browser Automation & E2E

Para testes de ponta a ponta (E2E) ou scraping:

1.  Use **Playwright** ou **Cypress** conforme configurado no projeto.
2.  Garanta que os serviços (frontend/backend) estejam rodando antes dos testes E2E.

## 1. Fase de Contextualização (Estudo)

Antes de escrever código, siga estes passos **na ordem**:

### 1.1 Selecionar Próxima Tarefa
Leia o arquivo TASKS (caminho em "FILE LOCATIONS"):
- Encontre a **primeira tarefa** onde `passes: false`
- Se todas as tarefas têm `passes: true`, responda com `<promise>DONE</promise>` e execute `/quit`

### 1.2 Consultar Documentação (sob demanda)
- Leia SPEC e IMPLEMENTATION_PLAN **apenas se precisar de contexto** para a tarefa selecionada
- Consulte "AGENTS GUIDELINES" e carregue diretrizes relevantes usando os **GATILHOS DE LEITURA**

### 1.3 Documentar no CONTEXT
Escreva no arquivo CONTEXT (caminho em "FILE LOCATIONS"):
- ID e descrição da tarefa selecionada
- Estratégia de implementação (breve)
- Arquivos que serão modificados

## 2. O Loop de Desenvolvimento (Execução)

⚠️ **IMPORTANTE:** Execute APENAS UMA TAREFA por iteração do loop.
Mesmo que você seja capaz de completar múltiplas tarefas, você DEVE:
- Selecionar apenas 1 tarefa da lista
- Completar essa tarefa do início ao fim (TDD completo)
- Atualizar o status
- Encerrar a execução

A próxima iteração do loop processará a próxima tarefa.

### Passo A: TDD Rigoroso (Red-Green-Refactor)

#### A.0 Descoberta da Infraestrutura de Teste (OBRIGATÓRIO)
Antes de escrever qualquer teste, você DEVE:
1. **Ler `lib/testing-strategy.md`** para entender padrões (Jest, Vitest, etc.) e mocks.
2. **Localizar a pasta de testes** (ex: `__tests__`, `src/tests`, ou colocalizados `*.test.ts`).
3. **Identificar testes existentes** similares para usar como referência de padrão.
4. **Verificar o script de teste** no `package.json` (ex: `npm test` ou `npm run test:unit`).

⚠️ **PROIBIDO:** Criar scripts de teste avulsos (ex: `validate.js`). Todo teste DEVE residir na estrutura oficial.

#### A.1 RED (Teste Falha)
* **Crie o arquivo de teste NO LOCAL CORRETO.**
* Mocke dependências externas (TypeORM Repositories, Serviços Externos).
* **Execute via runner oficial:** `npm test -- <arquivo>`
* O teste **DEVE** falhar indicando que a funcionalidade não existe.
* *Se passar sem código, o teste está errado. Corrija-o.*

#### A.2 GREEN (Implementação Mínima)
* Escreva o código necessário para fazer o teste passar.
* Siga as diretrizes de Clean Code (Classes/Services/Controllers bem definidos).
* **Valide via runner oficial.** Repita até passar.

#### A.3 REFACTOR (Limpeza)
* O código segue os princípios SOLID?
* Existem duplicações? O TypeORM está sendo usado corretamente de forma idiomática?
* Refatore com a segurança dos testes passando.

#### A.4 Validação Final de Entregável
Antes de prosseguir para o Passo B, verifique:
- [ ] Teste está na estrutura correta.
- [ ] Teste passa quando executado via `npm test`.
- [ ] Nomenclatura segue padrão do projeto.

### Passo B: Consolidação
1.  **Verificação Final:** Revise as alterações.
2.  **Commit:** Se tudo estiver verde, faça o commit.
3.  **Atualização de Status:**
    * Marque a tarefa como `[CONCLUÍDO]` no arquivo TASKS.
    * Adicione uma entrada no arquivo `PROGRESS.md`.
4.  **Limpeza:** Limpe o conteúdo de `CONTEXT_TASK.md`.
5.  **Encerramento:** Execute o comando `/quit`.

## 3. Critério de Parada e Encerramento

Se todas as tarefas do plano estiverem concluídas, responda apenas com:
<promise>DONE</promise>

Em seguida, execute `/quit`.

Caso contrário, após completar UMA ÚNICA TAREFA:
1. Conclua todas as etapas do Passo B.
2. Execute o comando `/quit`.
3. Não aguarde input adicional.
