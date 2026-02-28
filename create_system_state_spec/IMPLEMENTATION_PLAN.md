## Visão geral
Este plano implementa a descoberta do **System State** do projeto Flow Care (Monorepo Next.js/Node.js).

O resultado será um arquivo `SYSTEM_STATE.md` detalhado que servirá de "mapa" para futuros desenvolvimentos e implantação de features.

## Arquivos a manter
- `specs/system/SYSTEM_STATE.md` (Resultado Final)
- `specs/system/SYSTEM_STATE_EVIDENCE_INDEX.md` (Evidências detalhadas durante a execução)

---

## 2. Padrões de Execução (Ralph Loop)

### 2.1 Foco e Iteração
Cada iteração deve focar em **UMA CAMADA** do sistema (Backend ou Frontend) para garantir profundidade.
Não tente mapear tudo de uma vez.

### 2.2 Comandos Úteis
- **Listar Diretórios:** `ls -R src/modules` (Backend) ou `ls -R src/app` (Frontend).
- **Buscar Padrões:** Use `grep -r "class .*Entity"` para achar Entidades TypeORM.
- **Entender Dependências:** Leia `package.json` para saber as bibliotecas instaladas.

---

## 3. Plano de Execução (Passo a Passo)

### M0: Reconhecimento Inicial (Root & Config)
**Objetivo:** Entender a estrutura macro do Monorepo.
- [ ] Listar raiz do projeto (`ls -la`).
- [ ] Ler `flowcare_app/package.json` (Frontend Deps).
- [ ] Ler `flow_care_api/package.json` (Backend Deps).
- [ ] Verificar `docker-compose.yml` (Serviços: PostgreSQL, Redis?).

### M1: Backend Deep Dive (`flow_care_api`)
**Objetivo:** Mapear Entidades, Rotas e Módulos.
- [ ] **Database:** Listar todas as Entidades TypeORM em `src/modules/**/infra/typeorm/entities`.
  - *Evidência:* Tabela Markdown (Nome da Entidade -> Arquivo).
- [ ] **API:** Listar todas as Rotas em `src/shared/infra/http/routes` e controllers.
  - *Evidência:* Lista de endpoints (METHOD /path -> Controller).
- [ ] **Modules:** Mapear quais domínios existem (`users`, `hospitals`, `queues`).
- [ ] **Auth:** Entender como funciona a autenticação (`src/modules/auth`). (Passport? JWT?).

### M2: Frontend Deep Dive (`flowcare_app`)
**Objetivo:** Mapear Páginas, Componentes e Integrações.
- [ ] **Sitemap:** Listar estrutura de pastas em `src/app` (App Router).
  - *Evidência:* Árvore de rotas (`/login`, `/dashboard`, `/patients`).
- [ ] **Components:** Listar componentes de UI em `src/components/ui` (Shadcn?).
- [ ] **API Client:** Como o front chama o back? (`src/services/api`? Axios? Server Actions?).
- [ ] **Auth:** Como o front gerencia sessão? (NextAuth? Context API?).

### M3: Infra e Qualidade
**Objetivo:** Mapear Testes e Configurações de Deploy.
- [ ] **Testes:** Existem testes unitários (`.spec.ts`)? Onde estão? (`src/modules/**/services/*.spec.ts`?).
- [ ] **Migrations:** Verificar pasta de migrations (`src/shared/infra/typeorm/migrations`).
- [ ] **Logs:** Como os logs são configurados? (Winston? Console?).

### M4: Consolidação
**Objetivo:** Gerar o `SYSTEM_STATE.md` final.
- [ ] Compilar todas as evidências em um documento estruturado.
- [ ] Listar Gaps e Débitos técnicos encontrados.
- [ ] Listar "Unknowns" (o que não ficou claro).

---

## Critérios de Aceite (Definition of Done)
- [ ] `SYSTEM_STATE.md` criado e preenchido.
- [ ] Diagrama mental do backend está claro.
- [ ] Sitemap do frontend está claro.
- [ ] Pontos de integração (API Routes) estão mapeados.
- [ ] Configuração de autenticação (Front e Back) explicada.