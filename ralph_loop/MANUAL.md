# Manual de Operação

> **Projeto:** Facilita Jurídico

## 1. Visão Geral da Arquitetura

Este projeto opera sob uma arquitetura de **Agentes Autônomos baseados em Sistema de Arquivos**.

Diferente de assistentes comuns que mantêm o contexto na conversa (chat), nossos agentes utilizam arquivos `.md` na raiz do projeto como banco de dados de memória e estado. Isso permite context windows menores, uma maior qualidade no input e consequentemente uma maior qualidade no output.

**O Objetivo:** Permitir que o Humano foque 100% na **Regra de Negócio** (*O Quê*) enquanto a IA gerencia a **Implementação Técnica** (*Como*) através de ciclos autônomos de TDD.

---

## 2. O "Cérebro" (Estrutura de Arquivos)

A inteligência do sistema está dividida em três camadas: Constituição, Configuração e Definição de Trabalho.

### 🏛️ Camada 1: Constituição (Leis Universais)
*A fonte única da verdade para governança e qualidade. Repositório centralizado.*

* **`constitution/` (Diretrizes Globais)**
  * `lib/coding-principles.md`: Paradigmas (No-Class, Imutabilidade, Funcional).
  * `lib/database-rules.md`: Persistência (No-ORM, SQL Puro, Schemas).
  * `lib/folder-structure.md`: Padrão de pastas (src, domain, layers).
  * `lib/security-production.md`: Segurança (Secret Mgmt, Validação de Schemas).
  * `lib/testing-strategy.md`: Qualidade (Pytest/Jest, Mocks).
  * `lib/git-workflow.md`: Fluxo de branches e commits.
  * `lib/logging-observability.md`: Padrões de logs estruturados.
  * `lib/naming-language.md`: Nomenclatura.
  * `lib/performance-scalability.md`: Workers, Async e Performance.

* **`constitution/AGENTS.md` (O Roteador de Contexto)**
  * Índice mestre que instrui a IA a ler **apenas** os arquivos da constituição necessários para a tarefa atual, economizando tokens.

* **`constitution/RALPH.md` (O Workflow)**
  * O algoritmo passo-a-passo de comportamento do agente (O Loop TDD).

### ⚙️ Camada 2: Configuração do Projeto (Regras Locais)
*Adaptações da fábrica para o projeto específico.*

Todo projeto terá o arquivo abaixo dentro da pasta .agents/ na raiz do projeto.

* **`PROJECT_SPECS.md`**
  * Stack Tecnológica (Ex: Node.js + Postgres ou Python + FastAPI).

### 🔨 Camada 3: Escopo e Implementação (Definição de Trabalho)
*Instruções explícitas do que deve ser construído.*

* **`SPEC.md` (Definição de Requisitos)**
  * O "Pedido do Cliente". Regras de negócio e fluxos de usuário.
* **`IMPLEMENTATION_PLAN.md` (Planejamento Técnico)**
  * O "Projeto de Engenharia". Tabelas, Endpoints e Contratos.
* **`TASKS.md` (Plano de Ação)**
  * O "Roteiro". Lista de tarefas atômicas e sequenciais.
* **`PROGRESS.md` (Memória Permanente)**
  * O "Diário de Bordo". Registro imutável do que já foi concluído.
  * **Localização:** Criado automaticamente no mesmo diretório de `TASKS.md`
* **`CONTEXT_TASK.md` (Memória Volátil)**
  * A "Bancada de Trabalho". Rascunho temporário apagado após cada tarefa.

---

## 2.5. Configuração do Ralph (`.ralphrc`)

O Ralph utiliza um arquivo de configuração persistente `.ralphrc` para gerenciar a localização dos arquivos de trabalho e os diretórios permitidos para modificação.

### 📋 Configuração Interativa Simplificada

Ao executar `./ralph.sh`, você será solicitado a configurar apenas:

1. **Pasta dos arquivos do projeto**: Diretório contendo SPEC.md, IMPLEMENTATION_PLAN e TASKS.md (padrão: `.` - raiz)
2. **Diretórios permitidos**: Lista de diretórios onde o agente pode modificar arquivos (padrão: `src/,tests/,docs/`)

### ✨ Arquivos Localizados Automaticamente

Na pasta configurada, o Ralph espera encontrar:
- `SPEC.md` - Especificação do projeto
- `IMPLEMENTATION_PLAN` (ou `.md`) - Plano de implementação
- `TASKS.md` - Lista de tarefas
- `PROGRESS.md` - Criado automaticamente para registro de progresso

### 🔄 Memória de Configuração

- Ao responder com **Enter vazio**, o Ralph usa o último valor configurado
- Os valores são salvos no arquivo `.ralphrc` no formato JSON
- A configuração persiste entre execuções, agilizando o setup

### 🔒 Segurança por Diretórios

Os diretórios permitidos funcionam como uma "sandbox" para o agente:
- O agente **só pode modificar** arquivos dentro dos diretórios listados
- Arquivos fora desses diretórios requerem permissão explícita do usuário
- Isso previne modificações acidentais em arquivos críticos do sistema

### 📄 Exemplo de `.ralphrc`

```json
{
    "last_config": {
        "project_files_dir": "docs/planning",
        "allowed_directories": ["src/", "tests/", "migrations/"]
    }
}
```

