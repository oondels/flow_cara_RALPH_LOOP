# System State - Evidence Index

**Purpose:** Track all evidence (file paths, command outputs, discoveries) used to populate SYSTEM_STATE.md

**Rules:**
1. Every claim in SYSTEM_STATE.md MUST have evidence here
2. Use exact file paths from repository
3. Include command outputs when relevant
4. Mark UNKNOWN when evidence cannot be found

---

## Evidence by Section

### 1. Visão Geral da Arquitetura

#### 1.1 Stack Tecnológico

**TASK-003: Tech Stack Documentation**
**Date:** 2026-02-10

**Files Analyzed:**

**Frontend Configuration Files:**
1. `/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/package.json`
   - Framework: Next.js 15.2.4
   - React: 18.2.0
   - TypeScript: 5.x
   - UI Libraries: Extensive Radix UI ecosystem (40+ components)
   - Form: react-hook-form 7.54.1, zod 3.24.1
   - Styling: Tailwind CSS 3.4.17, Framer Motion 12.9.2
   - Scripts: dev, build, start, lint

2. `/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/tsconfig.json`
   - Target: ES6
   - Module: esnext
   - Module Resolution: bundler
   - JSX: preserve (Next.js)
   - Path aliases: @/* → ./

3. `/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/next.config.mjs`
   - Next.js configuration with experimental features
   - ESLint/TypeScript build error ignoring (development mode)
   - Image optimization disabled
   - Webpack build workers enabled

4. `/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/tailwind.config.ts`
   - Dark mode: class-based
   - Custom theme with Flow Care brand colors (primary teal #26a69a)
   - Extended colors: success, warning palettes
   - Animations: accordion-down, accordion-up
   - Plugin: tailwindcss-animate

**Backend Configuration Files:**
1. `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/package.json`
   - Framework: Express 5.1.0
   - TypeScript: 5.8.3
   - ORM: TypeORM 0.3.22
   - Database Driver: pg (PostgreSQL) 8.14.1
   - Cache: redis 4.7.0
   - Auth: passport 0.7.0, passport-google-oauth20, jsonwebtoken 9.0.2, bcrypt 5.1.1
   - Validation: joi 17.13.3
   - Email: nodemailer 6.10.1
   - Logging: winston 3.17.0
   - Security: helmet 8.1.0, cors 2.8.5
   - Scripts: dev (ts-node-dev), dev-win (nodemon), build (tsc)

2. `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/tsconfig.json`
   - Target: ES2020
   - Module: commonjs
   - Decorators: enabled (experimentalDecorators, emitDecoratorMetadata)
   - Root: ./src
   - Output: ./dist
   - Strict mode: enabled

3. `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/Dockerfile`
   - Base Image: node:20-alpine (both builder and production)
   - Build Process: Multi-stage (builder + production)
   - Exposed Port: 6752
   - Entry Point: node dist/index.js

4. `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/docker-compose.yml`
   - Service: flow_care_api
   - Port Mapping: 2512:2512
   - Environment: DEV_ENV=production

**Runtime Environment:**
- Node.js: 20 (Alpine Linux) - confirmed via Dockerfile
- Package Manager: npm (both projects have package-lock.json)
- TypeScript Compiler: tsc (both projects)

**Canonical Commands:**

Frontend (flowcare_app):
```bash
npm run dev    # Next.js development server
npm run build  # Production build
npm start      # Production server
npm run lint   # ESLint
```

Backend (flow_care_api):
```bash
npm run dev       # Development with ts-node-dev (Linux/Mac)
npm run dev-win   # Development with nodemon (Windows)
npm run build     # Compile TypeScript to dist/
docker-compose up # Run in Docker container
```

**UNKNOWNs Identified:**
- Frontend API client library not explicitly declared (likely using native fetch or axios - not found in package.json)
- No test commands found in either package.json
- No linting configuration found for backend
- No CI/CD configuration files detected (.github/workflows/, .gitlab-ci.yml, etc.)

#### 1.2 Diagrama de Diretórios

**Command:** `find . -maxdepth 3 -type d -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/.next/*' -not -path '*/dist/*'`

**Directory Structure Evidence:**
```
Root Level:
- .ralph/                    # Ralph automation framework logs and metrics
- create_system_state_spec/  # Current task specification directory
- flowcare_app/              # Frontend Next.js application
- flow_care_api/             # Backend Node.js/Express API
- ralph_loop/                # Ralph loop configuration and libraries
- specs/                     # System specifications directory

Frontend (flowcare_app/):
- app/                       # Next.js 15 App Router directory
  - components/              # Reusable components
    - scheduling/            # Scheduling-related components
    - ui/                    # Shadcn/UI components library
  - dashboard/               # Dashboard pages
    - admin/                 # Admin section
    - appointments/          # Appointments management
    - forecast/              # Forecast feature
    - hospitals/             # Hospital management
    - inventory/             # Inventory management
    - queue/                 # Queue management
    - subscriptions/         # Subscriptions management
    - telemedicine/          # Telemedicine feature
    - users/                 # User management
    - wearables/             # Wearables integration
  - hooks/                   # Custom React hooks
  - lib/                     # Utility libraries
  - types/                   # TypeScript type definitions
- public/                    # Static assets
- styles/                    # Global styles

Backend (flow_care_api/):
- src/
  - config/                  # Configuration files
  - middlewares/             # Express middlewares
  - models/                  # TypeORM entity models
  - providers/               # External service providers
    - mail/                  # Email provider
  - routes/                  # API route definitions
  - schemas/                 # Validation schemas (Joi)
  - services/                # Business logic services
  - types/                   # TypeScript type definitions
  - utils/                   # Utility functions
- logs/                      # Application logs
```

**Package.json Analysis:**
- Frontend: `/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/package.json`
  - Name: "my-v0-project"
  - Next.js 15.2.4
  - React 18.2.0
  - Extensive Radix UI components
  - Form handling: react-hook-form, zod
  - Charts: recharts
  - Date handling: date-fns, react-day-picker

- Backend: `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/package.json`
  - Name: "flow_care_api"
  - Express 5.1.0
  - TypeORM 0.3.22
  - PostgreSQL (pg 8.14.1)
  - Redis 4.7.0
  - Authentication: passport, jsonwebtoken, bcrypt
  - Validation: Joi
  - Logging: Winston
  - Email: nodemailer

**Files Discovered:**

Backend Models (flow_care_api/src/models/):
- Hospital.ts
- HospitalCounters.ts
- Patient.ts
- Queue.ts
- QueueEntry.ts
- User.ts

Backend Routes (flow_care_api/src/routes/):
- auth.route.ts
- hospital.route.ts
- patient.route.ts
- queue.route.ts
- verify.route.ts

Backend Services (flow_care_api/src/services/):
- AuthService.ts
- AuthTokenService.ts
- HospitalService.ts
- MailService.ts
- PatientService.ts
- QueueService.ts
- UserService.ts
- VerificationService.ts

Frontend Dashboard Pages:
- admin/
- appointments/
- forecast/
- hospitals/
- inventory/
- queue/
- subscriptions/
- telemedicine/
- users/
- wearables/

Frontend UI Components (partial list - 40+ components):
- accordion, alert-dialog, avatar, badge, button, calendar, card, carousel, chart, checkbox, command, dialog, form, input, label, etc.
- All following Shadcn/UI patterns

#### 1.3 Current Architecture - Entry Points and Component Flows

**TASK-005: Identify Entrypoints and Macro Architecture**
**Date:** 2026-02-10

**Files Analyzed:**

1. **Backend Entry Point:**
   - `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/index.ts`
     - Main Express application entry point
     - Port: 2512
     - Middleware stack: CORS, express.json(), cookie-parser
     - Routes registered: auth, verify, hospitals, queues, patients
     - Database initialization via TypeORM
     - Error handling middleware

2. **Database Configuration:**
   - `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/database.ts`
     - TypeORM DataSource configuration
     - Database: PostgreSQL
     - Entities: User, Hospital, Queue, QueueEntry, Patient, HospitalCounters
     - `synchronize: true` (⚠️ should be false in production)

3. **Backend Routes:**
   - `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/routes/auth.route.ts`
     - Authentication endpoints
     - Login flow (lines 166-199)
     - Google OAuth flow (lines 19-65)
     - Registration endpoints (patient, admin, doctor)
     - Token refresh (lines 202-254)
     - Logout (lines 256-269)

4. **Backend Services (3-Layer Architecture):**
   - `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/services/`
     - AuthService.ts - Authentication logic
     - AuthTokenService.ts - JWT token management
     - UserService.ts - User CRUD operations
     - HospitalService.ts - Hospital management
     - PatientService.ts - Patient data handling
     - QueueService.ts - Queue operations
     - VerificationService.ts - Email/account verification
     - MailService.ts - Email sending

5. **Frontend Entry Point:**
   - `/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/app/layout.tsx`
     - Root layout with ThemeProvider
     - Global font configuration (Inter)
     - Language: pt-BR
     - Title: "FlowCare | Sistema de Gestão de Saúde"

   - `/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/app/page.tsx`
     - Root page: Login screen
     - Renders LoginForm component

6. **Frontend Dashboard Structure:**
   - `/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/app/dashboard/`
     - Main dashboard layout and page
     - 10 feature modules: admin, appointments, forecast, hospitals, inventory, queue, subscriptions, telemedicine, users, wearables

**Commands Executed:**

```bash
# Backend structure discovery
ls -la /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/
ls -la /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/
ls -la /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/routes/
ls -la /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/services/

# Frontend structure discovery
ls -la /mnt/c/Users/vidal/Documents/flow-care/flowcare_app/
ls -la /mnt/c/Users/vidal/Documents/flow-care/flowcare_app/app/
ls -la /mnt/c/Users/vidal/Documents/flow-care/flowcare_app/app/dashboard/
```

**Architecture Patterns Identified:**

1. **Backend 3-Layer Architecture:**
   - Layer 1: Routes (HTTP/Request handling)
   - Layer 2: Services (Business logic)
   - Layer 3: TypeORM Models (Data access)

2. **Frontend Next.js App Router:**
   - Server Components (default)
   - Client Components (interactive)
   - File-based routing

3. **Communication Pattern:**
   - Frontend → Backend API calls (TBD: fetch/axios)
   - Cookie-based authentication (JWT + Refresh tokens)
   - CORS-enabled for localhost:3000 and Vercel deployment

**Primary Flow Documented:**

**User Login Flow (Username/Password):**
1. User submits LoginForm → POST /api/auth/login
2. Backend validates credentials (AuthService)
3. Backend generates JWT + refresh token (TokenService)
4. Backend sets httpOnly cookies
5. Frontend receives response and redirects to /dashboard
6. Protected routes use cookies for authentication

**Evidence:**
- Login endpoint: `flow_care_api/src/routes/auth.route.ts:166-199`
- Auth service: `flow_care_api/src/services/AuthService.ts`
- Token service: `flow_care_api/src/services/AuthTokenService.ts`
- Login component: `flowcare_app/app/components/login-form` (referenced in page.tsx)

**External Integrations Identified:**
- PostgreSQL (TypeORM connection)
- Redis (installed, usage TBD)
- Google OAuth (Passport strategy)
- Nodemailer (email sending)

**UNKNOWNs Identified:**
- Frontend API client library (not explicitly in package.json)
- Redis usage patterns (library installed but implementation unclear)
- SMTP configuration for Nodemailer
- Authentication middleware implementation details

---

### 2. Backend State (`flow_care_api`)

#### 2.1 Database Schema
*Evidence pending - to be collected during discovery*

#### 2.2 API Catalog
*Evidence pending - to be collected during discovery*

#### 2.3 Modules
*Evidence pending - to be collected during discovery*

#### 2.4 Infrastructure
*Evidence pending - to be collected during discovery*

---

### 3. Frontend State (`flowcare_app`)

#### 3.1 Sitemap
*Evidence pending - to be collected during discovery*

#### 3.2 Components Inventory
*Evidence pending - to be collected during discovery*

#### 3.3 API Integration
*Evidence pending - to be collected during discovery*

---

### 4. Authentication & Authorization

#### 4.1 Backend Auth
*Evidence pending - to be collected during discovery*

#### 4.2 Frontend Auth
*Evidence pending - to be collected during discovery*

---

### 5. Testing Strategy

**TASK-008: Document Testing Strategy, Fixtures, and Reproducibility**
**Date:** 2026-02-10

**Purpose:** Map all test infrastructure, identify test frameworks, locate fixtures/snapshots, and document test execution commands.

#### Commands Executed:

```bash
# Search for test files in backend source
find /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src -type f \( -name "*.test.ts" -o -name "*.spec.ts" -o -name "*.test.js" -o -name "*.spec.js" \) 2>/dev/null
# Result: No output (no test files in src/)

# Search for test files in frontend
find /mnt/c/Users/vidal/Documents/flow-care/flowcare_app -type f \( -name "*.test.ts" -o -name "*.test.tsx" -o -name "*.spec.ts" -o -name "*.spec.tsx" \) 2>/dev/null | grep -v node_modules
# Result: No output (no test files found)

# Search for test directories
find /mnt/c/Users/vidal/Documents/flow-care -type d \( -name "tests" -o -name "test" -o -name "__tests__" -o -name "spec" \) 2>/dev/null | grep -v node_modules
# Result: /mnt/c/Users/vidal/Documents/flow-care/ralph_loop/tests (only ralph_loop, not project tests)

# Search for test configuration files
find /mnt/c/Users/vidal/Documents/flow-care -maxdepth 3 -type f \( -name "jest.config.*" -o -name "vitest.config.*" -o -name ".vitest*" -o -name "cypress.config.*" -o -name "playwright.config.*" \) 2>/dev/null | grep -v node_modules
# Result: No output (no test configuration files)
```

#### Files Analyzed:

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/package.json`**
   - Scripts section (lines 5-9):
     ```json
     "scripts": {
       "build": "tsc",
       "dev": "NODE_ENV=development ts-node-dev --respawn --transpile-only --ignore-watch node_modules src/index.ts",
       "dev-win": "set NODE_ENV=development && nodemon --watch './src/**/*.ts' --exec ts-node --transpile-only ./src/index.ts"
     }
     ```
   - **Finding:** No test scripts (`test`, `test:unit`, `test:integration`)
   - **Dependencies:** No test frameworks found (Jest, Vitest, Mocha, Chai)
   - **DevDependencies:** TypeScript tooling only, no testing libraries

2. **`/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/package.json`**
   - Scripts section (lines 5-10):
     ```json
     "scripts": {
       "dev": "next dev",
       "build": "next build",
       "start": "next start",
       "lint": "next lint"
     }
     ```
   - **Finding:** No test scripts
   - **Dependencies:** No test frameworks (Jest, Vitest, React Testing Library, Playwright, Cypress)
   - **DevDependencies:** Only build tools (@types/node, @types/react, postcss, tailwindcss, typescript)

3. **Directory Structure Scan:**
   - Backend (`flow_care_api/`):
     - No `__tests__/` directory in `src/`
     - No `tests/` directory at root
     - No `spec/` directory
   - Frontend (`flowcare_app/`):
     - No `__tests__/` directory in `app/`
     - No `e2e/` directory
     - No test-related folders

#### Findings:

**Backend Testing Infrastructure:**
- ❌ **Test Files:** 0 found
- ❌ **Test Framework:** Not installed
- ❌ **Test Scripts:** Not configured
- ❌ **Coverage Tools:** Not configured
- ❌ **Test Directories:** None found
- ❌ **Fixtures/Mocks:** None found
- ❌ **Snapshot Files:** None found

**Frontend Testing Infrastructure:**
- ❌ **Test Files:** 0 found
- ❌ **Test Framework:** Not installed (no Jest/Vitest/RTL)
- ❌ **E2E Framework:** Not installed (no Playwright/Cypress)
- ❌ **Test Scripts:** Not configured
- ❌ **Coverage Tools:** Not configured
- ❌ **Test Directories:** None found
- ❌ **Fixtures/Snapshots:** None found
- ❌ **MSW (API Mocking):** Not installed

**Test Execution Commands:**
- ❌ No test commands available in either project
- ❌ No test:watch, test:coverage, test:e2e, or similar scripts

**Fixtures and Reproducibility:**
- ❌ No golden files found
- ❌ No test fixtures directory
- ❌ No factory functions for test data generation
- ❌ No test database seeding scripts
- ❌ No snapshot files (Jest snapshots)
- ❌ No mock data files

**Test Configuration Files:**
- ❌ No `jest.config.js` or `jest.config.ts`
- ❌ No `vitest.config.js` or `vitest.config.ts`
- ❌ No `cypress.config.ts`
- ❌ No `playwright.config.ts`
- ❌ No `.vitetest` configuration
- ❌ No `setupTests.ts` or `setupFilesAfterEnv.ts`

**Testing Libraries in node_modules:**
- Backend: Only bcrypt's internal tests found (not project tests)
- Frontend: No test-related dependencies

#### Evidence Summary:

**Conclusion:** The Flow Care project has **ZERO testing infrastructure**. Neither the backend nor the frontend has:
- Test files
- Test frameworks
- Test configuration
- Test scripts
- Fixtures or snapshots
- Test data utilities

**Status:** 🔴 **CRITICAL GAP** - No automated testing capability exists

**Recommended Next Steps (Not Implemented):**
1. Install test framework (Jest/Vitest for backend, Vitest + Playwright for frontend)
2. Create test directory structure
3. Implement critical path tests (authentication, queue management)
4. Set up test database and fixtures
5. Configure CI/CD to run tests automatically

**Evidence Files:**
- Backend package.json: `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/package.json`
- Frontend package.json: `/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/package.json`
- Directory scans: No test directories found in `flow_care_api/src/` or `flowcare_app/app/`

---

#### 5.1 Backend Tests
**Status:** ❌ NOT IMPLEMENTED
**Evidence:** See above commands and file analysis

#### 5.2 Frontend Tests
**Status:** ❌ NOT IMPLEMENTED
**Evidence:** See above commands and file analysis

---

### 6. CI/CD & Quality Gates

**TASK-004: CI/CD Pipeline and Quality Gates Mapping**
**Date:** 2026-02-10

**Commands Executed:**
1. `find /mnt/c/Users/vidal/Documents/flow-care -type f \( -name ".gitlab-ci.yml" -o -name "bitbucket-pipelines.yml" -o -name "azure-pipelines.yml" -o -name "Jenkinsfile" \) 2>/dev/null`
   - Result: No files found

2. `find /mnt/c/Users/vidal/Documents/flow-care -type d -name ".github" 2>/dev/null | grep -v node_modules`
   - Result: No .github directories found in project directories (only in node_modules)

3. `ls -la /mnt/c/Users/vidal/Documents/flow-care/.github 2>/dev/null`
   - Result: No .github directory in root

4. `ls -la /mnt/c/Users/vidal/Documents/flow-care/flowcare_app/.github 2>/dev/null`
   - Result: No .github in flowcare_app

5. `ls -la /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/.github 2>/dev/null`
   - Result: No .github in flow_care_api

6. `find /mnt/c/Users/vidal/Documents/flow-care -maxdepth 3 -type f \( -name "Makefile" -o -name "*.mk" -o -name "deploy*" -o -name "ci.sh" -o -name "build.sh" \) 2>/dev/null | grep -v node_modules`
   - Result: No build/deploy scripts found

7. `find /mnt/c/Users/vidal/Documents/flow-care -maxdepth 2 -type f -name "docker-compose*.yml" 2>/dev/null`
   - Result: `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/docker-compose.yml`

8. `find /mnt/c/Users/vidal/Documents/flow-care -maxdepth 2 -type f -name "Dockerfile*" 2>/dev/null`
   - Result: `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/Dockerfile`

**Files Analyzed:**

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/docker-compose.yml`**
   - Service: `flow_care_api`
   - Build: Uses local Dockerfile (build: .)
   - Container name: `flow_care_api`
   - Port mapping: `2512:2512`
   - Environment: `DEV_ENV=production`
   - No health checks defined
   - No volume mounts
   - Single service (no database or redis containers)

2. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/Dockerfile`**
   - Multi-stage build (builder + production)
   - Base image: `node:20-alpine` (both stages)
   - Builder stage:
     - Installs all dependencies
     - Runs `npm run build` (compiles TypeScript)
   - Production stage:
     - Installs only production dependencies (`--only=production`)
     - Copies `dist/` from builder
     - Copies `.env.production`
     - Exposes port `6752`
     - CMD: `node dist/index.js`

3. **`/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/package.json`**
   - Scripts:
     - `dev`: `next dev`
     - `build`: `next build`
     - `start`: `next start`
     - `lint`: `next lint`
   - **Missing:** test, test:unit, test:e2e, test:coverage, prepare (husky)

4. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/package.json`**
   - Scripts:
     - `dev`: `NODE_ENV=development ts-node-dev --respawn --transpile-only --ignore-watch node_modules src/index.ts`
     - `dev-win`: `set NODE_ENV=development && nodemon --watch './src/**/*.ts' --exec ts-node --transpile-only ./src/index.ts`
     - `build`: `tsc`
   - **Missing:** test, lint, test:unit, test:integration, prepare (husky)

**Findings:**

**CI/CD Pipeline Status:**
- ❌ No GitHub Actions workflows (`.github/workflows/` not found)
- ❌ No GitLab CI configuration (`.gitlab-ci.yml` not found)
- ❌ No Bitbucket Pipelines (`bitbucket-pipelines.yml` not found)
- ❌ No Azure Pipelines (`azure-pipelines.yml` not found)
- ❌ No Jenkins configuration (`Jenkinsfile` not found)
- ❌ No CircleCI configuration (`.circleci/config.yml` not found)
- ❌ No Travis CI configuration (`.travis.yml` not found)

