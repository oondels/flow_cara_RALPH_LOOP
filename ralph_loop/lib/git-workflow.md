# Git Workflow (Flow Care)

## 1. BRANCHING STRATEGY

### 1.1 BRANCH PRINCIPAL
**REGRA**: A branch `main` é a branch principal e representa o código em produção.

### 1.2 PADRÃO DE NOMENCLATURA DE BRANCHES
**REGRA**: Use prefixos descritivos.
- `feat/` - Novas funcionalidades
- `fix/` - Correção de bugs
- `chore/` - Manutenção/Configuração
- `refactor/` - Refatoração

**Exemplo**: `feat/queue-management`, `fix/login-error`

---

## 2. PULL REQUEST WORKFLOW

**REGRA**: **TODAS** as mudanças devem passar por Pull Request (PR) e serem aprovadas (Code Review).
- CI deve passar (Testes unitários + Lint).

---

## 3. COMMIT MESSAGES

### 3.1 CONVENTIONAL COMMITS
**Estrutura**: `[tipo]: [descrição concisa]`

**Tipos**:
- `feat`: Nova feature (relacionada ao usuário/negócio)
- `fix`: Bug fix
- `docs`: Documentação (README, Libs)
- `style`: Formatação, CSS, Lint (não altera lógica)
- `refactor`: Código refatorado (sem alteração de comportamento)
- `test`: Adição ou correção de testes
- `chore`: Build, configs, deps (não altera src)

**Exemplo**: `feat: add patient registration form`

---

## 4. GITIGNORE

**REGRA**: Nunca commite arquivos de ambiente ou dependências.
- `node_modules/`
- `.env`, `.env.local`, `.env.*.local`
- `.next/`, `dist/`, `build/`
- Arquivos de log de debug (`npm-debug.log`)
- Arquivos de Spec Temporários (`TASKS.md`, `CONTEXT.md`) utilizados pelos Agentes Ralph.

---

## 5. GIT WORKTREES (Opcional)

Para trabalho paralelo em múltiplas features sem conflito de pasta e dependências locais:

```bash
git worktree add ../flow-care-feat-xyz -b feat/feature-xyz
```
Isso cria uma pasta isolada que compartilha o histórico git mas tem seu próprio estado de arquivos.