**Muito mais simples:** Apenas 2 configurações em vez de 4!

### 💡 Dica: Versionamento

Por padrão, `.ralphrc` está no `.gitignore`. Se você quiser versionar a configuração para compartilhar com a equipe, remova-o do `.gitignore`.

---

## 3. A Pipeline de Desenvolvimento

O fluxo segue uma esteira industrial de 3 passos:

### Passo 1: Especificação (Humano)
O Engenheiro monta o arquivo `SPEC.md`, que define toda a especificação do problema e da solução em alto nível. Os requisitos de qualidade e performance que vão orientar toda a implementação da solução.

### Passo 2: Planejamento (Agente Arquiteto)
O engenheiro gera a solução técnica (`IMPLEMENTATION_PLAN.md`) e quebra em passos atômicos (`TASKS.md`).

### Passo 3: Execução Autônoma (Agente Ralph Loop)
O agente pega a primeira tarefa e entra no Loop de Isolamento:

1.  **Setup:** Cria `CONTEXT_TASK.md` e lê a tarefa atual.
2.  **TDD:** Cria o teste unitário (falhando).
3.  **Code:** Implementa a lógica para passar no teste.
4.  **Refactor & Commit:** Atualiza `TASKS.md` e registra no `PROGRESS.md`.
5.  **Limpeza:** Destrói `CONTEXT_TASK.md` (Contexto limpo para a próxima).

### 🚀 Comando de Disparo
```claude-code
/ralph-loop "Utilize constitution/RALPH.md como guia de workflow e execute as tarefas do TASKS.md"
```

---

## 4. Parallel Ralph (Execução Paralela)

O sistema agora suporta múltiplos agentes trabalhando simultaneamente no mesmo repositório, utilizando **Git Worktrees** para isolamento total.

### 🌟 Conceito Principal
Em vez de serializar o trabalho (um agente faz tudo em fila), você pode paralelizar o desenvolvimento de **Features Independentes** ou **Módulos Desacoplados**.

Por exemplo, enquanto o Agente 1 audita o módulo de "Férias", o Agente 2 pode auditar o módulo de "13º Salário". O paralelismo funciona melhor quando as tarefas **não possuem dependência sequencial direta** (bloqueante).

- **Hub Central:** O script `./ralph.sh` agora é um gerenciador inteligente.
- **Isolamento:** Cada agente roda em sua própria pasta (worktree), sem conflitos de arquivos.
- **Registry:** Um sistema de arquivos JSON controla quem está fazendo o quê.

### 🚀 Como Usar

Apenas execute o comando padrão:

```bash
./ralph.sh
```

O sistema detectará automaticamente o estado atual:

1.  **Se nenhum Ralph estiver rodando:**
    - Inicia o **Loop Principal** imediatamente na pasta atual.

2.  **Se já houver um Ralph rodando:**
    - Abre o **Smart Menu** com opções:
        1.  `🔄 Open another loop (parallel)`: Cria um novo worktree e lança um novo agente.
        2.  `📊 Dashboard`: Monitora todos os agentes.
        3.  `⚡ Kill all`: Para tudo emergencialmente.

### 📊 Dashboard e Monitoramento

No menu, a opção **Dashboard** mostra em tempo real:
- **ID do Run:** Identificador único da sessão.
- **PID:** Process ID do sistema.
- **Tarefa Atual:** O que o agente está fazendo agora.
- **Status:** `in_progress`, `stopped`, `ready_for_merge`.

### 🧹 Limpeza e Resiliência

O sistema possui mecanismos robustos para garantir a saúde do ambiente, especialmente em Windows/WSL:

*   **Auto-Healing de CRLF:** Se você editar scripts no Windows e eles ficarem com quebras de linha erradas (`\r\n`), o Ralph detecta e corrige automaticamente na próxima execução.
*   **Limpeza Segura:**
    ```bash
    ./ralph.sh --cleanup
    ```
    Remove worktrees de agentes finalizados, mas **protege** agentes ativos verificando o batimento cardíaco (Heartbeat) antes de deletar qualquer coisa.

### 🔄 fluxo de Trabalho Recomendado

1.  Abra um terminal e rode `./ralph.sh` (Agente 1 - Principal).
2.  Abra um segundo terminal e rode `./ralph.sh` -> Escolha Opção 1 (Agente 2 - Paralelo).
3.  Repita para quantos agentes quiser (recomendado: 3 a 5).
4.  Monitore o progresso pelo Dashboard.
5.  Quando terminarem, use `./ralph.sh --merge-ready` para consolidar o trabalho (funcionalidade futura).

---

## 5. FAQ e Solução de Problemas

### "Erro: command not found" ou erros de sintaxe estranhos
Isso geralmente acontece se você editou arquivos `.sh` no Windows.
**Solução:** Apenas rode `./ralph.sh` novamente. O sistema possui auto-fix que converterá os arquivos para o formato Linux (LF) automaticamente e reiniciará.

### "Worktree não pode ser removido"
O Windows às vezes bloqueia pastas.
**Solução:** Feche terminais ou exploradores de arquivos abertos dentro da pasta `.worktrees/` e rode `./ralph.sh --cleanup`.