**Manual Deployment:**
- ✅ Docker containerization exists (backend only)
- ✅ Docker Compose configuration exists (backend only)
- ❌ Frontend has no Docker configuration
- ❌ No docker-compose.yml at root level (only in flow_care_api/)

**Quality Gates Analysis:**

**Frontend (`flowcare_app`):**
- ✅ Build script exists: `npm run build` (Next.js production build)
- ✅ Linting exists: `npm run lint` (ESLint via Next.js)
- ❌ No test scripts
- ❌ No pre-commit hooks
- ❌ No test coverage configuration
- ❌ No automated security scanning

**Backend (`flow_care_api`):**
- ✅ Build script exists: `npm run build` (TypeScript compilation)
- ❌ No linting script
- ❌ No test scripts
- ❌ No pre-commit hooks
- ❌ No test coverage configuration
- ❌ No automated security scanning

**Pre-commit Hooks:**
- ❌ No `.husky/` directory found
- ❌ No `prepare` script in package.json files
- ❌ No `.git/hooks/` custom hooks detected

**Testing Infrastructure:**
- ❌ No test runner detected (Jest/Vitest/Mocha)
- ❌ No test configuration files found (jest.config.js, vitest.config.ts)
- ❌ No test directories found (`__tests__/`, `tests/`, `*.test.ts`)
- ❌ No E2E framework detected (Playwright, Cypress, Puppeteer)

