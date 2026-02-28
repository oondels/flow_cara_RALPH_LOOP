# Universal Folder Structure (Flow Care)

Esta especificação define a organização de diretórios para o monorepo **Flow Care**.

## 1. Regras Globais de Arquitetura

### 1.1 Monorepo Root
O projeto é dividido em dois contextos principais na raiz:
- `flowcare_app/`: Frontend (Next.js 15, React, Tailwind).
- `flow_care_api/`: Backend (Node.js, Express, TypeORM).

### 1.2 Clean Architecture & DDD (Backend)
O backend (`flow_care_api`) segue uma arquitetura em camadas concêntricas:
- **Core:** Entidades e Regras de Negócio (Agnóstico a Framework).
- **Application:** Casos de Uso (Services).
- **Adapter/Infra:** Controles de Entrada (Controllers), Acesso a Dados (Repositories) e Integrações (Providers).

---

## 2. Estrutura do Backend (`flow_care_api/src`)

```text
src/
├── modules/           # Organização por Domínio (Feature-based)
│   ├── auth/          # Ex: Autenticação
│   ├── appointments/  # Ex: Agendamentos
│   └── patients/      # Ex: Pacientes
│       ├── dtos/             # Data Transfer Objects (Input/Output)
│       ├── infra/            # Implementações concretas
│       │   ├── typeorm/      # Entidades e Repositórios TypeORM
│       │   └── http/         # Controllers e Rotas Express
│       ├── services/         # Casos de Uso / Regras de Negócio
│       └── providers/        # Providers específicos do módulo
├── shared/            # Código compartilhado entre módulos
│   ├── infra/
│   │   ├── typeorm/   # Migrations e Configuração de BD
│   │   └── http/      # Server, Middlewares, Rotas Globais
│   ├── container/     # Injeção de Dependência (tsyringe ou manual)
│   └── errors/        # AppError e tratamento de exceções
└── config/            # Configurações de libs (upload, mail, etc)
```

### Detalhamento das Camadas (Modules)
* **dtos/**: Interfaces que definem o formato dos dados (IUserDTO).
* **infra/typeorm/entities/**: Classes anotadas com `@Entity`.
* **infra/typeorm/repositories/**: Implementação dos repositórios usando TypeORM.
* **infra/http/controllers/**: Recebem Req/Res, chamam Services e retornam resposta.
* **services/**: Classes com a lógica de negócio real (`CreateAppointmentService`).
* **repositories/**: Interfaces (contratos) dos repositórios (Dependency Inversion).

---

## 3. Estrutura do Frontend (`flowcare_app/`)

O frontend segue o padrão **App Router** do Next.js 15.

```text
src/
├── app/               # Rotas e Páginas (App Router)
│   ├── (auth)/        # Grupo de rotas de autenticação
│   ├── (dashboard)/   # Grupo de rotas do painel
│   ├── api/           # Route Handlers (se necessário)
│   ├── layout.tsx     # Layout Root
│   └── page.tsx       # Home
├── components/        # Componentes Reutilizáveis
│   ├── ui/            # Componentes Base (Button, Input) - Shadcn/UI
│   ├── forms/         # Componentes de Formulário Comuns
│   └── layout/        # Header, Sidebar, Footer
├── lib/               # Utilitários e Configurações
│   ├── utils.ts       # Helpers (clsx, tailwind-merge)
│   └── axios.ts       # Cliente HTTP configurado
├── hooks/             # Custom React Hooks
├── types/             # Definições de Tipos TypeScript globais
└── styles/            # CSS Global
```

### Detalhamento App Router
* **page.tsx**: A UI da rota.
* **layout.tsx**: O wrapper da rota (persistente).
* **loading.tsx**: UI de carregamento (Suspense).
* **error.tsx**: UI de erro (Error Boundary).
* **route.ts**: API Endpoint (Backend-for-Frontend).