**Security:**
- UNKNOWN: No automated security scanning tools detected
- UNKNOWN: No Dependabot configuration (`.github/dependabot.yml`)
- UNKNOWN: No Snyk configuration

**Gaps Identified:**
1. No formal CI/CD pipeline implementation
2. No automated testing (unit, integration, or E2E)
3. No code quality automation (linting in backend)
4. No pre-commit validation
5. No test coverage tracking
6. No automated security vulnerability scanning
7. Frontend lacks containerization (only backend has Docker)
8. No staging/production deployment automation
9. No artifact publishing or registry integration
10. No automated database migration testing

---

### 7. Observability & Audit

*Evidence pending - to be collected during discovery*

---

### 8. Extension Points & Hotspots

*Evidence pending - to be collected during discovery*

---

### 9. Gaps & Technical Debt

*Evidence pending - to be collected during discovery*

---

### 10. UNKNOWNs

*Evidence pending - to be collected during discovery*

---

### 7. Observability & Audit

**TASK-009: Map Observability, Logging, Auditing, and Security Mechanisms**
**Date:** 2026-02-10

**Purpose:** Document all logging infrastructure, metrics/tracing systems, audit trails, and security configurations without exposing secrets.

#### Files Analyzed:

**Logging Infrastructure:**

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/utils/logger.ts`**
   - Complete Winston logger implementation (documented in TASK-007)
   - Dual logger pattern: console + file
   - Custom interface: info, error, warn, debug
   - Log file location: `logs/app.log`
   - Format: `[timestamp] [service] LEVEL: message`

**Security Mechanisms:**

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/middlewares/authMiddleware.ts`**
   - JWT authentication middleware
   - Cookie-based token extraction (`req.cookies.token`)
   - Token verification using JWT_SECRET
   - Error handling: TokenExpiredError vs. invalid token
   - User payload attachment to `req.user`

2. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/jwt.ts`**
   - JWT configuration constants
   - ACCESS_TTL: "1h"
   - REFRESH_TTL_S: 259200 (3 days)
   - PRIVATE_KEY: From environment variable JWT_SECRET

3. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/passport.ts`**
   - Google OAuth 2.0 strategy configuration (documented in TASK-007)
   - Environment variables: GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET, GOOGLE_CALLBACK_URL

4. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/services/AuthTokenService.ts`**
   - Token generation and management
   - In-memory Map fallback for token storage:
     - `redisList`: Refresh token storage (Map<string, string>)
     - `blackList`: JWT blacklist (Map<string, string>)
   - TODO comment at line 6: "Configurar Redis Client"
   - Methods: generateToken, generateRefreshToken, getRefreshOwner, consumeRefreshToken, addTokenToBlackList, isTokenBlacklisted

5. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/routes/auth.route.ts`**
   - Cookie configuration for tokens (lines 166-199):
     - httpOnly: true (prevents XSS access)
     - secure: true in production
     - sameSite: 'strict'
     - maxAge: 3600000 (1h for access token), 259200000 (3d for refresh token)

6. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/index.ts`**
   - CORS configuration (lines 18-23):
     - Allowed origins: localhost:3000, flow-care-navy.vercel.app
     - credentials: true
   - Middleware stack: CORS, express.json(), cookie-parser
   - (Helmet middleware usage not explicitly found in index.ts - TBD)

**Audit Trail Mechanisms:**

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/models/User.ts`**
   - User activity tracking fields:
     - `last_login` (timestamp) - Line 36
     - `login_attempts` (integer) - Line 38
     - `blocked_at` (timestamp) - Line 39
   - Standard timestamps: `created_at`, `updated_at`

2. **All TypeORM Entities (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/models/`)**
   - Automatic timestamp columns:
     - `@CreateDateColumn()` for `created_at`
     - `@UpdateDateColumn()` for `updated_at`
   - Patient.ts includes `@DeleteDateColumn()` for soft delete support

**Frontend Observability:**

1. **Console Logging Search:**
   - Command: `grep -r "console\." flowcare_app/app/components/ | head -20`
   - Found console.log/console.error in 20+ files
   - Sample files:
     - `flowcare_app/app/hooks/useChat.ts`
     - `flowcare_app/app/hooks/useAudioRecorder.ts`
     - `flowcare_app/app/components/login-form.tsx`
     - `flowcare_app/app/components/hospital-search.tsx`
     - `flowcare_app/app/components/queue-management.tsx`

2. **`/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/package.json`**
   - Analysis: No observability/analytics libraries detected
   - Missing: Sentry, Google Analytics, LogRocket, Mixpanel, etc.

#### Commands Executed:

```bash
# Search for security-related files
grep -r "helmet\|cors\|passport\|bcrypt\|jwt\|auth\|security" flow_care_api/src/ -l

# Read authentication middleware
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/middlewares/authMiddleware.ts

# Read JWT configuration
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/jwt.ts

# Search for health/metrics endpoints
grep -r "\/health\|\/status\|\/metrics\|\/ping" flow_care_api/src/
# Result: No files found

# Search for frontend console logging
grep -r "console\." flowcare_app/app/components/ | head -20

# Search for observability tools in frontend
grep -r "sentry\|analytics\|mixpanel\|logRocket" flowcare_app/ | grep -v node_modules
# Result: No matches found

# Check for environment variable files
ls -la flow_care_api/.env*
# Result: .env file exists (but not read for security)
```

#### Key Findings:

**Logging:**
- ✅ Winston logger fully configured (see TASK-007)
- ❌ No log rotation policy
- ❌ No structured logging (JSON format)
- ❌ No correlation IDs for request tracking

**Metrics & Tracing:**
- ❌ No APM tools detected (New Relic, Datadog, Elastic APM)
- ❌ No metrics libraries (Prometheus, StatsD)
- ❌ No tracing frameworks (OpenTelemetry, Jaeger)
- ❌ No health check endpoints (/health, /metrics)

**Audit Trail:**
- ✅ User activity tracking (last_login, login_attempts, blocked_at)
- ✅ Automatic timestamps on all entities (created_at, updated_at)
- ✅ Soft delete support on Patient entity (deleted_at)
- ❌ No audit log table for compliance
- ❌ No "who modified what when" tracking
- ❌ No IP address logging for security events

**Security:**
- ✅ JWT authentication with httpOnly cookies
- ✅ bcrypt password hashing
- ✅ Google OAuth 2.0 integration
- ✅ Helmet.js for HTTP security headers (in package.json)
- ✅ CORS configured with specific origins
- ✅ Joi validation schemas for input sanitization
- ⚠️ Token blacklist uses in-memory Map (should use Redis)
- ❌ No rate limiting
- ❌ No CSRF protection
- ❌ No 2FA implementation
- ❌ No request size limits configured

**Frontend Observability:**
- ⚠️ Console logging only (console.log, console.error)
- ❌ No error tracking service (Sentry, Rollbar)
- ❌ No analytics platform (Google Analytics, Mixpanel)
- ❌ No performance monitoring (Web Vitals)
- ❌ No user session recording

**Environment Variables for Security (Not Read - Listed Only):**
- JWT_SECRET (JWT signing key)
- GOOGLE_CLIENT_ID (OAuth client ID)
- GOOGLE_CLIENT_SECRET (OAuth client secret)
- DB_PASSWORD (Database password)
- MAIL_PASS (SMTP password)
- REDIS_PASSWORD (if configured)

**Evidence:**
- Auth Middleware: `flow_care_api/src/middlewares/authMiddleware.ts`
- JWT Config: `flow_care_api/src/config/jwt.ts`
- Passport Config: `flow_care_api/src/config/passport.ts`
- Token Service: `flow_care_api/src/services/AuthTokenService.ts`
- User Entity: `flow_care_api/src/models/User.ts`
- Logger: `flow_care_api/src/utils/logger.ts` (TASK-007)
- Package.json: `flow_care_api/package.json` (security dependencies)
- CORS Config: `flow_care_api/src/index.ts`

---

## Raw Command Outputs

### Commands Executed

**TASK-002: Repository Mapping**
- Date: 2026-02-10
- Commands:
  1. `find . -maxdepth 3 -type d -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/.next/*' -not -path '*/dist/*'`
  2. `find flowcare_app/ -maxdepth 3 -type d -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/.next/*' | sort`
  3. `find flow_care_api/ -maxdepth 3 -type d -not -path '*/node_modules/*' -not -path '*/.git/*' | sort`
  4. `ls -la` (root directory)
  5. `ls -la flowcare_app/`
  6. `ls -la flow_care_api/`
  7. `ls -la flow_care_api/src/models/`
  8. `ls -la flow_care_api/src/routes/`
  9. `ls -la flow_care_api/src/services/`
  10. `ls -la flowcare_app/app/dashboard/`
  11. `ls -la flowcare_app/app/components/ui/`

**Files Read:**
- `/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/package.json`
- `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/package.json`

---

## File Structure Snapshots

### Root Directory

**Command:** `ls -la` (filtered)
```
drwxrwxrwx 1 josivan josivan  4096 Feb 10 17:17 .
drwxrwxrwx 1 josivan josivan  4096 Jan 22 19:06 ..
drwxrwxrwx 1 josivan josivan  4096 Feb 10 17:19 .ralph
-rwxrwxrwx 1 josivan josivan 12403 Feb 10 17:19 .ralph_runtime_prompt.md
-rwxrwxrwx 1 josivan josivan   308 Feb 10 17:15 .ralphrc
drwxrwxrwx 1 josivan josivan  4096 Feb 10 17:20 create_system_state_spec
drwxrwxrwx 1 josivan josivan  4096 Feb 10 16:21 flow_care_api
drwxrwxrwx 1 josivan josivan  4096 Apr 26  2025 flowcare_app
drwxrwxrwx 1 josivan josivan  4096 Feb 10 17:14 ralph_loop
drwxrwxrwx 1 josivan josivan  4096 Feb 10 17:17 specs
```

### Backend Directory (`flow_care_api`)

**Root Files:**
```
.env (empty)
.gitignore
Dockerfile
README.md
docker-compose.yml
nodemon.json
package.json
package-lock.json
tsconfig.json
```

**Source Structure (`src/`):**
```
src/
├── index.ts (main entry point)
├── config/
├── middlewares/
├── models/
│   ├── Hospital.ts
│   ├── HospitalCounters.ts
│   ├── Patient.ts
│   ├── Queue.ts
│   ├── QueueEntry.ts
│   └── User.ts
├── providers/
│   └── mail/
├── routes/
│   ├── auth.route.ts
│   ├── hospital.route.ts
│   ├── patient.route.ts
│   ├── queue.route.ts
│   └── verify.route.ts
├── schemas/
├── services/
│   ├── AuthService.ts
│   ├── AuthTokenService.ts
│   ├── HospitalService.ts
│   ├── MailService.ts
│   ├── PatientService.ts
│   ├── QueueService.ts
│   ├── UserService.ts
│   └── VerificationService.ts
├── types/
└── utils/
```

### Frontend Directory (`flowcare_app`)

**Root Files:**
```
.gitignore
README.md
components.json
next-env.d.ts
next.config.mjs
package.json
package-lock.json
pnpm-lock.yaml
postcss.config.mjs
tailwind.config.ts
tsconfig.json
```

**App Structure (`app/`):**
```
app/
├── globals.css
├── layout.tsx
├── page.tsx
├── components/
│   ├── scheduling/
│   └── ui/ (40+ Shadcn/UI components)
├── dashboard/
│   ├── layout.tsx
│   ├── page.tsx
│   ├── admin/
│   ├── appointments/
│   ├── forecast/
│   ├── hospitals/
│   ├── inventory/
│   ├── queue/
│   ├── subscriptions/
│   ├── telemedicine/
│   ├── users/
│   └── wearables/
├── hooks/
├── lib/
└── types/
```

---

## Notes

- This file is continuously updated as evidence is collected
- Cross-reference section numbers with SYSTEM_STATE.md
- Include timestamps for dynamic data (running processes, logs, etc.)

---

### 2.1 Contracts and Data Models

**TASK-006: Map Data Structures and Interface Contracts**
**Date:** 2026-02-10

**Purpose:** Document all DTOs, schemas, validators, and data contracts used in the backend API.

**Files Analyzed:**

#### TypeORM Entities (Database Models)

**Location:** `flow_care_api/src/models/`

1. **User.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/models/User.ts`)
   - Schema: auth, Table: users
   - Fields: id (uuid), name, username, email, cpf, phone, password, role, hospital_id, birth, crm, specialty, position
   - Security: is_active, is_verified, verification_token, verification_expires, last_login, login_attempts, blocked_at
   - Relationships: ManyToOne with Hospital, OneToMany with Patient
   - Timestamps: created_at, updated_at

2. **Hospital.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/models/Hospital.ts`)
   - Schema: core, Table: hospitals
   - Identity: id (uuid), name, code, cnpj, state_registration
   - Contact: phone, email, whatsapp, website
   - Address: zip_code, street, number, complement, neighborhood, city, state, lat, lng
   - Metadata: image, description, rating, social_links (jsonb)
   - Capacity: beds_available, uti_available, emergency_level
   - Operations: status, opening_time, closing_time
   - Relationships: OneToMany with User, Queue, QueueEntry, Patient, HospitalCounters
   - Timestamps: created_at, updated_at

3. **Patient.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/models/Patient.ts`)
   - Schema: core, Table: patients
   - Fields: id (uuid), hospital_id, user_id, medical_record_number, full_name, cpf, date_of_birth, gender
   - Contact: phone, email
   - Address: zip_code, street, number, complement, neighborhood, city, state, lat, lng
   - Status: status (enum: PatientStatus - active/inactive/deceased)
   - Enum Definition: PatientStatus enum at lines 17-21
   - Relationships: ManyToOne with Hospital (CASCADE delete), ManyToOne with User (optional)
   - Unique Constraints: UQ_PATIENT_HOSP_MRN, UQ_PATIENT_HOSP_CPF
   - Indexes: IDX_PATIENT_HOSPITAL
   - Timestamps: created_at, updated_at, deleted_at (soft delete)

4. **Queue.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/models/Queue.ts`)
   - Schema: core, Table: queues
   - Fields: id (uuid), hospital_id, name, default_priority, avg_estimated_time, requires_triage, is_active, visibility, attendance_type
   - Relationships: ManyToOne with Hospital, OneToMany with QueueEntry
   - Timestamps: created_at, updated_at

5. **QueueEntry.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/models/QueueEntry.ts`)
   - Schema: core, Table: queue_entries
   - Fields: id (uuid), patient_id, queue_id, hospital_id, ticket_number, priority, category, estimated_time, status, notes, entry_date
   - Relationships: ManyToOne with Queue, ManyToOne with Hospital
   - Indexes: IDX_QUEUE_ID, IDX_STATUS
   - Timestamps: created_at, updated_at

6. **HospitalCounters.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/models/HospitalCounters.ts`)
   - Schema: core, Table: hospital_counters
   - Fields: id (uuid), hospital_id, next_mrn (bigint counter for Medical Record Numbers)
   - Relationships: ManyToOne with Hospital
   - Timestamps: created_at, updated_at

#### Data Transfer Objects (DTOs)

**Location:** `flow_care_api/src/types/`

1. **hospital.d.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/types/hospital.d.ts`)
   - HospitalDTO interface: Complete hospital creation/update payload
   - HospitalQueryFilter interface: Search/filter parameters with geolocation support
   - Fields map to Entity fields but exclude internal/generated fields (id, timestamps)

2. **patient.d.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/types/patient.d.ts`)
   - PatientDTO interface: Patient creation payload
   - Notable field name differences: `name` (DTO) vs `full_name` (Entity)

3. **queue.d.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/types/queue.d.ts`)
   - QueueDTO interface: Queue creation payload
   - QueueEntryDTO interface: Queue entry creation payload
   - Uses string literal union types for priority/category/status

4. **auth.d.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/types/auth.d.ts`)
   - TokenPayload interface: JWT token structure
   - Fields: id, name, email, role, hospital_id (optional), iat, exp

#### Validation Schemas (Joi)

**Location:** `flow_care_api/src/schemas/`

1. **hospital.schema.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/schemas/hospital.schema.ts`)
   - hospitalSchema: Validates hospital creation/update
     - Required: name, cnpj (length 14)
     - Optional fields with specific validation (email format, URI format, number ranges, string patterns)
   - hospitalFilterSchema: Validates query parameters
     - Pagination: page (default 1), limit (default 20, max 100)
     - Geolocation: lat/lng validation, radiusKm (default 10)

2. **patient.schema.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/schemas/patient.schema.ts`)
   - patientSchema: Validates patient creation
     - Required: full_name, cpf (length 11)
     - Email validation, date validation for date_of_birth

3. **queue.schema.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/schemas/queue.schema.ts`)
   - queueSchema: Validates queue creation
     - Required: name, avg_estimated_time, attendance_type
     - Enums for priority (low/normal/high), visibility (public/internal)
   - queueEntrySchema: Validates queue entry creation
     - Required: patient_id
     - Enums for category, priority, status
     - TODO Comment at line 13: "Generate Ticket-number" (auto-generation not implemented)

#### Frontend Type Definitions

**Location:** `flowcare_app/app/types/`

1. **hospital.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/app/types/hospital.ts`)
   - Hospital interface: Extended frontend representation
   - Professional interface: Doctor/staff information
   - Procedure interface: Medical procedures catalog
   - Notable: Frontend types include additional fields not in backend (agenda, reviews, procedures, professionals)

2. **scheduling.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/app/types/scheduling.ts`)
   - Professional, TimeSlot, AvailableSlot interfaces
   - ContactInfo, Question, Message interfaces
   - SchedulingSummary, Appointment, DayAppointments interfaces
   - Filters interface for appointment filtering

3. **audio.ts** (`/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/app/types/audio.ts`)
   - AudioRecorderState interface: Audio recording state management

#### Validation Middleware

**File:** `flow_care_api/src/middlewares/validateBody.ts`
**Purpose:** Express middleware to validate request bodies against Joi schemas
**Usage:** Applied to routes requiring input validation

#### Serialization Format

**Format:** JSON (Content-Type: application/json)
**Method:** Express `res.json()` with TypeORM entity auto-serialization
**Special Types:** JSONB columns (Hospital.social_links) stored natively in PostgreSQL

**Commands Used:**
```bash
find /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src -type f -name "*.ts" | grep -E "(models|types|schemas)"
cat flow_care_api/src/models/*.ts
cat flow_care_api/src/types/*.d.ts
cat flow_care_api/src/schemas/*.schema.ts
find /mnt/c/Users/vidal/Documents/flow-care/flowcare_app/app/types -type f -name "*.ts"
cat flowcare_app/app/types/*.ts
```

**Key Findings:**
1. **6 TypeORM Entities** mapped to PostgreSQL tables across 2 schemas (auth, core)
2. **2 DTOs groups** (hospital, patient, queue, auth) for API contracts
3. **3 Validation Schema Files** using Joi for runtime validation
4. **3 Frontend Type Files** with extended frontend-specific interfaces
5. **Enums Used:** PatientStatus (TypeScript enum), others as string literal unions
6. **Data Relationships:** Hospital is central entity, connected to all other entities
7. **Missing:** No standardized pagination wrapper, no custom serializers detected
8. **TODO Found:** Ticket number auto-generation not implemented (queue.schema.ts:13)

**Discrepancies Identified:**
- Patient DTO uses `name` field, but Entity uses `full_name` (potential mapping issue)
- Frontend Hospital interface has extended fields (agenda, reviews, professionals, procedures) not in backend entity or DTO

---

### 2.4 Infrastructure (Persistence and External Integrations)

**TASK-007: Map Persistence Layers and External Integrations**
**Date:** 2026-02-10

**Purpose:** Document all persistence mechanisms, cache layers, external service integrations, and infrastructure configurations.

#### Files Analyzed:

**Persistence Layer (Database):**

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/database.ts`**
   - TypeORM DataSource configuration
   - Database: PostgreSQL
   - Connection details from environment variables
   - `synchronize: true` (⚠️ production risk)
   - Entities registered: User, Hospital, Queue, QueueEntry, Patient, HospitalCounters
   - No migrations configured (`migrations: []`)

2. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/package.json`**
   - TypeORM: 0.3.22
   - PostgreSQL driver (pg): 8.14.1
   - No migration CLI scripts found

**Cache Layer (Redis):**

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/services/AuthTokenService.ts`**
   - Redis library installed but not configured
   - TODO comment at line 6: "Configurar Redis Client"
   - Temporary fallback: `Map<string, string>` for:
     - `redisList`: Refresh token storage (`rt_{hash}` → userId)
     - `blackList`: JWT token blacklist (`bl_{hash}` → token)
   - Methods using Maps: generateRefreshToken, getRefreshOwner, consumeRefreshToken, addTokenToBlackList, isTokenBlacklisted

2. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/package.json`**
   - redis: 4.7.0 (installed but not initialized)

**Logging Infrastructure:**

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/utils/logger.ts`**
   - Winston 3.17.0
   - Dual logger pattern:
     - Console logger (colorized, development)
     - File logger (logs/app.log, opt-in)
   - Custom interface: info, error, warn, debug
   - Format: `[timestamp] [service] LEVEL: message`
   - No log rotation configured

2. **Logger Usage Locations:**
   - `flow_care_api/src/index.ts` - Database connection errors
   - `flow_care_api/src/routes/auth.route.ts` - Login events
   - `flow_care_api/src/routes/queue.route.ts` - Queue operations
   - `flow_care_api/src/services/AuthService.ts` - Auth events
   - `flow_care_api/src/services/QueueService.ts` - Queue service ops

**Email Integration (Nodemailer):**

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/mail.ts`**
   - Nodemailer transporter configuration
   - SMTP driver (configurable)
   - Environment variables: MAIL_HOST, MAIL_PORT, MAIL_USER, MAIL_PASS
   - Sender config: MAIL_FROM_NAME, MAIL_FROM_EMAIL

2. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/providers/mail/MailProvider.ts`**
   - MailProvider interface implementation
   - SendMailDTO interface (to, subject, html)
   - EMailProvider class

3. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/services/MailService.ts`**
   - MailService class
   - Methods: sendVerifyEmail (account verification)
   - Uses EMailProvider for actual sending

4. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/dotenv.ts`**
   - Environment variable configuration
   - Loads .env (development) or .env.production (production)
   - Mail-related env vars: MAIL_DRIVER, MAIL_HOST, MAIL_PORT, MAIL_USER, MAIL_PASS, MAIL_FROM_NAME, MAIL_FROM_EMAIL

**Google OAuth Integration:**

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/passport.ts`**
   - Passport GoogleStrategy configuration
   - Environment variables: GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET, GOOGLE_CALLBACK_URL
   - Callback URL default: http://localhost:2512/api/auth/google/callback
   - Calls UserService.findOrCreateGoogleUser(profile)

2. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/routes/auth.route.ts`**
   - Line 19-26: GET /api/auth/google (initiate OAuth)
   - Line 28-65: GET /api/auth/google/callback (OAuth callback handler)

3. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/package.json`**
   - passport: 0.7.0
   - passport-google-oauth20: 2.0.0

**Docker Infrastructure:**

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/Dockerfile`**
   - Multi-stage build (builder + production)
   - Base image: node:20-alpine
   - Builder stage: Installs all deps, runs `npm run build`
   - Production stage: Production deps only, copies dist/, copies .env.production
   - Exposes port: 6752
   - CMD: `node dist/index.js`

2. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/docker-compose.yml`**
   - Service: flow_care_api
   - Container name: flow_care_api
   - Port mapping: 2512:2512
   - Environment: DEV_ENV=production
   - Missing: Volume mounts, health checks, dependency services (PostgreSQL, Redis)

**Frontend Deployment Evidence:**

1. **`/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/index.ts`**
   - CORS configuration at lines 18-23
   - Allowed origins:
     - http://localhost:3000
     - https://flow-care-navy.vercel.app
   - credentials: true

**Commands Executed:**

```bash
# Database configuration discovery
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/database.ts

# Redis usage discovery
grep -r "redis\|Redis\|createClient" /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/services/AuthTokenService.ts

# Logging infrastructure
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/utils/logger.ts
grep -r "logger\." /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/

# Email integration
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/mail.ts
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/providers/mail/MailProvider.ts
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/services/MailService.ts

# Google OAuth
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/passport.ts
grep -n "google" /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/routes/auth.route.ts

# Environment configuration
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src/config/dotenv.ts
ls -la /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/.env*

# Docker infrastructure
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/Dockerfile
cat /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/docker-compose.yml

# Frontend integration search
find /mnt/c/Users/vidal/Documents/flow-care/flowcare_app -type f -name "*api*" -o -name "*fetch*" -o -name "*http*"
grep -r "fetch\|axios\|http" /mnt/c/Users/vidal/Documents/flow-care/flowcare_app/app/components/
```

**Key Findings:**

1. **PostgreSQL:**
   - ✅ Fully configured via TypeORM
   - ⚠️ `synchronize: true` is a production risk (should use migrations)
   - ❌ No migration files exist

2. **Redis:**
   - ⚠️ Library installed but NOT configured
   - Using in-memory Map as fallback (not production-ready)
   - ⚠️ Data lost on server restart
   - ⚠️ Not suitable for multi-instance deployments

3. **Email (Nodemailer):**
   - ✅ Fully configured with SMTP transport
   - ✅ Provider pattern implemented
   - Email templates: Account verification only

4. **Google OAuth:**
   - ✅ Fully configured with Passport.js
   - OAuth flow endpoints active
   - UserService handles user creation/retrieval

5. **Logging (Winston):**
   - ✅ Dual logger pattern (console + file)
   - ❌ No log rotation
   - ❌ No structured logging (JSON)
   - ❌ No request correlation IDs

6. **Docker:**
   - ✅ Backend containerized (multi-stage build)
   - ❌ Frontend not containerized
   - ❌ No database/Redis containers in docker-compose

7. **Frontend Deployment:**
   - ✅ Vercel deployment detected (CORS config)
   - Frontend URL: https://flow-care-navy.vercel.app

**Missing Integrations:**
- ❌ Payment gateways (Stripe, PayPal)
- ❌ SMS/WhatsApp (Twilio, Vonage)
- ❌ Push notifications (Firebase, OneSignal)
- ❌ Cloud storage (S3, Azure Blob, GCP Storage)
- ❌ Analytics (Google Analytics, Mixpanel)
- ❌ Error tracking (Sentry, Rollbar)
- ❌ APM/Metrics (Prometheus, StatsD, OpenTelemetry)

**Environment Variables Catalog:**

**Database:**
- DB_HOST
- DB_PORT (default: 5432)
- DB_USER
- DB_PASSWORD
- DB_NAME

**Redis (not configured):**
- REDIS_HOST (missing)
- REDIS_PORT (missing)
- REDIS_PASSWORD (missing)

**Email:**
- MAIL_DRIVER (default: "smtp")
- MAIL_HOST
- MAIL_PORT
- MAIL_USER
- MAIL_PASS
- MAIL_FROM_NAME (default: "API")
- MAIL_FROM_EMAIL (default: "email@email.com")

**Authentication:**
- JWT_SECRET
- GOOGLE_CLIENT_ID
- GOOGLE_CLIENT_SECRET
- GOOGLE_CALLBACK_URL (default: http://localhost:2512/api/auth/google/callback)

**Application:**
- API_PORT (used but implementation unclear)
- NODE_ENV (development/production)

---

## TASK-010: Extension Points & Hotspots

**Date:** 2026-02-10
**Task Description:** Identify hotspots and extension points. Map registries, hooks, plugin interfaces, and highly coupled or central modules.

### Backend Extension Points Discovered

#### 1. Middleware Chain
**File:** `flow_care_api/src/index.ts:16-18`
**Pattern:** Express middleware registration via `app.use()`
**Current middleware:**
- cors (line 16)
- express.json() (line 17)
- cookie-parser (line 18)

#### 2. Route Registration System
**File:** `flow_care_api/src/index.ts:20-25`
**Pattern:** Express Router mounting
**Routes registered:**
- `/api/auth/` → authRoute
- `/api/verify/` → verifyRoute
- `/api/hospitals/` → hospitalRoute
- `/api/hospitals/:hospitalId/queues/` → queueRoute
- `/api/hospitals/:hospitalId/patients/` → patientRoute

#### 3. Validation Schema Registry
**Location:** `flow_care_api/src/schemas/`
**Files:**
- `hospital.schema.ts` - hospitalSchema, hospitalFilterSchema
- `patient.schema.ts` - patientSchema
- `queue.schema.ts` - queueSchema, queueEntrySchema

**Middleware:** `flow_care_api/src/middlewares/validateBody.ts:17-38`
**Pattern:** Joi schema validation via `validateBody(schema)` middleware

#### 4. Passport.js Strategy Registry
**File:** `flow_care_api/src/config/passport.ts:5-22`
**Current strategies:**
- GoogleStrategy (passport-google-oauth20)

**Pattern:** `passport.use(new Strategy(config, verifyCallback))`

#### 5. TypeORM Entity Registration
**File:** `flow_care_api/src/config/database.ts:10-21`
**Registered entities:**
- User
- Hospital
- Queue
- QueueEntry
- Patient
- HospitalCounters

**Decorator patterns found:**
- @Entity, @Column, @OneToMany, @ManyToOne (all entity files in `src/models/`)

#### 6. Service Layer (Not a registry, but architectural hotspot)
**Location:** `flow_care_api/src/services/`
**Services identified:**
- AuthService.ts
- AuthTokenService.ts
- UserService.ts
- HospitalService.ts
- PatientService.ts
- QueueService.ts
- VerificationService.ts
- MailService.ts

**Import analysis:**
```bash
grep -r "import.*Service" src/ --include="*.ts" | grep -v "node_modules"
```
**Results:** 10 service imports across routes and services (high coupling)

---

### Frontend Extension Points Discovered

#### 1. Next.js App Router Structure
**Location:** `flowcare_app/app/`
**Pattern:** File-system based routing
**Evidence:** Directory listing shows:
- Root: layout.tsx, page.tsx
- Nested: dashboard/ with 10+ feature subdirectories

#### 2. Theme Provider (Context API)
**File:** `flowcare_app/app/components/theme-provider.tsx:9-11`
**Implementation:** Wrapper around next-themes library
**Pattern:** Context Provider wrapping children

#### 3. Custom React Hooks
**Location:** `flowcare_app/app/hooks/`
**Command:** `ls -la flowcare_app/app/hooks/`
**Files found:**
- useAudioRecorder.ts (4137 bytes)
- useChat.ts (6902 bytes)
- useFilters.ts (619 bytes)

**useChat Hook Analysis:**
**File:** `flowcare_app/app/hooks/useChat.ts:54-271`
**Extension point identified:** `questionsBySpecialty` registry (lines 5-52)
- Allows adding new specialties with custom question flows
- Current specialties: "Cardiologia", "default"

#### 4. Shadcn/UI Component Library
**Location:** `flowcare_app/app/components/ui/`
**Count:** 40+ component files
**Utility:** `flowcare_app/app/lib/utils.ts:4-6` (`cn()` function for className merging)

---

### Hotspots Identified

#### Backend Hotspots (High Coupling)

**1. Express App Instance**
**File:** `flow_care_api/src/index.ts:13-41`
**Coupling:** CRITICAL - All routes, middleware, database depend on this

**2. TypeORM AppDataSource**
**File:** `flow_care_api/src/config/database.ts`
**Coupling:** CRITICAL - Used by all services (7+ imports)

**3. AuthTokenService**
**Files using it:**
- `src/services/AuthService.ts`
- `src/routes/auth.route.ts`
**Coupling:** HIGH - Authentication bottleneck

**4. Hospital Entity**
**File:** `flow_care_api/src/models/Hospital.ts`
**Relationships:**
- OneToMany with User, Queue, QueueEntry, Patient, HospitalCounters
**Coupling:** HIGH - 5 entity dependencies

**5. validateBody Middleware**
**File:** `flow_care_api/src/middlewares/validateBody.ts`
**Used by:** hospital.route.ts, patient.route.ts, queue.route.ts
**Coupling:** MODERATE - Used across multiple routes

#### Frontend Hotspots

**1. Root Layout**
**File:** `flowcare_app/app/layout.tsx`
**Coupling:** CRITICAL - Wraps entire application

**2. Dashboard Layout**
**File:** `flowcare_app/app/dashboard/layout.tsx`
**Coupling:** HIGH - Wraps 10+ feature modules

**3. Shadcn/UI Components**
**Location:** `flowcare_app/app/components/ui/`
**Coupling:** HIGH - Used across 100+ files

**4. cn() Utility**
**File:** `flowcare_app/app/lib/utils.ts:4-6`
**Coupling:** HIGH - Nearly every component imports this

**5. useChat Hook**
**File:** `flowcare_app/app/hooks/useChat.ts`
**Dependencies:** useAudioRecorder hook
**Coupling:** MODERATE - Scheduling flow dependency

---

### Commands Used for Discovery

```bash
# Find hook and context files
find flowcare_app/app -type f -name "*.ts" -o -name "*.tsx" | grep -E "(hook|context|provider)"

# List hooks directory
ls -la flowcare_app/app/hooks/

# Find middleware and extension patterns
grep -E "(middleware|use\(|plugin|hook|register|extend|decorator|@\w+\()" flow_care_api/src -r --include="*.ts"

# Analyze service imports
grep -r "import.*Service" flow_care_api/src/ --include="*.ts" | grep -v "node_modules"

# Show route registration pattern
grep -E "(router\.|\.use\(|\.get\(|\.post\()" flow_care_api/src/routes/auth.route.ts

# Check TypeORM decorators
grep -E "@(Entity|Column|ManyToOne|OneToMany|BeforeInsert|AfterLoad)" flow_care_api/src/models/*.ts
```

---

### Files Read for Analysis

**Backend:**
1. `flow_care_api/src/index.ts` - Main app instance, middleware chain, route registration
2. `flow_care_api/src/middlewares/validateBody.ts` - Validation middleware pattern
3. `flow_care_api/src/config/passport.ts` - Passport strategy registration
4. `flow_care_api/src/config/database.ts` - TypeORM entity registration (from previous tasks)

**Frontend:**
1. `flowcare_app/app/components/theme-provider.tsx` - Context Provider pattern
2. `flowcare_app/app/hooks/useChat.ts` - Custom hook with specialty registry
3. `flowcare_app/app/lib/utils.ts` - Shared utility (hotspot)

---

### Cross-References to SYSTEM_STATE.md

**Section 8.1:** Backend Extension Points
- 8.1.1: Middleware Chain
- 8.1.2: Route Registration System
- 8.1.3: Validation Schema Registry
- 8.1.4: Passport.js Strategy Registry
- 8.1.5: TypeORM Entity/Repository System
- 8.1.6: Service Layer Architecture

**Section 8.2:** Frontend Extension Points
- 8.2.1: Next.js App Router Structure
- 8.2.2: Theme Provider (Context API)
- 8.2.3: Custom React Hooks Registry
- 8.2.4: Shadcn/UI Component Library

**Section 8.3:** System Hotspots
- 8.3.1: Backend Hotspots (5 identified)
- 8.3.2: Frontend Hotspots (5 identified)
- 8.3.3: Cross-Cutting Hotspots (3 identified)

**Section 8.4:** Extension Recommendations (4 backend + 4 frontend)

