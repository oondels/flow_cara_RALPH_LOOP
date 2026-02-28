# Flow Care - System State Documentation

**Generated:** 2026-02-10
**Project:** Flow Care (Monorepo - Next.js Frontend + Node.js Backend)
**Purpose:** Complete snapshot of the current system state for development planning

---

## 1. Visão Geral da Arquitetura

### 1.1 Stack Tecnológico

#### Frontend (`flowcare_app`)
- **Framework:** Next.js 15.2.4 (App Router) with React 18.2.0
- **Language:** TypeScript 5.x (target: ES6)
- **UI Libraries:**
  - Radix UI (40+ components: accordion, alert-dialog, avatar, checkbox, dialog, dropdown, etc.)
  - Shadcn/UI Component System
  - Tailwind CSS 3.4.17 with custom theme
  - Framer Motion 12.9.2 (animations)
  - Lucide React 0.454.0 (icons)
- **Form Management:** React Hook Form 7.54.1 + Zod 3.24.1 (validation)
- **State Management:** React Hooks + Next.js Server/Client Components
- **API Client:** UNKNOWN (not identified in package.json - likely fetch/axios)
- **Charts:** Recharts 2.15.0
- **Carousel:** Embla Carousel React 8.5.1
- **Styling Utilities:**
  - Class Variance Authority 0.7.1
  - clsx 2.1.1
  - tailwind-merge 2.5.5
  - tailwindcss-animate 1.0.7

**Build & Dev Tools:**
- **Package Manager:** npm
- **Module Resolution:** ESM (bundler mode)
- **CSS Processing:** PostCSS 8.x + Autoprefixer 10.4.20

**Commands:**
```bash
npm run dev    # Start development server
npm run build  # Production build
npm start      # Start production server
npm run lint   # Run ESLint
```

#### Backend (`flow_care_api`)
- **Runtime:** Node.js 20 Alpine (from Dockerfile)
- **Framework:** Express 5.1.0
- **Language:** TypeScript 5.8.3 (target: ES2020, module: CommonJS)
- **ORM:** TypeORM 0.3.22 with Decorators Support
- **Database:** PostgreSQL (pg 8.14.1)
- **Cache/Session:** Redis 4.7.0
- **Authentication:**
  - Passport 0.7.0
  - Passport Google OAuth 2.0.0
  - JWT (jsonwebtoken 9.0.2)
  - bcrypt 5.1.1
- **Validation:** Joi 17.13.3
- **Email:** Nodemailer 6.10.1
- **Logging:** Winston 3.17.0
- **Security:**
  - Helmet 8.1.0
  - CORS 2.8.5
  - cookie-parser 1.4.7
  - express-session 1.18.1

**Build & Dev Tools:**
- **Package Manager:** npm
- **Dev Server:** ts-node-dev (Linux) / nodemon + ts-node (Windows)
- **Compiler:** TypeScript Compiler (tsc)
- **Containerization:** Docker (multi-stage build)

**Commands:**
```bash
npm run dev       # Development server (Linux/Mac) - ts-node-dev with auto-restart
npm run dev-win   # Development server (Windows) - nodemon + ts-node
npm run build     # Compile TypeScript to JavaScript (dist/)
```

**Docker:**
```bash
docker-compose up  # Run API in container (port 2512)
# Production image: node:20-alpine
# Exposed port: 6752 (internal), mapped to 2512 (external)
```

#### Shared Specifications
- **Monorepo Structure:** Two independent applications (no shared workspace)
- **TypeScript:** Both projects use TypeScript with strict mode enabled
- **Environment:** Node.js 20+ required
- **Code Style:**
  - Decorators enabled (backend for TypeORM)
  - ES Modules (frontend) / CommonJS (backend)
  - Strict type checking

### 1.2 Diagrama de Diretórios

#### Repository Map

**Root Level:**

| Folder | Responsibility | Status | Evidence |
|--------|---------------|--------|----------|
| `flowcare_app/` | Frontend Next.js 15 application with React, Tailwind, and Shadcn/UI components | ✅ Active | package.json, app/ structure |
| `flow_care_api/` | Backend Node.js/Express API with TypeORM, PostgreSQL, Redis | ✅ Active | package.json, src/ structure |
| `ralph_loop/` | Ralph automation framework configuration, libraries, and guidelines | ✅ Active | AGENTS.md, GUARDRAILS.md, lib/ |
| `specs/` | System specifications and documentation | ✅ Active | system/ subdirectory |
| `create_system_state_spec/` | Current task specifications (SPEC, TASKS, PROGRESS) | ✅ Active | SPEC.md, TASKS.md |
| `.ralph/` | Ralph runtime data (logs, metrics, registry) | ✅ Active | logs/, metrics/, registry/ |

**Backend Structure (`flow_care_api/src/`):**

| Folder | Responsibility | Key Files | Purpose |
|--------|---------------|-----------|---------|
| `models/` | TypeORM Entity Models (Database Schema) | Hospital.ts, Patient.ts, Queue.ts, QueueEntry.ts, User.ts, HospitalCounters.ts | Define database tables and relationships |
| `routes/` | API Route Definitions (Express Routes) | auth.route.ts, hospital.route.ts, patient.route.ts, queue.route.ts, verify.route.ts | HTTP endpoint handlers |
| `services/` | Business Logic Services | AuthService.ts, HospitalService.ts, PatientService.ts, QueueService.ts, UserService.ts, MailService.ts | Core business operations |
| `middlewares/` | Express Middleware Functions | - | Request/response processing |
| `schemas/` | Validation Schemas (Joi) | - | Input validation rules |
| `config/` | Application Configuration | - | Database, environment configs |
| `providers/` | External Service Integrations | mail/ | Email provider integration |
| `types/` | TypeScript Type Definitions | - | Shared interfaces and types |
| `utils/` | Utility Functions | - | Helper functions |

**Frontend Structure (`flowcare_app/app/`):**

| Folder | Responsibility | Key Routes/Components | Purpose |
|--------|---------------|----------------------|---------|
| `dashboard/` | Main Dashboard Application | layout.tsx, page.tsx + 10 feature modules | Authenticated dashboard area |
| `dashboard/admin/` | Admin Panel | - | Administrative functions |
| `dashboard/appointments/` | Appointments Management | - | Schedule and manage appointments |
| `dashboard/forecast/` | Forecast Feature | - | Predictive analytics/forecasting |
| `dashboard/hospitals/` | Hospital Management | - | Hospital CRUD operations |
| `dashboard/inventory/` | Inventory Management | - | Medical inventory tracking |
| `dashboard/queue/` | Queue Management | - | Patient queue system |
| `dashboard/subscriptions/` | Subscription Management | - | Subscription/billing handling |
| `dashboard/telemedicine/` | Telemedicine Module | - | Remote consultation features |
| `dashboard/users/` | User Management | - | User administration |
| `dashboard/wearables/` | Wearables Integration | - | IoT/wearable device data |
| `components/ui/` | Shadcn/UI Component Library | 40+ components (button, card, dialog, form, etc.) | Reusable UI primitives |
| `components/scheduling/` | Scheduling Components | - | Appointment scheduling UI |
| `hooks/` | Custom React Hooks | - | Reusable stateful logic |
| `lib/` | Utility Libraries | - | Helper functions and utilities |
| `types/` | TypeScript Definitions | - | Frontend type definitions |

**Domain Modules Identified:**

Based on the discovered entities and routes, the system is organized around these domains:
1. **Authentication & Authorization** (User, Auth routes/services)
2. **Hospital Management** (Hospital entity and services)
3. **Patient Management** (Patient entity and services)
4. **Queue Management** (Queue, QueueEntry entities and services)
5. **Verification** (Email/account verification)
6. **Dashboard Features** (10 specialized modules in frontend)

### 1.3 Current Architecture - Entry Points and Component Flows

#### Backend Entry Point (`flow_care_api`)

**Main Server:** `flow_care_api/src/index.ts`

The backend application bootstraps as follows:

1. **Express Application Initialization:**
   - Creates Express app instance
   - Port: `2512` (hardcoded)
   - Environment: Configured via `NODE_ENV` (development/production)

2. **Middleware Stack (in order):**
   ```typescript
   - CORS (origins: localhost:3000, flow-care-navy.vercel.app, credentials: true)
   - express.json() (Body parser)
   - cookie-parser (Cookie handling)
   ```

3. **Route Registration:**
   ```typescript
   /api/auth/*           → authRoute (auth.route.ts)
   /api/verify/*         → verifyRoute (verify.route.ts)
   /api/hospitals/*      → hospitalRoute (hospital.route.ts)
   /api/hospitals/:hospitalId/queues/* → queueRoute (queue.route.ts)
   /api/hospitals/:hospitalId/patients/* → patientRoute (patient.route.ts)
   ```

4. **Database Initialization:**
   - TypeORM `AppDataSource.initialize()` called before server starts
   - On success: Server listens on port 2512
   - On failure: Error logged via Winston logger

5. **Error Handling:**
   - Custom `AppError` middleware for application-level errors
   - Global error handler catches unexpected errors
   - Development mode returns error details; production mode hides internals

**Evidence:** `flow_care_api/src/index.ts:1-59`

#### Backend Architecture Layers

**3-Layer Architecture Pattern:**

```
┌─────────────────────────────────────────────────┐
│           Express Routes (HTTP Layer)           │
│  auth.route.ts | hospital.route.ts | etc.       │
│  - Request validation                           │
│  - Response formatting                          │
│  - Authentication middleware                     │
└────────────────┬────────────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────────────┐
│         Services (Business Logic Layer)         │
│  AuthService | HospitalService | etc.           │
│  - Business rules                               │
│  - Transaction coordination                     │
│  - External service calls                       │
└────────────────┬────────────────────────────────┘
                 │
                 ▼
┌─────────────────────────────────────────────────┐
│       TypeORM Models (Data Access Layer)        │
│  User | Hospital | Queue | Patient | etc.       │
│  - Entity definitions                           │
│  - Database operations via TypeORM Repository   │
└─────────────────────────────────────────────────┘
                 │
                 ▼
         ┌───────────────┐
         │   PostgreSQL   │
         └───────────────┘
```

**Service Catalog:**

| Service | File | Responsibility |
|---------|------|---------------|
| `AuthService` | `services/AuthService.ts` | User authentication, login logic |
| `AuthTokenService` | `services/AuthTokenService.ts` | JWT token generation/validation |
| `UserService` | `services/UserService.ts` | User CRUD operations |
| `HospitalService` | `services/HospitalService.ts` | Hospital management |
| `PatientService` | `services/PatientService.ts` | Patient data management |
| `QueueService` | `services/QueueService.ts` | Queue and queue entry operations |
| `VerificationService` | `services/VerificationService.ts` | Email/account verification |
| `MailService` | `services/MailService.ts` | Email sending via Nodemailer |

**Evidence:** `flow_care_api/src/services/` directory listing

#### Frontend Entry Point (`flowcare_app`)

**Main Entry:** Next.js App Router structure starting at `flowcare_app/app/`

1. **Root Layout:** `flowcare_app/app/layout.tsx`
   - Sets up global HTML structure
   - Configures Inter font (Google Fonts)
   - Wraps app in `ThemeProvider` (dark/light mode support)
   - Language: Portuguese (pt-BR)
   - Metadata: "FlowCare | Sistema de Gestão de Saúde"

2. **Root Page:** `flowcare_app/app/page.tsx`
   - Entry point: Login screen (`LoginForm` component)
   - Public route (no authentication required)
   - Gradient background (teal to white)

3. **Dashboard Layout:** `flowcare_app/app/dashboard/layout.tsx`
   - Protected area (likely requires authentication - TBD in auth section)
   - Contains navigation/sidebar structure

4. **Dashboard Routes (App Router):**

| Route | Purpose | Evidence |
|-------|---------|----------|
| `/` | Public login page | `app/page.tsx` |
| `/dashboard` | Main dashboard | `app/dashboard/page.tsx` |
| `/dashboard/admin` | Admin panel | `app/dashboard/admin/` |
| `/dashboard/appointments` | Appointment scheduling | `app/dashboard/appointments/` |
| `/dashboard/forecast` | Predictive analytics | `app/dashboard/forecast/` |
| `/dashboard/hospitals` | Hospital management | `app/dashboard/hospitals/` |
| `/dashboard/inventory` | Medical inventory | `app/dashboard/inventory/` |
| `/dashboard/queue` | Queue management | `app/dashboard/queue/` |
| `/dashboard/subscriptions` | Billing/subscriptions | `app/dashboard/subscriptions/` |
| `/dashboard/telemedicine` | Remote consultations | `app/dashboard/telemedicine/` |
| `/dashboard/users` | User administration | `app/dashboard/users/` |
| `/dashboard/wearables` | Wearable device data | `app/dashboard/wearables/` |

**Evidence:** `flowcare_app/app/` directory structure listing

#### Frontend Architecture Layers

**Next.js 15 App Router Architecture:**

```
┌──────────────────────────────────────────────────┐
│        App Router Pages (Route Handlers)         │
│  page.tsx | layout.tsx (Server Components)       │
│  - Data fetching (Server Side)                   │
│  - Initial rendering                             │
└────────────────┬─────────────────────────────────┘
                 │
                 ▼
┌──────────────────────────────────────────────────┐
│     React Components (UI Layer)                  │
│  Client Components (hooks, interactivity)        │
│  Server Components (static rendering)            │
│  - Form handling (React Hook Form)               │
│  - State management (React hooks)                │
└────────────────┬─────────────────────────────────┘
                 │
                 ▼
┌──────────────────────────────────────────────────┐
│         API Communication Layer                  │
│  TBD: fetch() / axios / Server Actions           │
│  - HTTP requests to backend API                  │
│  - Cookie-based authentication                   │
└────────────────┬─────────────────────────────────┘
                 │
                 ▼
         ┌────────────────┐
         │  Backend API   │
         │  (Port 2512)   │
         └────────────────┘
```

#### Primary Flow Example: User Authentication Flow

**Flow:** User Login via Username/Password

1. **Frontend Initiation:**
   - User accesses `/` (root page)
   - `LoginForm` component renders (located in `app/components/login-form`)
   - User enters username/password
   - Form submits to backend (likely `POST /api/auth/login`)

2. **Backend Processing (`POST /api/auth/login`):**
   - **Route Handler:** `flow_care_api/src/routes/auth.route.ts:166-199`
   - **Validation:**
     - Checks if username/email and password are provided
     - Returns 400 if missing required fields
   - **Service Layer Call:**
     - `AuthService.login()` invoked with credentials
     - Username converted to uppercase before processing
   - **Authentication Logic:**
     - Verifies user credentials against database (User entity)
     - Generates JWT access token via `TokenService.generateToken()`
     - Generates refresh token via `TokenService.generateRefreshToken()`
   - **Response:**
     - Sets `token` cookie (httpOnly, secure in production, sameSite: strict, 1h expiry)
     - Sets `refreshToken` cookie (same security settings)
     - Returns 200 with success message and user object
     - Logs successful login via Winston logger (dev mode)

3. **Frontend Authentication State:**
   - Receives authentication cookies
   - Redirects to `/dashboard` (likely via Next.js navigation)
   - Cookies sent automatically on subsequent requests

4. **Protected Route Access:**
   - User navigates to `/dashboard/*` routes
   - Frontend sends API requests with cookies
   - Backend validates JWT via `AuthMiddleware` (referenced in `auth.route.ts:3,15`)
   - If valid: Grants access
   - If invalid/expired: Returns 401 (triggers re-authentication)

5. **Token Refresh Flow:**
   - When access token expires, frontend calls `POST /api/auth/token/refresh`
   - Backend validates refresh token, issues new access token
   - User session continues without re-login

6. **Logout Flow:**
   - User triggers logout action
   - Frontend calls `POST /api/auth/logout`
   - Backend consumes refresh token (invalidates it)
   - Clears both cookies
   - Frontend redirects to login page

**Alternative Login: Google OAuth Flow**

1. User clicks "Login with Google" → `GET /api/auth/google`
2. Redirects to Google OAuth consent screen
3. Google redirects back to `GET /api/auth/google/callback`
4. Backend creates/retrieves user, generates tokens
5. Sets cookies and redirects to `/dashboard`

**Evidence:**
- Backend auth route: `flow_care_api/src/routes/auth.route.ts`
- Frontend login component: `flowcare_app/app/components/login-form` (referenced in `page.tsx:1`)
- Auth services: `flow_care_api/src/services/AuthService.ts`, `AuthTokenService.ts`

#### Database Connection Flow

**TypeORM Initialization:**

1. **Configuration:** `flow_care_api/src/config/database.ts`
   - Database: PostgreSQL
   - Connection details from environment variables (via custom dotenv config)
   - `synchronize: true` (auto-creates/updates schema - ⚠️ WARNING: should be false in production)
   - Entities registered: `User`, `Hospital`, `Queue`, `QueueEntry`, `Patient`, `HospitalCounters`

2. **Connection Lifecycle:**
   - Connection established before Express server starts
   - If connection fails, server does not start
   - Connection singleton available via `AppDataSource` import

3. **Data Access Pattern:**
   - Services use TypeORM Repository pattern
   - Example: `AppDataSource.getRepository(User)` in UserService
   - Queries use TypeORM Query Builder or Repository methods

**Evidence:** `flow_care_api/src/config/database.ts:1-24`

### 1.4 External Integrations

This section documents all external services, third-party APIs, and integration points used by the Flow Care system.

#### 1.4.1 Database Integration (PostgreSQL)

**Service:** PostgreSQL
**Purpose:** Primary data persistence
**Status:** ✅ Active

**Connection Details:**
- **Driver:** `pg` (node-postgres) v8.14.1
- **ORM:** TypeORM 0.3.22
- **Configuration:** Environment variables (DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_NAME)
- **Connection File:** `flow_care_api/src/config/database.ts`

**Environment Variables Required:**
```
DB_HOST        # PostgreSQL server host
DB_PORT        # PostgreSQL server port (default: 5432)
DB_USER        # Database username
DB_PASSWORD    # Database password
DB_NAME        # Database name
```

**Evidence:**
- Package.json: `flow_care_api/package.json:46` (`pg@8.14.1`)
- Configuration: `flow_care_api/src/config/database.ts:10-21`

#### 1.4.2 Cache/Session Integration (Redis)

**Service:** Redis
**Purpose:** Cache layer and session storage
**Status:** ⚠️ INSTALLED BUT NOT CONFIGURED

**Library:** `redis@4.7.0`

**Intended Use Cases:**
- Refresh token storage
- JWT token blacklist
- Session management (express-session backend)
- Cache layer for frequently accessed data

**Current Implementation:**
- **Fallback:** In-memory `Map<string, string>` used temporarily
- **TODO:** Redis client connection not configured (line 6 of AuthTokenService.ts)

**Missing Configuration:**
- No Redis connection initialization
- No environment variables for Redis (REDIS_HOST, REDIS_PORT, REDIS_PASSWORD)
- No Redis client creation detected

**Evidence:**
- Package.json: `flow_care_api/package.json:47` (`redis@4.7.0`)
- Usage: `flow_care_api/src/services/AuthTokenService.ts:6-8` (TODO + Map fallback)

#### 1.4.3 Authentication Integration (Google OAuth 2.0)

**Service:** Google OAuth 2.0
**Purpose:** Social authentication (Sign in with Google)
**Status:** ✅ Active

**Library:** `passport-google-oauth20@2.0.0`
**Strategy:** Passport.js GoogleStrategy

**Configuration File:** `flow_care_api/src/config/passport.ts`

**OAuth Flow:**
1. User initiates login: `GET /api/auth/google`
2. Redirect to Google consent screen
3. Google callback: `GET /api/auth/google/callback`
4. Backend creates/retrieves user via `UserService.findOrCreateGoogleUser()`
5. Session established with JWT tokens

**Environment Variables Required:**
```
GOOGLE_CLIENT_ID       # Google OAuth Client ID
GOOGLE_CLIENT_SECRET   # Google OAuth Client Secret
GOOGLE_CALLBACK_URL    # OAuth redirect URI (default: http://localhost:2512/api/auth/google/callback)
```

**Route Endpoints:**
- Initiate: `GET /api/auth/google` (auth.route.ts:19-26)
- Callback: `GET /api/auth/google/callback` (auth.route.ts:28-65)

**Evidence:**
- Package.json: `flow_care_api/package.json:45` (`passport-google-oauth20`)
- Config: `flow_care_api/src/config/passport.ts:1-24`
- Routes: `flow_care_api/src/routes/auth.route.ts:19-65`

#### 1.4.4 Email Integration (SMTP via Nodemailer)

**Service:** Email Sending (SMTP)
**Purpose:** Transactional emails (account verification, password reset, notifications)
**Status:** ✅ Integrated

**Library:** `nodemailer@6.10.1`

**Configuration File:** `flow_care_api/src/config/mail.ts`

**Mail Provider Architecture:**
- **Config Layer:** `mail.ts` (SMTP transport configuration)
- **Provider Layer:** `providers/mail/MailProvider.ts` (interface implementation)
- **Service Layer:** `services/MailService.ts` (business logic)

**SMTP Configuration:**
```typescript
{
  host: MAIL_HOST,
  port: MAIL_PORT,
  auth: {
    user: MAIL_USER,
    pass: MAIL_PASS
  }
}
```

**Environment Variables Required:**
```
MAIL_DRIVER       # Email driver (default: "smtp")
MAIL_HOST         # SMTP server host
MAIL_PORT         # SMTP server port
MAIL_USER         # SMTP username
MAIL_PASS         # SMTP password
MAIL_FROM_NAME    # Sender name (default: "API")
MAIL_FROM_EMAIL   # Sender email (default: "email@email.com")
```

**Current Email Templates:**
- Account verification email (`MailService.sendVerifyEmail()`)

**Transport Creation:**
```typescript
nodemailer.createTransport({
  host: dotenv.MAIL_HOST,
  port: Number(dotenv.MAIL_PORT),
  auth: {
    user: dotenv.MAIL_USER,
    pass: dotenv.MAIL_PASS
  }
})
```

**Evidence:**
- Package.json: `flow_care_api/package.json:43` (`nodemailer@6.10.1`)
- Config: `flow_care_api/src/config/mail.ts:1-31`
- Provider: `flow_care_api/src/providers/mail/MailProvider.ts:1-26`
- Service: `flow_care_api/src/services/MailService.ts:1-24`

#### 1.4.5 Frontend Deployment Integration

**Service:** Frontend Hosting
**Status:** ⚠️ PARTIALLY CONFIGURED

**Identified Deployment Target:** Vercel

**Evidence:**
- CORS configuration allows `flow-care-navy.vercel.app` origin
- Found in: `flow_care_api/src/index.ts` (CORS middleware)

**CORS Configuration:**
```typescript
cors({
  origin: [
    'http://localhost:3000',
    'https://flow-care-navy.vercel.app'
  ],
  credentials: true
})
```

**Frontend Repository Link:** UNKNOWN (not found in codebase)

**Evidence:**
- CORS config: `flow_care_api/src/index.ts:18-23`

#### 1.4.6 Security Integrations

**Helmet.js (HTTP Security Headers):**
- **Library:** `helmet@8.1.0`
- **Purpose:** Set security-related HTTP headers
- **Status:** ✅ Active
- **Evidence:** `flow_care_api/package.json:40`

**bcrypt (Password Hashing):**
- **Library:** `bcrypt@5.1.1`
- **Purpose:** Password hashing and verification
- **Status:** ✅ Active
- **Evidence:** `flow_care_api/package.json:33`

**jsonwebtoken (JWT):**
- **Library:** `jsonwebtoken@9.0.2`
- **Purpose:** JWT token generation and validation
- **Status:** ✅ Active
- **Configuration:** JWT_SECRET environment variable
- **Evidence:** `flow_care_api/package.json:42`

#### 1.4.7 Missing/Not Configured Integrations

**Payment Gateways:** ❌ None detected
- No Stripe, PayPal, or other payment integrations
- Subscriptions module exists in frontend but no backend integration found

**SMS/WhatsApp:** ❌ None detected
- `Hospital.whatsapp` field exists but no integration found
- No Twilio, Vonage, or similar SDKs detected

**Push Notifications:** ❌ None detected
- No Firebase Cloud Messaging, OneSignal, or push notification services

**Cloud Storage:** ❌ None detected
- No AWS S3, Azure Blob Storage, or Google Cloud Storage
- Image fields store URLs only (external hosting assumed)

**Analytics:** ❌ None detected
- No Google Analytics, Mixpanel, or analytics SDKs

**Error Tracking:** ❌ None detected
- No Sentry, Rollbar, or error monitoring services

**CDN:** UNKNOWN
- No explicit CDN configuration found in codebase

---

## 2. Backend State (`flow_care_api`)

### 2.1 Contracts and Data Models

This section documents all data structures, DTOs (Data Transfer Objects), validation schemas, and interface contracts used throughout the backend API.

#### 2.1.1 TypeORM Entities (Database Models)

**Purpose:** Define database table structures, relationships, and ORM mappings using TypeORM decorators.

**Location:** `flow_care_api/src/models/`

| Entity | Schema | Table Name | File Path | Description |
|--------|--------|-----------|-----------|-------------|
| `User` | auth | users | `src/models/User.ts` | User accounts with authentication and profile data |
| `Hospital` | core | hospitals | `src/models/Hospital.ts` | Hospital/clinic entities with location and operational data |
| `Patient` | core | patients | `src/models/Patient.ts` | Patient records with medical and demographic information |
| `Queue` | core | queues | `src/models/Queue.ts` | Queue definitions for patient flow management |
| `QueueEntry` | core | queue_entries | `src/models/QueueEntry.ts` | Individual patient entries in queues |
| `HospitalCounters` | core | hospital_counters | `src/models/HospitalCounters.ts` | Auto-increment counters for hospital-specific IDs (e.g., MRN) |

**Entity Details:**

**User Entity** (`src/models/User.ts`):
- **Primary Key:** UUID (`id`)
- **Key Fields:**
  - Authentication: `username` (varchar 25, unique), `email` (text, unique), `password` (text, nullable)
  - Profile: `name`, `cpf` (varchar 14, unique), `phone`, `birth` (date)
  - Role: `role` (text - admin, doctor, nurse, etc.)
  - Medical: `crm` (varchar 20), `specialty`, `position`
  - Verification: `is_verified` (boolean), `verification_token`, `verification_expires` (timestamp)
  - Security: `is_active` (boolean), `last_login`, `login_attempts`, `blocked_at`
- **Relationships:**
  - ManyToOne with `Hospital` (via `hospital_id`)
  - OneToMany with `Patient` (patients created by user)
- **Timestamps:** `created_at`, `updated_at`

**Hospital Entity** (`src/models/Hospital.ts`):
- **Primary Key:** UUID (`id`)
- **Key Fields:**
  - Identity: `name`, `code` (varchar 10, unique), `cnpj` (varchar 18, unique)
  - Contact: `phone`, `email`, `whatsapp`, `website`
  - Address: `zip_code`, `street`, `number`, `complement`, `neighborhood`, `city`, `state` (varchar 2)
  - Geolocation: `lat` (decimal 10,6), `lng` (decimal 10,6)
  - Metadata: `image`, `description`, `rating` (numeric 2,1), `social_links` (jsonb)
  - Capacity: `beds_available` (int), `uti_available` (int), `emergency_level` (text: baixa/média/alta)
  - Operations: `status` (text: active/inactive/offline), `opening_time` (time), `closing_time` (time)
- **Relationships:**
  - OneToMany with `User`, `Queue`, `QueueEntry`, `Patient`, `HospitalCounters`
- **Timestamps:** `created_at`, `updated_at`

**Patient Entity** (`src/models/Patient.ts`):
- **Primary Key:** UUID (`id`)
- **Key Fields:**
  - Identity: `full_name`, `medical_record_number` (varchar 50), `cpf` (varchar 14)
  - Demographics: `date_of_birth` (date), `gender` (varchar 10)
  - Contact: `phone`, `email`
  - Address: Full address fields + `lat`/`lng` (decimal 9,6)
  - Status: `status` (enum: active/inactive/deceased)
- **Relationships:**
  - ManyToOne with `Hospital` (CASCADE delete)
  - ManyToOne with `User` (optional - linked patient account)
- **Unique Constraints:**
  - `UQ_PATIENT_HOSP_MRN`: (hospital_id, medical_record_number)
  - `UQ_PATIENT_HOSP_CPF`: (hospital_id, cpf)
- **Indexes:** `IDX_PATIENT_HOSPITAL` on `hospital_id`
- **Timestamps:** `created_at`, `updated_at`, `deleted_at` (soft delete support)

**Queue Entity** (`src/models/Queue.ts`):
- **Primary Key:** UUID (`id`)
- **Key Fields:**
  - `name` (text), `hospital_id` (uuid)
  - `default_priority` (text: low/normal/high)
  - `avg_estimated_time` (int - minutes)
  - `requires_triage` (boolean), `is_active` (boolean)
  - `visibility` (text: public/internal)
  - `attendance_type` (text - consultation, emergency, etc.)
- **Relationships:**
  - ManyToOne with `Hospital`
  - OneToMany with `QueueEntry`
- **Timestamps:** `created_at`, `updated_at`

**QueueEntry Entity** (`src/models/QueueEntry.ts`):
- **Primary Key:** UUID (`id`)
- **Key Fields:**
  - References: `patient_id`, `queue_id`, `hospital_id` (all uuid)
  - `ticket_number` (text - display identifier)
  - `priority` (text: low/normal/high), `category` (text: general/priority/emergency/laboratory/consultation)
  - `estimated_time` (int - minutes), `status` (text: waiting/attending/finished)
  - `notes` (text, optional), `entry_date` (timestamp)
- **Relationships:**
  - ManyToOne with `Queue`, `Hospital`
- **Indexes:** `IDX_QUEUE_ID`, `IDX_STATUS`
- **Timestamps:** `created_at`, `updated_at`

**HospitalCounters Entity** (`src/models/HospitalCounters.ts`):
- **Primary Key:** UUID (`id`)
- **Key Fields:**
  - `hospital_id` (uuid), `next_mrn` (bigint - Medical Record Number counter)
- **Relationships:**
  - ManyToOne with `Hospital`
- **Timestamps:** `created_at`, `updated_at`
- **Purpose:** Maintains auto-incrementing counters for hospital-scoped identifiers

#### 2.1.2 Data Transfer Objects (DTOs)

**Purpose:** Define input/output data structures for API endpoints, decoupled from database entities.

**Location:** `flow_care_api/src/types/*.d.ts`

| DTO | File Path | Purpose | Used By |
|-----|-----------|---------|---------|
| `HospitalDTO` | `src/types/hospital.d.ts` | Hospital creation/update request body | HospitalService, hospital routes |
| `HospitalQueryFilter` | `src/types/hospital.d.ts` | Hospital search/filter parameters | GET /hospitals |
| `PatientDTO` | `src/types/patient.d.ts` | Patient creation/update request body | PatientService, patient routes |
| `QueueDTO` | `src/types/queue.d.ts` | Queue creation request body | QueueService, queue routes |
| `QueueEntryDTO` | `src/types/queue.d.ts` | Queue entry creation request body | QueueService, queue entry routes |
| `TokenPayload` | `src/types/auth.d.ts` | JWT token payload structure | AuthTokenService, auth middleware |

**DTO Specifications:**

**HospitalDTO** (`src/types/hospital.d.ts`):
```typescript
interface HospitalDTO {
  name: string;
  cnpj: string;
  state_registration?: string;
  phone?: string;
  email?: string;
  whatsapp?: string;
  website?: string;
  // Address fields
  zip_code?: string;
  street?: string;
  number?: string;
  complement?: string;
  neighborhood?: string;
  city?: string;
  state?: string;
  lat?: number;
  lng?: number;
  // Metadata
  image?: string;
  description?: string;
  rating?: number;
  social_links?: {
    instagram?: string;
    facebook?: string;
    linkedin?: string;
  };
  // Capacity
  beds_available?: number;
  uti_available?: number;
  emergency_level?: "Baixa" | "Média" | "Alta";
  // Status
  status?: "active" | "inactive" | "offline";
  opening_time?: string;  // Format: "HH:MM"
  closing_time?: string;  // Format: "HH:MM"
}
```

**HospitalQueryFilter** (`src/types/hospital.d.ts`):
```typescript
interface HospitalQueryFilter {
  category?: string;
  lat?: number;
  lng?: number;
  radiusKm?: number;  // Default: 10
  state?: string;     // 2-letter state code
  city?: string;
  openNow?: boolean;
  status?: "active" | "inactive" | "offline";
}
```

**PatientDTO** (`src/types/patient.d.ts`):
```typescript
interface PatientDTO {
  name: string;
  cpf: string;
  phone?: string;
  email?: string;
  gender?: string;
  birth?: Date;
  zip_code?: string;
  state?: string;
  city?: string;
  street?: string;
  number?: string;
  complement?: string;
  neighborhood?: string;
  lat?: number;
  lng?: number;
  image?: string;
}
```

**QueueDTO & QueueEntryDTO** (`src/types/queue.d.ts`):
```typescript
interface QueueDTO {
  name: string;
  hospital_id: string;
  default_priority?: 'low' | 'normal' | 'high';
  avg_estimated_time: number;
  triage_required?: boolean;
  is_active?: boolean;
  visibility?: 'public' | 'internal';
  attendance_type: string;
}

interface QueueEntryDTO {
  patient_id: string;
  queue_id: string;
  hospital_id: string;
  ticket_number: string;
  category?: 'general' | 'priority' | 'emergency' | 'laboratory' | 'consultation';
  priority?: 'low' | 'normal' | 'high';
  estimated_time?: number;
  notes?: string;
  status?: 'waiting' | 'attending' | 'finished';
  entry_date?: Date;
}
```

**TokenPayload** (`src/types/auth.d.ts`):
```typescript
interface TokenPayload {
  id: string;
  name: string;
  email: string;
  role: string;
  hospital_id?: string;
  iat?: number;  // Issued At (Unix timestamp)
  exp?: number;  // Expiration (Unix timestamp)
}
```

#### 2.1.3 Validation Schemas (Joi)

**Purpose:** Runtime request body validation using Joi schema definitions.

**Location:** `flow_care_api/src/schemas/`

| Schema | File Path | Validates | Middleware |
|--------|-----------|-----------|------------|
| `hospitalSchema` | `src/schemas/hospital.schema.ts` | Hospital creation/update | validateBody(hospitalSchema) |
| `hospitalFilterSchema` | `src/schemas/hospital.schema.ts` | Hospital query parameters | validateBody(hospitalFilterSchema) |
| `patientSchema` | `src/schemas/patient.schema.ts` | Patient creation | validateBody(patientSchema) |
| `queueSchema` | `src/schemas/queue.schema.ts` | Queue creation | validateBody(queueSchema) |
| `queueEntrySchema` | `src/schemas/queue.schema.ts` | Queue entry creation | validateBody(queueEntrySchema) |

**Validation Middleware:** `src/middlewares/validateBody.ts`

**Schema Validation Rules:**

**hospitalSchema** (`src/schemas/hospital.schema.ts`):
- **Required:** `name`, `cnpj` (length 14)
- **Optional:**
  - Contact: `phone`, `email` (email format), `whatsapp`, `website` (URI format)
  - Address: All address fields, `state` (length 2)
  - Geolocation: `lat` (number), `lng` (number)
  - Metadata: `image` (URI), `description`, `rating` (0-5), `social_links` (object: instagram/facebook/linkedin)
  - Capacity: `beds_available` (integer), `uti_available` (integer), `emergency_level` (enum: "Baixa"/"Média"/"Alta")
  - Status: `status` (enum: active/inactive/offline), `opening_time` (pattern: HH:MM), `closing_time` (pattern: HH:MM)

**hospitalFilterSchema** (`src/schemas/hospital.schema.ts`):
- Pagination: `page` (min 1, default 1), `limit` (min 1, max 100, default 20)
- Geolocation: `lat` (-90 to 90), `lng` (-180 to 180), `radiusKm` (positive, default 10)
- Filters: `category`, `state` (length 2), `city`, `openNow` (boolean), `status`

**patientSchema** (`src/schemas/patient.schema.ts`):
- **Required:** `full_name`, `cpf` (length 11)
- **Optional:** `phone`, `email` (email format), `gender`, `date_of_birth` (date), address fields, `lat`, `lng`, `image` (URI)

**queueSchema & queueEntrySchema** (`src/schemas/queue.schema.ts`):
- **queueSchema:**
  - Required: `name`, `avg_estimated_time`, `attendance_type`
  - Optional: `default_priority` (enum: low/normal/high), `triage_required`, `is_active`, `visibility` (enum: public/internal)
- **queueEntrySchema:**
  - Required: `patient_id`
  - Optional: `category` (enum: general/priority/emergency/laboratory/consultation), `priority`, `estimated_time`, `notes`, `status` (enum: waiting/attending/finished), `entry_date`
  - **TODO Comment:** "Generate Ticket-number" (auto-generation not implemented)

#### 2.1.4 Data Serialization

**Format:** JSON (application/json)

**Serialization Layer:**
- TypeORM entities are automatically serialized to JSON by Express `res.json()`
- No custom serializers detected
- JSONB columns: `Hospital.social_links` (PostgreSQL native JSON storage)

**Response Patterns:**
- Success: `{ message: string, data: T }`
- Error: `{ message: string, error?: any }` (via AppError middleware)
- Pagination: TBD (no standardized pagination wrapper found)

#### 2.1.5 Enums and Constants

**PatientStatus Enum** (`src/models/Patient.ts:17-21`):
```typescript
enum PatientStatus {
  ACTIVE   = "active",
  INACTIVE = "inactive",
  DECEASED = "deceased",
}
```

**String Literal Types (from DTOs):**
- Priority Levels: `'low' | 'normal' | 'high'`
- Queue Visibility: `'public' | 'internal'`
- Queue Entry Category: `'general' | 'priority' | 'emergency' | 'laboratory' | 'consultation'`
- Queue Entry Status: `'waiting' | 'attending' | 'finished'`
- Hospital Status: `'active' | 'inactive' | 'offline'`
- Emergency Level: `'Baixa' | 'Média' | 'Alta'`

**Evidence:** Defined in `src/types/*.d.ts` and `src/schemas/*.schema.ts`

### 2.2 Database Schema

#### Entities Catalog

**See Section 2.1.1 above for complete entity documentation.**

Summary Table:

| Entity | Schema | Table Name | Primary Key | Foreign Keys |
|--------|--------|-----------|-------------|--------------|
| User | auth | users | id (uuid) | hospital_id → hospitals.id |
| Hospital | core | hospitals | id (uuid) | - |
| Patient | core | patients | id (uuid) | hospital_id → hospitals.id, user_id → users.id |
| Queue | core | queues | id (uuid) | hospital_id → hospitals.id |
| QueueEntry | core | queue_entries | id (uuid) | patient_id, queue_id → queues.id, hospital_id → hospitals.id |
| HospitalCounters | core | hospital_counters | id (uuid) | hospital_id → hospitals.id |

#### Relationships

**Relationship Map:**

```
Hospital (1) ←→ (N) User
Hospital (1) ←→ (N) Patient
Hospital (1) ←→ (N) Queue
Hospital (1) ←→ (N) QueueEntry
Hospital (1) ←→ (N) HospitalCounters

User (1) ←→ (N) Patient (optional - for linked patient accounts)

Queue (1) ←→ (N) QueueEntry
```

**Key Cascade Rules:**
- Patient → Hospital: ON DELETE CASCADE (deleting hospital removes all patients)
- Other relationships: Default (prevent deletion if referenced)

### 2.3 API Catalog

#### Endpoints

| Method | Path | Controller | Authentication | Description |
|--------|------|------------|----------------|-------------|
| TBD | TBD | TBD | TBD | TBD |

### 2.4 Modules

#### Domain Modules

| Module | Responsibility | Entities | Routes |
|--------|---------------|----------|--------|
| TBD | TBD | TBD | TBD |

### 2.5 Infrastructure

#### 2.5.1 Persistence Layer

**Database Technology:** PostgreSQL

**ORM:** TypeORM 0.3.22

**Configuration File:** `flow_care_api/src/config/database.ts`

**Connection Details:**
- **Type:** PostgreSQL (`pg` driver v8.14.1)
- **Host:** Configured via `DB_HOST` environment variable
- **Port:** Configured via `DB_PORT` (default: 5432)
- **Database:** Configured via `DB_NAME`
- **User:** Configured via `DB_USER`
- **Password:** Configured via `DB_PASSWORD`
- **Connection Singleton:** `AppDataSource` exported from `config/database.ts`

**Entity Registration:**
- `User` (auth schema)
- `Hospital` (core schema)
- `Queue` (core schema)
- `QueueEntry` (core schema)
- `Patient` (core schema)
- `HospitalCounters` (core schema)

**ORM Configuration:**
```typescript
{
  type: "postgres",
  synchronize: true,  // ⚠️ WARNING: Should be false in production
  logging: false,
  entities: [User, Hospital, Queue, QueueEntry, Patient, HospitalCounters],
  subscribers: [],
  migrations: []
}
```

**⚠️ Production Risk:** `synchronize: true` automatically creates/updates schema on every application start. This should be disabled in production and replaced with controlled migrations.

**Migration Status:**
- **Current State:** No migration files found (`migrations: []`)
- **Recommended:** Implement TypeORM migrations for production schema management

**Repository Pattern:**
- Services access data via `AppDataSource.getRepository(Entity)`
- TypeORM Repository methods used throughout services
- No custom repository classes detected

**Evidence:**
- Config: `flow_care_api/src/config/database.ts:1-24`
- Database initialization: `flow_care_api/src/index.ts` (connection established before server starts)
- Entities: `flow_care_api/src/models/` (6 entity files)

#### 2.5.2 Cache Layer (Redis)

**Technology:** Redis 4.7.0

**Status:** ⚠️ INSTALLED BUT NOT FULLY IMPLEMENTED

**Current Usage:** In-Memory Fallback (Map-based)

**Implementation File:** `flow_care_api/src/services/AuthTokenService.ts`

**Current State:**
- Redis client library installed (`redis@4.7.0` in package.json)
- **TODO comment at line 6:** "Configurar Redis Client"
- Using `Map<string, string>` as temporary in-memory storage:
  - `redisList`: Stores refresh tokens (`rt_{hash}` → `userId`)
  - `blackList`: Stores invalidated JWT tokens (`bl_{hash}` → `token`)

**Intended Use Cases:**
1. **Refresh Token Storage** (`generateRefreshToken`, `getRefreshOwner`, `consumeRefreshToken`)
2. **JWT Blacklist** (`addTokenToBlackList`, `isTokenBlacklisted`)

**Current Limitations:**
- ⚠️ Data is not persistent (lost on server restart)
- ⚠️ Not suitable for multi-instance deployments (no shared state)
- ⚠️ No connection configuration found

**Missing Implementation:**
1. Redis client connection not initialized (library installed but not configured)
2. `Map` fallback currently in use instead of Redis commands
3. No environment variables configured for Redis (host, port, password)
4. No Redis health checks

**Evidence:**
- Package.json: `flow_care_api/package.json:47` (redis dependency)
- Implementation: `flow_care_api/src/services/AuthTokenService.ts:1-45`
- TODO marker: `flow_care_api/src/services/AuthTokenService.ts:6`

#### 2.5.3 Logging System

**Technology:** Winston 3.17.0

**Configuration File:** `flow_care_api/src/utils/logger.ts`

**Logger Architecture:**

**Dual Logger Pattern:**
1. **Console Logger:**
   - Transport: Console output
   - Format: Colorized with timestamp
   - Use: Default logging (development mode)
   - Level: info (info, warn, error, debug)

2. **File Logger:**
   - Transport: File (`logs/app.log`)
   - Format: Timestamped plaintext
   - Use: Persistent logs (opt-in via `toFile` parameter)
   - Level: info

**Custom Logger Interface:**
```typescript
interface Logger {
  info(service: string, message: string, toFile?: boolean): void
  error(service: string, message: string, toFile?: boolean): void
  warn(service: string, message: string, toFile?: boolean): void
  debug(service: string, message: string, toFile?: boolean): void
}
```

**Log Format Pattern:**
```
[YYYY-MM-DD HH:mm:ss] [service-name] LEVEL: message
```

**Usage Pattern:**
```typescript
import logger from './utils/logger'

// Console only (default)
logger.info('AuthService', 'User logged in successfully')

// File logging (persistent)
logger.error('DatabaseService', 'Connection failed', true)
```

**Current Usage Locations:**
- `flow_care_api/src/index.ts` (database connection errors)
- `flow_care_api/src/routes/auth.route.ts` (login events)
- `flow_care_api/src/routes/queue.route.ts` (queue operations)
- `flow_care_api/src/services/AuthService.ts` (authentication events)
- `flow_care_api/src/services/QueueService.ts` (queue service operations)

**Log Storage:**
- File path: `logs/app.log` (relative to project root)
- Rotation: NOT CONFIGURED (no log rotation detected)
- Retention: UNKNOWN

**Observability Gaps:**
- ❌ No structured logging (JSON format for log aggregators)
- ❌ No log rotation policy
- ❌ No request ID tracking for distributed tracing
- ❌ No integration with external logging services (CloudWatch, Datadog, etc.)
- ❌ No correlation IDs for request tracking
- ❌ No performance metrics logging

**Evidence:**
- Package.json: `flow_care_api/package.json:50` (winston dependency)
- Logger implementation: `flow_care_api/src/utils/logger.ts:1-78`
- Usage: `grep -r "logger\." flow_care_api/src/` (6 files)

#### 2.5.4 File Storage

**Status:** NOT IMPLEMENTED

**Current State:**
- No file upload middleware detected (multer, formidable, etc.)
- No cloud storage integration (AWS S3, Azure Blob, GCP Storage)
- No local file system storage abstraction

**Image Fields in Entities:**
- `User.image` (text field - likely stores URLs)
- `Hospital.image` (text field - likely stores URLs)
- `Patient.image` (text field - likely stores URLs)

**Assumed Strategy:** External URL storage (images hosted elsewhere, URLs stored in database)

**Evidence:**
- No `multer` in package.json
- No storage-related configuration files
- Entity fields: `Hospital.ts:34`, `User.ts`, `Patient.ts`

#### 2.5.5 Docker Infrastructure

**Backend Containerization:**

**Dockerfile:** `flow_care_api/Dockerfile`

**Multi-Stage Build:**
1. **Builder Stage:**
   - Base: `node:20-alpine`
   - Installs all dependencies (including devDependencies)
   - Compiles TypeScript via `npm run build`
   - Output: `dist/` directory

2. **Production Stage:**
   - Base: `node:20-alpine`
   - Installs only production dependencies (`npm install --only=production`)
   - Copies compiled `dist/` from builder stage
   - Copies `.env.production` for runtime configuration
   - Exposes port: 6752 (internal)
   - Entry point: `node dist/index.js`

**Docker Compose:** `flow_care_api/docker-compose.yml`

**Service Configuration:**
- Service name: `flow_care_api`
- Container name: `flow_care_api`
- Build: Local Dockerfile (`.`)
- Port mapping: `2512:2512` (host:container)
- Environment: `DEV_ENV=production`
- **Missing:** No volume mounts (logs not persisted)
- **Missing:** No health checks defined
- **Missing:** No dependency services (PostgreSQL, Redis)

**Frontend Containerization:**
- **Status:** ❌ NOT CONFIGURED
- No Dockerfile found in `flowcare_app/`
- No docker-compose.yml for frontend

**Production Deployment:**
- Backend: Docker-ready (multi-stage optimized build)
- Frontend: Manual deployment (likely Vercel or similar platform)

**Evidence:**
- Dockerfile: `flow_care_api/Dockerfile:1-21`
- Docker Compose: `flow_care_api/docker-compose.yml:1-9`
- Frontend search: No Dockerfile found in `flowcare_app/`

---

## 3. Frontend State (`flowcare_app`)

### 3.1 Sitemap

#### App Router Structure

| Route | Page Component | Authentication | Description |
|-------|---------------|----------------|-------------|
| TBD | TBD | TBD | TBD |

### 3.2 Components Inventory

#### UI Components (`/components/ui`)

| Component | File Path | Shadcn/UI | Usage |
|-----------|-----------|-----------|-------|
| TBD | TBD | TBD | TBD |

#### Business Components

| Component | File Path | Purpose | Dependencies |
|-----------|-----------|---------|--------------|
| TBD | TBD | TBD | TBD |

### 3.3 API Integration

#### How Frontend Communicates with Backend

TBD

#### API Client Configuration

TBD

---

## 4. Authentication & Authorization

### 4.1 Backend Auth

#### Strategy
TBD

#### Implementation Files
TBD

### 4.2 Frontend Auth

#### Session Management
TBD

#### Protected Routes
TBD

---

## 5. Testing Strategy

### 5.1 Backend Tests (`flow_care_api`)

**Status:** ❌ NO TESTING INFRASTRUCTURE IMPLEMENTED

**Current State:**

The backend codebase has **zero testing implementation**:

- **Test Files:** ❌ None found
  - No `*.test.ts` or `*.spec.ts` files in `src/` directory
  - No test directories (`__tests__/`, `tests/`, `spec/`)

- **Test Framework:** ❌ Not installed
  - No Jest, Vitest, Mocha, or any test runner in package.json
  - No test configuration files detected

- **Test Scripts:** ❌ Not configured
  - No `test`, `test:unit`, or `test:integration` scripts in package.json
  - Only scripts available: `dev`, `dev-win`, `build`

- **Coverage Tools:** ❌ Not configured
  - No coverage reporters (Istanbul, c8)
  - No coverage thresholds defined

- **Fixtures/Mocks:** ❌ Not found
  - No test fixtures directory
  - No snapshot files
  - No golden files for expected outputs

**Evidence:**
```bash
# Search for test files in backend
find /mnt/c/Users/vidal/Documents/flow-care/flow_care_api/src -type f \( -name "*.test.ts" -o -name "*.spec.ts" \)
# Result: No output (no test files found)

# Search for test directories
find /mnt/c/Users/vidal/Documents/flow-care/flow_care_api -type d \( -name "tests" -o -name "__tests__" -o -name "spec" \) | grep -v node_modules
# Result: No output (no test directories found)

# Check package.json for test configuration
cat flow_care_api/package.json | grep -E "test|jest|vitest|mocha"
# Result: No test-related dependencies or scripts
```

**Testing Gaps:**
1. ❌ No unit tests for services (AuthService, UserService, HospitalService, etc.)
2. ❌ No integration tests for API endpoints
3. ❌ No database integration tests (TypeORM repositories)
4. ❌ No validation schema tests (Joi schemas)
5. ❌ No middleware tests (authentication, error handling)
6. ❌ No mock implementations for external services (email, OAuth)
7. ❌ No test database configuration
8. ❌ No test data seeding utilities

**Standard Test Structure (for reference - not implemented):**
```
flow_care_api/
├── src/
│   └── __tests__/          # Unit tests (not exists)
│       ├── services/
│       ├── routes/
│       ├── middlewares/
│       └── utils/
├── tests/                  # Integration tests (not exists)
│   ├── integration/
│   └── fixtures/
└── jest.config.js          # Test configuration (not exists)
```

**Common Test Frameworks:** Jest or Vitest (TypeScript support)

**Evidence:**
- Package.json: `/mnt/c/Users/vidal/Documents/flow-care/flow_care_api/package.json` (lines 5-9, no test scripts)
- Directory scan: No test directories found in `flow_care_api/`

---

### 5.2 Frontend Tests (`flowcare_app`)

**Status:** ❌ NO TESTING INFRASTRUCTURE IMPLEMENTED

**Current State:**

The frontend codebase has **zero testing implementation**:

- **Test Files:** ❌ None found
  - No `*.test.ts`, `*.test.tsx`, `*.spec.ts`, or `*.spec.tsx` files in `app/` directory
  - No test directories (`__tests__/`, `tests/`, `spec/`)

- **Test Framework:** ❌ Not installed
  - No Jest, Vitest, React Testing Library, or any test framework in package.json
  - No E2E framework (Playwright, Cypress, Puppeteer)

- **Test Scripts:** ❌ Not configured
  - No `test`, `test:unit`, or `test:e2e` scripts in package.json
  - Available scripts: `dev`, `build`, `start`, `lint`

- **Coverage Tools:** ❌ Not configured
  - No coverage configuration
  - No coverage thresholds

- **Fixtures/Snapshots:** ❌ Not found
  - No component snapshots
  - No fixture data files
  - No mock service workers (MSW) for API mocking

**Evidence:**
```bash
# Search for test files in frontend
find /mnt/c/Users/vidal/Documents/flow-care/flowcare_app -type f \( -name "*.test.ts" -o -name "*.test.tsx" -o -name "*.spec.ts" -o -name "*.spec.tsx" \) | grep -v node_modules
# Result: No output (no test files found)

# Search for test configuration
find /mnt/c/Users/vidal/Documents/flow-care/flowcare_app -maxdepth 2 -type f \( -name "jest.config.*" -o -name "vitest.config.*" -o -name "cypress.config.*" -o -name "playwright.config.*" \)
# Result: No output (no test configuration files)

# Check package.json for test dependencies
cat flowcare_app/package.json | grep -E "test|jest|vitest|cypress|playwright"
# Result: No test-related dependencies
```

**Testing Gaps:**
1. ❌ No component unit tests (React components)
2. ❌ No integration tests (user flows)
3. ❌ No E2E tests (browser automation)
4. ❌ No hook tests (custom React hooks in `app/hooks/`)
5. ❌ No form validation tests (React Hook Form + Zod)
6. ❌ No accessibility tests (a11y compliance)
7. ❌ No visual regression tests
8. ❌ No API mocking setup for tests

**Standard Test Structure (for reference - not implemented):**
```
flowcare_app/
├── app/
│   └── __tests__/          # Unit tests (not exists)
│       ├── components/
│       ├── hooks/
│       └── lib/
├── e2e/                    # E2E tests (not exists)
│   ├── login.spec.ts
│   ├── dashboard.spec.ts
│   └── fixtures/
└── vitest.config.ts        # Test configuration (not exists)
```

**Common Test Stack:**
- **Unit/Component Tests:** Vitest + React Testing Library
- **E2E Tests:** Playwright (matches Next.js ecosystem)
- **API Mocking:** MSW (Mock Service Worker)

**Evidence:**
- Package.json: `/mnt/c/Users/vidal/Documents/flow-care/flowcare_app/package.json` (lines 5-10, no test scripts)
- Directory scan: No test directories found in `flowcare_app/`

---

### 5.3 Test Execution Commands

**Status:** ❌ NO TEST COMMANDS AVAILABLE

Since no testing infrastructure exists, there are no executable test commands.

**Expected Commands (Not Available):**
```bash
# Backend (if implemented)
cd flow_care_api
npm test              # Run all tests
npm run test:unit     # Run unit tests only
npm run test:int      # Run integration tests
npm run test:coverage # Generate coverage report

# Frontend (if implemented)
cd flowcare_app
npm test              # Run component tests
npm run test:e2e      # Run E2E tests with Playwright
npm run test:watch    # Watch mode for TDD
npm run test:coverage # Coverage report
```

---

### 5.4 Test Reproducibility & Fixtures

**Status:** ❌ NO FIXTURES OR TEST DATA

**Current State:**

- **Golden Files:** ❌ Not found
  - No expected output files for comparison
  - No snapshot files

- **Test Fixtures:** ❌ Not found
  - No seed data for tests
  - No factory functions for test entities
  - No mock data generators

- **Database Seeding:** ❌ Not configured
  - No test database setup scripts
  - No migration/rollback utilities for tests
  - No in-memory database configuration (sqlite)

- **API Mocking:** ❌ Not configured
  - No mock server setup
  - No fixture responses for external APIs (Google OAuth, SMTP)

**Standard Fixture Structure (for reference - not implemented):**
```
tests/
├── fixtures/
│   ├── users.json           # Sample user data
│   ├── hospitals.json       # Sample hospital data
│   └── queue-entries.json   # Sample queue data
├── factories/
│   ├── user.factory.ts      # User entity factory
│   └── hospital.factory.ts  # Hospital entity factory
└── setup/
    ├── test-db.ts           # Test database initialization
    └── seed.ts              # Test data seeding
```

**Evidence:**
- No `fixtures/` or `factories/` directories found in either project
- No `setup/` or `test-helpers/` directories

---

### 5.5 Testing Summary

**Overall Testing Maturity:** 🔴 **CRITICAL GAP**

| Category | Backend | Frontend | Status |
|----------|---------|----------|--------|
| Test Files | 0 | 0 | ❌ None |
| Test Framework | Not installed | Not installed | ❌ None |
| Test Scripts | Not configured | Not configured | ❌ None |
| Coverage | Not configured | Not configured | ❌ None |
| Fixtures | Not found | Not found | ❌ None |
| E2E Tests | N/A | Not found | ❌ None |

**Critical Recommendations:**
1. **Immediate:** Set up Jest/Vitest for backend unit tests
2. **High Priority:** Implement tests for authentication flows (security critical)
3. **High Priority:** Add E2E tests for core user journeys (login, queue management)
4. **Medium Priority:** Set up component tests for frontend UI
5. **Medium Priority:** Configure test database and fixtures
6. **Low Priority:** Add visual regression testing for UI consistency

**Risk Assessment:**
- 🔴 **HIGH RISK:** No test coverage means bugs go undetected until production
- 🔴 **HIGH RISK:** Refactoring without tests is extremely dangerous
- 🔴 **MEDIUM RISK:** No automated validation of business logic correctness
- 🟡 **MEDIUM RISK:** Manual testing required for every change (slow, error-prone)

---

## 6. CI/CD & Quality Gates

### 6.1 CI/CD Pipelines

**Status:** ❌ NO FORMAL CI/CD PIPELINE DETECTED

**Evidence:**
- No `.github/workflows/` directory found
- No `gitlab-ci.yml`, `bitbucket-pipelines.yml`, `azure-pipelines.yml`, or `Jenkinsfile` found
- No automated CI/CD configuration detected in repository root or project directories

**Current Deployment Method:** Manual

The project relies on manual deployment processes using:
1. **Docker containerization** (backend only)
2. **npm scripts** for build/dev commands

**Docker-based Deployment (Backend Only):**

| File | Location | Purpose | Evidence |
|------|----------|---------|----------|
| `Dockerfile` | `flow_care_api/Dockerfile` | Multi-stage production image build | Node 20 Alpine, builds TypeScript to dist/ |
| `docker-compose.yml` | `flow_care_api/docker-compose.yml` | Container orchestration for local/production | Exposes port 2512, sets DEV_ENV=production |

**Dockerfile Build Stages:**
1. **Builder Stage:**
   - Base: `node:20-alpine`
   - Installs all dependencies (including devDependencies)
   - Compiles TypeScript (`npm run build` → `dist/`)
2. **Production Stage:**
   - Base: `node:20-alpine`
   - Installs only production dependencies
   - Copies compiled `dist/` from builder
   - Copies `.env.production`
   - Exposes port 6752
   - CMD: `node dist/index.js`

**Manual Deployment Commands:**
```bash
# Backend
cd flow_care_api
docker-compose up  # Build and run container on port 2512

# Frontend (No Docker configuration found)
cd flowcare_app
npm run build  # Creates production build
npm start      # Starts production server
```

### 6.2 Quality Gates

**Status:** ⚠️ BASIC QUALITY GATES (npm scripts only)

**Backend Quality Checks (`flow_care_api`):**

| Check | Command | Status | Evidence |
|-------|---------|--------|----------|
| Build | `npm run build` | ✅ Configured | Compiles TypeScript with `tsc` |
| Linting | N/A | ❌ NOT FOUND | No lint script in package.json |
| Unit Tests | N/A | ❌ NOT FOUND | No test script in package.json |
| Integration Tests | N/A | ❌ NOT FOUND | No test script in package.json |
| Type Checking | Implicit in build | ✅ Enabled | TypeScript strict mode in tsconfig.json |

**Frontend Quality Checks (`flowcare_app`):**

| Check | Command | Status | Evidence |
|-------|---------|--------|----------|
| Build | `npm run build` | ✅ Configured | Next.js production build |
| Linting | `npm run lint` | ✅ Configured | ESLint via `next lint` |
| Unit Tests | N/A | ❌ NOT FOUND | No test script in package.json |
| E2E Tests | N/A | ❌ NOT FOUND | No test script in package.json |
| Type Checking | Implicit in build | ✅ Enabled | TypeScript strict mode |

**Pre-commit Hooks:** ❌ NOT FOUND (no `.husky/` or `.git/hooks/` configuration detected)

**Code Coverage:** ❌ NOT CONFIGURED (no Jest/Vitest/Coverage tools detected)

**Security Scanning:** UNKNOWN (no tools like Snyk, Dependabot, or npm audit automation detected)

**Identified Gaps:**
1. No automated CI/CD pipeline (GitHub Actions, GitLab CI, etc.)
2. No automated testing in either frontend or backend
3. No test scripts defined in package.json files
4. No pre-commit hooks or commit quality validation
5. No code coverage tracking
6. No automated security scanning
7. Frontend lacks Docker configuration (only backend containerized)
8. No automated deployment workflows
9. No staging/production environment separation in CI/CD

---

## 7. Observability & Audit

### 7.1 Logging

**Technology:** Winston 3.17.0

**See Section 2.5.3 for complete logging infrastructure documentation.**

**Current Implementation:**
- Dual logger pattern (console + file)
- Service-based logging with timestamps
- Log file: `logs/app.log`
- Format: `[timestamp] [service] LEVEL: message`

**Gaps:**
- No structured logging (JSON format)
- No log rotation
- No request correlation IDs
- No distributed tracing integration

**Evidence:** `flow_care_api/src/utils/logger.ts`

### 7.2 Metrics & Tracing

**Status:** ❌ NOT IMPLEMENTED

**Current State:**
- No application performance monitoring (APM) detected
- No metrics collection library found (Prometheus, StatsD)
- No tracing framework detected (OpenTelemetry, Jaeger)
- No health check endpoints identified

**Evidence:**
- Package.json analysis: No APM/metrics dependencies
- No `/health` or `/metrics` routes found in route files
- grep search for health/metrics endpoints: `flow_care_api/src/routes/` (no matches)

**Missing Observability Tools:**
- ❌ No Prometheus client library
- ❌ No StatsD client
- ❌ No OpenTelemetry instrumentation
- ❌ No Jaeger/Zipkin tracing
- ❌ No APM agents (New Relic, Datadog, Elastic APM)
- ❌ No custom metrics collection
- ❌ No performance monitoring

**Missing Metrics Infrastructure:**
1. No health check endpoint (e.g., `GET /api/health` for database/Redis connectivity)
2. No metrics endpoint (e.g., `GET /api/metrics` in Prometheus format)
3. No request duration tracking
4. No database query performance monitoring
5. No distributed tracing with correlation IDs

### 7.3 Audit Trail

**Status:** ⚠️ PARTIAL IMPLEMENTATION

**Current Audit Mechanisms:**

**1. User Activity Tracking (User Entity):**
- `last_login` (timestamp) - Tracks user's last successful login
- `login_attempts` (integer) - Counts failed login attempts
- `blocked_at` (timestamp) - Records when user was blocked

**Evidence:** `flow_care_api/src/models/User.ts:36,38,39`

**2. Entity Timestamps:**
- **All entities include:**
  - `created_at` (automatic via `@CreateDateColumn()`)
  - `updated_at` (automatic via `@UpdateDateColumn()`)
- **Patient entity includes:**
  - `deleted_at` (soft delete support via `@DeleteDateColumn()`)

**Evidence:** TypeORM entities in `flow_care_api/src/models/`

**3. Application Logging:**
- Winston logger captures operational events
- Login events logged in auth routes
- Service-level operations logged

**Gaps in Audit Trail:**
- ❌ No "who modified what when" tracking for data changes
- ❌ No change history/versioning for entities
- ❌ No audit log table for compliance
- ❌ No IP address logging for security events
- ❌ No user action audit (beyond login tracking)
- ❌ No GDPR-compliant audit trail for data access

**Missing Audit Components:**
1. No audit log entity (would track: user_id, action, entity_type, entity_id, changes_json, ip_address, timestamp)
2. No middleware to automatically log data modifications
3. No read audit for sensitive data access (patient records)
4. No request metadata capture (IP, user-agent, request ID)

### 7.4 Security Mechanisms

**Status:** ⚠️ PARTIALLY IMPLEMENTED

**Current Security Implementations:**

#### Authentication & Authorization

**1. JWT Token Management:**
- **Library:** jsonwebtoken 9.0.2
- **Configuration:** `flow_care_api/src/config/jwt.ts`
  - Access Token TTL: 1 hour
  - Refresh Token TTL: 3 days (259,200 seconds)
  - Secret key: From `JWT_SECRET` environment variable

**2. Authentication Middleware:**
- **File:** `flow_care_api/src/middlewares/authMiddleware.ts`
- **Pattern:** Cookie-based JWT authentication
- **Token Storage:** httpOnly cookies (prevents XSS access)
- **Token Validation:**
  - Reads token from `req.cookies.token`
  - Verifies signature using JWT_SECRET
  - Handles token expiration (401 error)
  - Attaches decoded user payload to `req.user`

**3. Password Security:**
- **Library:** bcrypt 5.1.1
- **Usage:** Password hashing (salt + hash)
- **Evidence:** `flow_care_api/package.json:33`

**4. Session Management:**
- **Library:** express-session 1.18.1
- **Storage:** cookie-parser 1.4.7
- **Token Types:**
  - Access Token (1h expiry, httpOnly, sameSite: strict, secure in production)
  - Refresh Token (3d expiry, httpOnly, sameSite: strict, secure in production)
- **Token Blacklist:** In-memory Map (AuthTokenService) - ⚠️ should use Redis
- **Evidence:** `flow_care_api/src/routes/auth.route.ts:166-199` (cookie configuration)

**5. OAuth 2.0 Integration:**
- **Provider:** Google OAuth 2.0
- **Library:** passport-google-oauth20 2.0.0
- **Strategy:** Passport.js GoogleStrategy
- **Configuration:** `flow_care_api/src/config/passport.ts`
- **Environment Variables:** GOOGLE_CLIENT_ID, GOOGLE_CLIENT_SECRET, GOOGLE_CALLBACK_URL

#### HTTP Security Headers

**1. Helmet.js:**
- **Library:** helmet 8.1.0
- **Purpose:** Sets secure HTTP headers
- **Headers Configured:**
  - Content-Security-Policy
  - X-DNS-Prefetch-Control
  - X-Frame-Options
  - X-Content-Type-Options
  - Strict-Transport-Security (HSTS)
  - X-XSS-Protection
- **Evidence:** `flow_care_api/package.json:40`

**2. CORS Configuration:**
- **Library:** cors 2.8.5
- **Allowed Origins:**
  - http://localhost:3000 (development)
  - https://flow-care-navy.vercel.app (production)
- **Credentials:** Enabled (allows cookies)
- **Configuration Location:** `flow_care_api/src/index.ts:18-23`

#### Input Validation & Sanitization

**1. Request Validation:**
- **Library:** Joi 17.13.3
- **Middleware:** `validateBody` middleware
- **Validated Inputs:**
  - Hospital creation/update (hospitalSchema)
  - Patient creation (patientSchema)
  - Queue operations (queueSchema, queueEntrySchema)
  - Query parameters (hospitalFilterSchema)
- **Evidence:** `flow_care_api/src/schemas/` directory

**Security Gaps:**

❌ **Missing Security Mechanisms:**
1. **Rate Limiting:** No rate limiting middleware detected (express-rate-limit, rate-limiter-flexible)
2. **SQL Injection Protection:** Relying on TypeORM ORM only (no explicit sanitization layer)
3. **XSS Protection:** No explicit XSS sanitization library (DOMPurify, xss)
4. **CSRF Protection:** No CSRF token implementation (csurf)
5. **Request Size Limits:** No body-parser size limits configured
6. **IP Whitelisting:** No IP-based access control
7. **Two-Factor Authentication (2FA):** Not implemented
8. **API Key Management:** No API key authentication for external integrations
9. **Security Auditing:** No automated security scanning (npm audit in CI/CD)
10. **Secrets Management:** Environment variables not encrypted (no Vault, AWS Secrets Manager)

⚠️ **Security Risks:**
1. **Token Storage:** JWT blacklist uses in-memory Map (lost on restart, not shared across instances)
2. **Session Persistence:** Refresh tokens lost on server restart
3. **HTTPS Enforcement:** No redirect from HTTP to HTTPS detected
4. **Environment Files:** .env files may contain secrets (should not be committed)
5. **Error Exposure:** Development mode may leak stack traces

**Evidence Files:**
- JWT Configuration: `flow_care_api/src/config/jwt.ts`
- Auth Middleware: `flow_care_api/src/middlewares/authMiddleware.ts`
- Passport Config: `flow_care_api/src/config/passport.ts`
- Auth Routes: `flow_care_api/src/routes/auth.route.ts`
- Validation Schemas: `flow_care_api/src/schemas/`
- CORS Config: `flow_care_api/src/index.ts`
- Package.json: `flow_care_api/package.json`

### 7.5 Frontend Observability

**Status:** ⚠️ MINIMAL IMPLEMENTATION

**Current State:**

**Console Logging:**
- Frontend uses `console.log`, `console.error` for debugging
- No structured logging library detected
- **Evidence:** grep search found console statements in 20+ component files

**Sample Locations:**
- `flowcare_app/app/hooks/useChat.ts` - Chat error logging
- `flowcare_app/app/hooks/useAudioRecorder.ts` - Audio recording errors
- `flowcare_app/app/components/login-form.tsx` - Authentication errors
- `flowcare_app/app/components/hospital-search.tsx` - API errors
- `flowcare_app/app/components/queue-management.tsx` - Queue operation errors

**Missing Frontend Observability:**
- ❌ No error tracking service (Sentry, Rollbar, Bugsnag)
- ❌ No analytics platform (Google Analytics, Mixpanel, Amplitude)
- ❌ No performance monitoring (Web Vitals, Lighthouse CI)
- ❌ No user session recording (LogRocket, FullStory)
- ❌ No real-time error alerts
- ❌ No custom event tracking
- ❌ No client-side log aggregation

**Missing Frontend Observability:**
1. No error tracking service (e.g., Sentry) for error tracking and performance monitoring
2. No analytics tracking (e.g., Google Analytics, Mixpanel) for user behavior
3. No Web Vitals monitoring (LCP, FID, CLS)
4. No custom event tracking for critical user actions
5. No error boundary components with error reporting
6. No request/response logging for API calls

**Evidence:**
- grep search: `flowcare_app/app/` for console.log/console.error (20+ files)
- No observability libraries in `flowcare_app/package.json`

---

## 8. Extension Points & Hotspots

### 8.1 Backend Extension Points

This section identifies architectural extension points that allow the system to be extended without modifying core logic.

#### 8.1.1 Middleware Chain (Express)

**Location:** `flow_care_api/src/index.ts`

**Purpose:** HTTP request/response processing pipeline

**Current Middleware Stack (in order):**
1. **CORS** (`cors`) - Cross-origin request handling
2. **Body Parser** (`express.json()`) - JSON request body parsing
3. **Cookie Parser** (`cookie-parser`) - Cookie extraction

**Extension Pattern:**
```typescript
app.use(middlewareFunction)
```

**Evidence:** `flow_care_api/src/index.ts:16-18`

**Common Extension Use Cases:**
- Add rate limiting middleware
- Add request logging/tracing
- Add request ID generation
- Add compression middleware
- Add security headers (Helmet already installed but not visible in index.ts)

---

#### 8.1.2 Route Registration System

**Location:** `flow_care_api/src/index.ts`

**Purpose:** API endpoint registration and routing

**Current Route Mounting Points:**
```typescript
app.use("/api/auth/", authRoute)           // Authentication routes
app.use("/api/verify/", verifyRoute)       // Verification routes
app.use("/api/hospitals/", hospitalRoute)  // Hospital CRUD
app.use("/api/hospitals/:hospitalId/queues/", queueRoute)     // Nested queue routes
app.use("/api/hospitals/:hospitalId/patients/", patientRoute) // Nested patient routes
```

**Extension Pattern:** Express Router registration
- Create new router in `src/routes/`
- Export router instance
- Mount with `app.use(path, router)`

**Evidence:** `flow_care_api/src/index.ts:20-25`

**Nested Resource Pattern:**
Routes use RESTful nesting: `/api/hospitals/:hospitalId/queues/` demonstrates a pattern for scoping resources to parent entities.

---

#### 8.1.3 Validation Schema Registry

**Location:** `flow_care_api/src/schemas/`

**Purpose:** Request validation using Joi schemas

**Identified Schemas:**
- `hospitalSchema` - Hospital creation/update validation
- `hospitalFilterSchema` - Query parameter validation
- `patientSchema` - Patient data validation
- `queueSchema` - Queue creation validation
- `queueEntrySchema` - Queue entry validation

**Extension Pattern:**
1. Define Joi schema in `src/schemas/<domain>.schema.ts`
2. Use `validateBody(schema)` middleware in routes
3. Middleware validates `req.body` and sanitizes input

**Middleware Implementation:** `src/middlewares/validateBody.ts`

**Example Usage:**
```typescript
router.post("/create", validateBody(hospitalSchema), async (req, res) => {
  // req.body is validated and sanitized
})
```

**Evidence:**
- Middleware: `flow_care_api/src/middlewares/validateBody.ts:17-38`
- Schemas: `flow_care_api/src/schemas/` directory (4 schema files)

---

#### 8.1.4 Passport.js Strategy Registry

**Location:** `flow_care_api/src/config/passport.ts`

**Purpose:** Authentication strategy extensibility

**Current Strategies:**
- `GoogleStrategy` (passport-google-oauth20) - OAuth 2.0 authentication

**Extension Pattern:**
```typescript
passport.use(new Strategy({ config }, verifyCallback))
```

**Strategy Configuration:**
- Client ID/Secret from environment variables
- Callback URL configuration
- User verification via `UserService.findOrCreateGoogleUser()`

**Evidence:** `flow_care_api/src/config/passport.ts:5-22`

**Potential Extensions:**
- Add Facebook OAuth strategy
- Add GitHub OAuth strategy
- Add local passport-local strategy (username/password)
- Add JWT strategy for token-based auth

---

#### 8.1.5 TypeORM Entity/Repository System

**Location:** `flow_care_api/src/models/`

**Purpose:** Database entity registration and ORM mapping

**Registered Entities:**
```typescript
entities: [User, Hospital, Queue, QueueEntry, Patient, HospitalCounters]
```

**Extension Mechanisms:**

**1. Entity Decorators:**
- `@Entity({ schema, name })` - Table definition
- `@Column(type, options)` - Column mapping
- `@OneToMany`, `@ManyToOne` - Relationship mapping
- `@BeforeInsert`, `@AfterLoad` - Lifecycle hooks (not currently used)

**2. Repository Pattern:**
Services access data via:
```typescript
const repository = AppDataSource.getRepository(EntityClass)
```

**Extension Points:**
- Add new entities by creating model classes and registering in `database.ts`
- Add lifecycle hooks with `@BeforeInsert`, `@AfterUpdate`, etc.
- Extend with custom repository classes

**Evidence:**
- Database config: `flow_care_api/src/config/database.ts:10-21`
- Entity models: `flow_care_api/src/models/` (6 entity files)

---

#### 8.1.6 Service Layer Architecture

**Location:** `flow_care_api/src/services/`

**Purpose:** Business logic encapsulation (not a registry, but a hotspot)

**Service Catalog:**
| Service | Responsibility | Used By |
|---------|---------------|---------|
| `AuthService` | Login logic | auth.route.ts |
| `AuthTokenService` | JWT token management | AuthService, auth.route.ts |
| `UserService` | User CRUD operations | auth.route.ts, passport.ts |
| `HospitalService` | Hospital management | hospital.route.ts |
| `PatientService` | Patient management | patient.route.ts |
| `QueueService` | Queue operations | queue.route.ts |
| `VerificationService` | Email verification | verify.route.ts, UserService |
| `MailService` | Email sending | VerificationService |

**Extension Pattern:**
- Services are standalone TypeScript modules
- Exported as default or named exports
- No formal dependency injection container (manual imports)
- Services call other services directly (tight coupling)

**Evidence:** `flow_care_api/src/services/` directory (7 service files)

---

### 8.2 Frontend Extension Points

#### 8.2.1 Next.js App Router Structure

**Location:** `flowcare_app/app/`

**Purpose:** File-system based routing with layouts

**Extension Pattern:**
- Add `page.tsx` for new routes
- Add `layout.tsx` for nested layouts
- Add `loading.tsx` for loading states
- Add `error.tsx` for error boundaries

**Current Route Structure:**
```
app/
├── layout.tsx          # Root layout (global)
├── page.tsx            # Homepage (login)
└── dashboard/
    ├── layout.tsx      # Dashboard layout
    ├── page.tsx        # Dashboard home
    ├── admin/
    ├── appointments/
    ├── forecast/
    ├── hospitals/
    ├── inventory/
    ├── queue/
    ├── subscriptions/
    ├── telemedicine/
    ├── users/
    └── wearables/
```

**Evidence:** Directory structure from `flowcare_app/app/`

---

#### 8.2.2 Theme Provider (Context API)

**Location:** `flowcare_app/app/components/theme-provider.tsx`

**Purpose:** Global theme state management (dark/light mode)

**Implementation:** Wrapper around `next-themes` library

**Extension Pattern:**
```typescript
export function ThemeProvider({ children, ...props }: ThemeProviderProps) {
  return <NextThemesProvider {...props}>{children}</NextThemesProvider>
}
```

**Usage:** Wraps entire app in `app/layout.tsx`

**Evidence:** `flowcare_app/app/components/theme-provider.tsx:9-11`

**Potential Extensions:**
- Add custom theme colors
- Add theme persistence
- Add system preference detection

---

#### 8.2.3 Custom React Hooks Registry

**Location:** `flowcare_app/app/hooks/`

**Purpose:** Reusable stateful logic extraction

**Identified Hooks:**
| Hook | File | Purpose |
|------|------|---------|
| `useChat` | `useChat.ts` | Chat conversation state for appointment scheduling |
| `useAudioRecorder` | `useAudioRecorder.ts` | Audio recording functionality |
| `useFilters` | `useFilters.ts` | Filter state management |

**Extension Pattern:**
- Create `use<Name>.ts` file in `hooks/` directory
- Export hook function
- Import and use in components

**Evidence:** `flowcare_app/app/hooks/` directory (3 hook files)

**`useChat` Hook Details:**
- Manages multi-step conversation flow
- Specialty-based question registry (`questionsBySpecialty`)
- Integration with `useAudioRecorder` hook
- Contact form state management
- Notification scheduling

**Evidence:** `flowcare_app/app/hooks/useChat.ts:54-271`

**Extension Point:** `questionsBySpecialty` registry allows adding new specialties with custom question flows.

---

#### 8.2.4 Shadcn/UI Component Library

**Location:** `flowcare_app/app/components/ui/`

**Purpose:** Reusable UI primitives based on Radix UI

**Component Count:** 40+ components

**Sample Components:**
- Structural: `card`, `dialog`, `drawer`, `sheet`, `tabs`, `accordion`
- Forms: `button`, `input`, `textarea`, `checkbox`, `radio-group`, `select`, `form`
- Feedback: `alert`, `alert-dialog`, `toast`, `sonner`, `tooltip`
- Navigation: `dropdown-menu`, `context-menu`, `menubar`, `navigation-menu`
- Data: `table`, `pagination`, `separator`, `badge`

**Extension Pattern:**
- Components are self-contained modules
- Styled with Tailwind CSS + Class Variance Authority
- Use `cn()` utility for className merging

**Utility Function:** `flowcare_app/app/lib/utils.ts`
```typescript
export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}
```

**Evidence:**
- Component directory: `flowcare_app/app/components/ui/` (40+ files)
- Utility: `flowcare_app/app/lib/utils.ts:4-6`

---

### 8.3 System Hotspots (High-Coupling & Critical Modules)

This section identifies modules that are heavily depended upon or represent architectural bottlenecks.

#### 8.3.1 Backend Hotspots

**1. Express App Instance (`flow_care_api/src/index.ts`)**
- **Coupling Level:** 🔴 CRITICAL
- **Dependencies:** All route modules, middleware chain, database connection
- **Risk:** Any change affects entire application startup
- **Evidence:** `flow_care_api/src/index.ts:13-41`

**2. TypeORM AppDataSource (`flow_care_api/src/config/database.ts`)**
- **Coupling Level:** 🔴 CRITICAL
- **Dependencies:** All services that access database (7+ services)
- **Risk:** Database connection issues cascade to entire application
- **Evidence:** `flow_care_api/src/config/database.ts` (imported by all services)

**3. AuthTokenService (`flow_care_api/src/services/AuthTokenService.ts`)**
- **Coupling Level:** 🟡 HIGH
- **Used By:** AuthService, auth routes (login, logout, refresh endpoints)
- **Responsibilities:**
  - JWT token generation/validation
  - Refresh token storage (in-memory Map - ⚠️ should be Redis)
  - Token blacklist management
- **Risk:** Authentication breaks if this service fails
- **Evidence:** Imported by `AuthService.ts` and `auth.route.ts`

**4. Hospital Entity (`flow_care_api/src/models/Hospital.ts`)**
- **Coupling Level:** 🟡 HIGH
- **Relationships:**
  - OneToMany with `User`, `Queue`, `QueueEntry`, `Patient`, `HospitalCounters`
- **Risk:** Changes to Hospital schema affect 5+ other entities
- **Evidence:** `flow_care_api/src/models/Hospital.ts` (relationship decorators)

**5. Validation Middleware (`flow_care_api/src/middlewares/validateBody.ts`)**
- **Coupling Level:** 🟢 MODERATE
- **Used By:** Most route handlers (hospital, patient, queue routes)
- **Risk:** Changes affect all validated endpoints
- **Evidence:** `flow_care_api/src/middlewares/validateBody.ts` (imported by route files)

---

#### 8.3.2 Frontend Hotspots

**1. Root Layout (`flowcare_app/app/layout.tsx`)**
- **Coupling Level:** 🔴 CRITICAL
- **Dependencies:** ThemeProvider, global styles, font configuration
- **Risk:** Wraps entire application; changes affect all pages
- **Scope:** All routes inherit this layout

**2. Dashboard Layout (`flowcare_app/app/dashboard/layout.tsx`)**
- **Coupling Level:** 🟡 HIGH
- **Scope:** All dashboard routes (10+ feature modules)
- **Risk:** Navigation/sidebar changes affect entire authenticated area

**3. Shadcn/UI Components (`flowcare_app/app/components/ui/`)**
- **Coupling Level:** 🟡 HIGH
- **Usage:** Used across 100+ page/component files
- **Risk:** Breaking changes to base components (button, card, dialog) cascade widely
- **Evidence:** 40+ component files

**4. `cn()` Utility (`flowcare_app/app/lib/utils.ts`)**
- **Coupling Level:** 🟡 HIGH
- **Usage:** Nearly every component uses this for className merging
- **Risk:** Changes affect styling across entire application
- **Evidence:** `flowcare_app/app/lib/utils.ts:4-6`

**5. useChat Hook (`flowcare_app/app/hooks/useChat.ts`)**
- **Coupling Level:** 🟢 MODERATE
- **Usage:** Appointment scheduling flow
- **Dependencies:** `useAudioRecorder` hook, specialty-based question registry
- **Risk:** Changes to conversation flow affect scheduling UX
- **Evidence:** `flowcare_app/app/hooks/useChat.ts:54-271`

---

#### 8.3.3 Cross-Cutting Hotspots

**1. TypeORM Decorators (Backend)**
- **Pattern:** Used across all 6 entity models
- **Coupling:** Changes to decorator configuration affect all entities
- **Examples:** `@Entity`, `@Column`, `@OneToMany`, `@ManyToOne`
- **Evidence:** All files in `flow_care_api/src/models/`

**2. Winston Logger (Backend)**
- **Usage:** Logging throughout services and routes
- **Coupling:** Moderate (used in 6+ files)
- **Risk:** Logger configuration changes affect observability
- **Evidence:** `flow_care_api/src/utils/logger.ts` (imported by index.ts, services)

**3. React Hook Form + Zod (Frontend)**
- **Usage:** Form handling across dashboard modules
- **Coupling:** High (form-heavy application)
- **Risk:** Version upgrades require coordinated changes
- **Evidence:** Listed in `flowcare_app/package.json` dependencies

---

## 9. Gaps & Technical Debt

### 9.1 UNKNOWNs and Open Questions

This section consolidates all unknown items, gaps, and questions discovered during the system state documentation process. Each entry includes:
- **What is unknown:** The specific missing information
- **Why it is unknown:** The reason we don't have this information
- **How to discover:** Actionable steps to obtain the information

---

#### 9.1.1 Frontend API Client Implementation

**What is unknown:**
- The API client library/pattern used by the frontend to communicate with the backend
- Whether it uses native `fetch()`, Axios, or Server Actions
- API error handling patterns
- Authentication token passing mechanism

**Why it is unknown:**
- No explicit API client configuration file found (e.g., `lib/api.ts`, `axios.config.ts`)
- `package.json` does not list `axios` or other HTTP client libraries
- Need to inspect actual component code to determine the pattern

**How to discover:**
```bash
# Search for fetch() calls in frontend components
grep -r "fetch(" flowcare_app/app --include="*.tsx" --include="*.ts" | head -20

# Search for axios imports
grep -r "import.*axios" flowcare_app/app

# Search for Server Actions (Next.js 13+)
grep -r "'use server'" flowcare_app/app

# Check API utility files
find flowcare_app/app/lib -name "*api*" -o -name "*client*" -o -name "*fetch*"
```

**Evidence Reference:** Marked as "UNKNOWN" in Section 1.1 (line 24) and Section 3.3 (API Integration)

---

#### 9.1.2 Redis Configuration Status

**What is unknown:**
- Whether Redis is actually running and connected in development/production
- Redis connection parameters (host, port, password, database index)
- Redis persistence configuration (RDB, AOF)
- Failover and clustering setup

**Why it is unknown:**
- Redis client initialization code is marked with TODO comment
- Currently using in-memory `Map` fallback
- No `redis.ts` config file found in `src/config/`
- Environment variables for Redis not identified

**How to discover:**
```bash
# Search for Redis client initialization
grep -r "createClient\|redis.createClient" flow_care_api/src

# Check for Redis environment variables
grep -r "REDIS_" flow_care_api

# Check for redis config file
find flow_care_api/src/config -name "*redis*"

# Verify if Redis is in docker-compose
cat flow_care_api/docker-compose.yml | grep -A 10 "redis"
```

**Evidence Reference:** Section 1.4.2 (line 443), Section 2.5.2 (line 1061)

---

#### 9.1.3 Production Database Configuration

**What is unknown:**
- Production database credentials and connection string
- Database hosting provider (AWS RDS, Azure Database, self-hosted, etc.)
- Connection pooling configuration (min/max connections)
- Backup and disaster recovery strategy
- Database migration strategy (TypeORM synchronize: true is a production risk)

**Why it is unknown:**
- `.env.production` file is not committed to repository (security best practice)
- No infrastructure-as-code files (Terraform, CloudFormation) found
- Migration system not implemented (`migrations: []` in database.ts)

**How to discover:**
```bash
# Check for environment example files
cat flow_care_api/.env.example 2>/dev/null || echo "No .env.example found"

# Check for migration files
find flow_care_api/src -type d -name "migrations"

# Search for synchronize configuration warnings
grep -r "synchronize" flow_care_api/src/config

# Check database deployment documentation
find . -name "DEPLOY.md" -o -name "INFRASTRUCTURE.md" -o -name "DATABASE.md"
```

**Evidence Reference:** Section 2.5.1 (line 1045 - synchronize: true warning)

---

#### 9.1.4 Email Service Provider Configuration

**What is unknown:**
- Which SMTP provider is being used (SendGrid, Mailgun, AWS SES, Gmail, etc.)
- Email delivery rate and bounce handling
- Email template rendering engine (if any beyond inline HTML)
- Transactional email types beyond verification (password reset templates exist?)

**Why it is unknown:**
- SMTP configuration uses generic environment variables
- No provider-specific SDK found (SendGrid SDK, Mailgun SDK)
- Only one email template identified (`sendVerifyEmail`)

**How to discover:**
```bash
# Check for email provider SDKs
grep -E "sendgrid|mailgun|ses|postmark" flow_care_api/package.json

# Find all email templates
grep -r "sendEmail\|MailService" flow_care_api/src --include="*.ts" | grep -v node_modules

# Check MailService implementation for template methods
cat flow_care_api/src/services/MailService.ts

# Check for email template files
find flow_care_api -type f -name "*.html" -o -name "*.hbs" -o -name "*.ejs"
```

**Evidence Reference:** Section 1.4.4 (line 500)

---

#### 9.1.5 Frontend Deployment Details

**What is unknown:**
- Full deployment URL and hosting configuration
- Environment variables used in production frontend
- Build optimization settings (ISR, SSG, SSR strategy)
- CDN configuration for static assets
- Frontend repository link (if separate from monorepo)

**Why it is unknown:**
- Only indirect evidence via CORS configuration (flow-care-navy.vercel.app)
- No Vercel configuration file (`vercel.json`) found
- No deployment documentation files

**How to discover:**
```bash
# Check for Vercel configuration
cat flowcare_app/vercel.json 2>/dev/null || echo "No vercel.json found"

# Check for Next.js config deployment settings
cat flowcare_app/next.config.js 2>/dev/null || cat flowcare_app/next.config.mjs

# Check for environment variable examples
cat flowcare_app/.env.example 2>/dev/null || cat flowcare_app/.env.local.example 2>/dev/null

# Check for deployment scripts
grep "deploy" flowcare_app/package.json
```

**Evidence Reference:** Section 1.4.5 (line 560)

---

#### 9.1.6 Authentication Middleware Implementation

**What is unknown:**
- Complete implementation of the authentication middleware
- How it handles token expiration and refresh
- Role-based access control (RBAC) implementation
- Protected route enforcement mechanism on frontend

**Why it is unknown:**
- Middleware file referenced but not fully examined
- No frontend middleware/guard implementation found
- Role validation logic not documented

**How to discover:**
```bash
# Read the auth middleware implementation
cat flow_care_api/src/middlewares/authMiddleware.ts

# Search for role-based guards
grep -r "role\|permission\|authorize" flow_care_api/src/middlewares

# Check frontend auth guards
grep -r "middleware\|auth.*guard" flowcare_app/app --include="*.ts" --include="*.tsx"

# Check for protected route wrappers
find flowcare_app/app -name "*protected*" -o -name "*private*"
```

**Evidence Reference:** Section 4.1, 4.2 (marked as TBD)

---

#### 9.1.7 Backend API Endpoint Catalog

**What is unknown:**
- Complete list of all API endpoints with HTTP methods
- Request/response schemas for each endpoint
- Authentication requirements per endpoint
- Rate limiting and pagination details

**Why it is unknown:**
- Section 2.2 "API Catalog" marked as TBD
- Routes are registered but not fully documented
- Need to inspect each route file individually

**How to discover:**
```bash
# List all route files
find flow_care_api/src/routes -name "*.route.ts"

# Extract route definitions from each file
for file in flow_care_api/src/routes/*.route.ts; do
  echo "=== $file ==="
  grep -E "router\.(get|post|put|patch|delete)" "$file"
done

# Check for API documentation (Swagger/OpenAPI)
find flow_care_api -name "swagger.json" -o -name "openapi.yaml"

# Generate API documentation automatically (if tools installed)
npx express-list-routes flow_care_api/src/index.ts 2>/dev/null || echo "Route listing tool not available"
```

**Evidence Reference:** Section 2.2 "API Catalog" (line 992, marked as TBD)

---

#### 9.1.8 Frontend Component Inventory Details

**What is unknown:**
- Complete list of all frontend components with usage patterns
- Component dependency graph
- Which components are Shadcn/UI vs custom business components
- Component props interfaces and API surface

**Why it is unknown:**
- Section 3.2 "Components Inventory" marked as TBD
- 40+ UI components listed but not detailed
- Business components not cataloged

**How to discover:**
```bash
# List all UI components with line counts
find flowcare_app/app/components/ui -name "*.tsx" -exec wc -l {} + | sort -n

# List all business/custom components
find flowcare_app/app/components -name "*.tsx" | grep -v "/ui/"

# Find component usage across the app
for comp in flowcare_app/app/components/*.tsx; do
  name=$(basename "$comp" .tsx)
  echo "=== $name ==="
  grep -r "import.*$name" flowcare_app/app --include="*.tsx" | wc -l
done

# Check for component documentation
find flowcare_app/app/components -name "README.md" -o -name "*.stories.tsx"
```

**Evidence Reference:** Section 3.2 (line 1251, marked as TBD)

---

#### 9.1.9 Frontend Sitemap and Route Details

**What is unknown:**
- Authentication requirements for each route
- Page component implementations and props
- Loading states and error handling per route
- Data fetching patterns (Server Components vs Client Components)

**Why it is unknown:**
- Section 3.1 "Sitemap" marked as TBD
- Route structure known but page details not documented
- Need to inspect each page.tsx and layout.tsx file

**How to discover:**
```bash
# Find all page.tsx files and their routes
find flowcare_app/app -name "page.tsx" | sed 's|flowcare_app/app||' | sed 's|/page.tsx||'

# Check for middleware.ts (Next.js auth middleware)
cat flowcare_app/middleware.ts 2>/dev/null || echo "No middleware.ts found"

# Find loading and error states
find flowcare_app/app -name "loading.tsx" -o -name "error.tsx"

# Check for route groups and intercepting routes
find flowcare_app/app -type d -name "(*)" -o -name "@*"

# Identify Server vs Client Components
grep -r "'use client'" flowcare_app/app --include="*.tsx" | wc -l
grep -r "'use server'" flowcare_app/app --include="*.tsx" | wc -l
```

**Evidence Reference:** Section 3.1 (line 1242, marked as TBD)

---

#### 9.1.10 Domain Module Boundaries

**What is unknown:**
- Clear domain module definitions and responsibilities
- Module dependencies and interaction patterns
- Whether modules are isolated or tightly coupled
- Shared kernel vs bounded contexts (DDD patterns)

**Why it is unknown:**
- Section 2.3 "Modules" marked as TBD
- Domain modules identified (Auth, Hospital, Patient, Queue) but boundaries not defined
- No domain layer separation detected (all services in same directory)

**How to discover:**
```bash
# Analyze service dependencies
for service in flow_care_api/src/services/*.ts; do
  echo "=== $(basename $service) ==="
  grep "import.*Service" "$service"
done

# Check for domain-driven design structure
find flow_care_api/src -type d -name "domain" -o -name "domains"

# Identify cross-cutting concerns
grep -r "import.*Service" flow_care_api/src/services | grep -v "from '\./'"

# Check for module exports (index.ts files)
find flow_care_api/src -name "index.ts"
```

**Evidence Reference:** Section 2.3 (line 998, marked as TBD)

---

#### 9.1.11 CDN Configuration

**What is unknown:**
- Whether a CDN is configured for static assets
- CDN provider (CloudFront, Cloudflare, Vercel Edge Network, etc.)
- Cache invalidation strategy
- Asset optimization settings (image optimization, compression)

**Why it is unknown:**
- No explicit CDN configuration found
- Vercel deployment may include automatic edge network
- No Next.js Image Optimization configuration documented

**How to discover:**
```bash
# Check Next.js config for image domains
cat flowcare_app/next.config.mjs | grep -A 10 "images"

# Check for CDN environment variables
grep -r "CDN_URL\|ASSET_URL" flowcare_app

# Check Vercel deployment configuration
cat flowcare_app/vercel.json 2>/dev/null

# Check for static asset hosting configuration
grep -r "publicRuntimeConfig\|assetPrefix" flowcare_app
```

**Evidence Reference:** Section 1.4.7 (line 630 - marked as UNKNOWN)

---

#### 9.1.12 Payment Integration Status

**What is unknown:**
- Whether payment functionality is planned or implemented
- Payment gateway selection (Stripe, PayPal, PagSeguro, etc.)
- Subscription billing logic (if "subscriptions" module is functional)
- Payment webhook handling

**Why it is unknown:**
- Frontend has `dashboard/subscriptions/` module but no backend integration found
- No payment SDK detected in dependencies
- No payment-related routes or services found

**How to discover:**
```bash
# Search for payment provider SDKs
grep -E "stripe|paypal|pagseguro|mercadopago" flow_care_api/package.json

# Check for payment routes
find flow_care_api/src/routes -name "*payment*" -o -name "*subscription*" -o -name "*billing*"

# Check frontend subscription module
ls -la flowcare_app/app/dashboard/subscriptions/

# Search for webhook handlers
grep -r "webhook" flow_care_api/src
```

**Evidence Reference:** Section 1.4.7 (line 609 - marked as "None detected")

---

#### 9.1.13 WhatsApp Integration Status

**What is unknown:**
- Whether WhatsApp integration is active or planned
- WhatsApp Business API vs unofficial library
- Message templates and notification flow
- Webhook configuration for incoming messages

**Why it is unknown:**
- `Hospital.whatsapp` field exists but no integration found
- No Twilio, Vonage, or WhatsApp SDK detected
- No messaging service implementation found

**How to discover:**
```bash
# Search for WhatsApp/SMS SDKs
grep -E "twilio|vonage|whatsapp" flow_care_api/package.json

# Check for messaging services
find flow_care_api/src/services -name "*message*" -o -name "*sms*" -o -name "*whatsapp*"

# Search for WhatsApp-related code
grep -r "whatsapp" flow_care_api/src --ignore-case | grep -v "models/Hospital"

# Check for webhook routes
grep -r "webhook" flow_care_api/src/routes
```

**Evidence Reference:** Section 1.4.7 (line 613 - marked as "None detected")

---

#### 9.1.14 Error Tracking and Monitoring

**What is unknown:**
- Whether Sentry or other error tracking is configured
- Error reporting strategy for production
- Alert notification channels (Slack, email, PagerDuty)
- Error rate thresholds and SLO/SLA definitions

**Why it is unknown:**
- No Sentry SDK or similar tools found in dependencies
- No error tracking service configuration files
- Frontend uses console.error (not production-ready)

**How to discover:**
```bash
# Search for error tracking SDKs
grep -E "sentry|rollbar|bugsnag|airbrake" flowcare_app/package.json flow_care_api/package.json

# Check for Sentry configuration
find . -name "sentry.*.config.js" -o -name ".sentryclirc"

# Check for custom error reporting utilities
find flow_care_api/src -name "*error*reporter*" -o -name "*monitoring*"

# Search for error boundary implementations
grep -r "ErrorBoundary" flowcare_app/app
```

**Evidence Reference:** Section 1.4.7 (line 627), Section 7.5 (line 1869)

---

#### 9.1.15 Security Audit and Penetration Testing

**What is unknown:**
- Whether security audits have been conducted
- Known vulnerabilities and remediation status
- Penetration testing results
- OWASP Top 10 compliance status

**Why it is unknown:**
- No security audit reports found in repository
- No vulnerability scanning automation detected
- Security mechanisms documented but not validated

**How to discover:**
```bash
# Run npm audit for known vulnerabilities
cd flow_care_api && npm audit
cd ../flowcare_app && npm audit

# Check for security configuration files
find . -name ".snyk" -o -name "security.md"

# Check for Dependabot configuration
cat .github/dependabot.yml 2>/dev/null

# Search for OWASP compliance documentation
find . -name "*security*" -o -name "*owasp*" | grep -E "\.(md|txt|pdf)$"
```

**Evidence Reference:** Section 7.4 (line 1820 - security gaps listed)

---

#### 9.1.16 Performance Benchmarks and SLOs

**What is unknown:**
- API response time benchmarks (p50, p95, p99)
- Database query performance metrics
- Frontend page load times (First Contentful Paint, Time to Interactive)
- Throughput limits (requests per second)
- Service Level Objectives (SLOs) and Service Level Agreements (SLAs)

**Why it is unknown:**
- No performance testing tools detected (k6, Artillery, Lighthouse CI)
- No performance monitoring in place
- No documented performance requirements

**How to discover:**
```bash
# Search for performance testing tools
grep -E "k6|artillery|autocannon|lighthouse" flowcare_app/package.json flow_care_api/package.json

# Check for load testing scripts
find . -name "*load*test*" -o -name "*perf*test*" -o -name "*bench*"

# Check for Web Vitals tracking
grep -r "web-vitals" flowcare_app

# Search for performance documentation
find . -name "PERFORMANCE.md" -o -name "SLA.md" -o -name "SLO.md"
```

**Evidence Reference:** Section 7.2 (line 1669 - no metrics detected)

---

#### 9.1.17 Backup and Disaster Recovery

**What is unknown:**
- Database backup frequency and retention policy
- Backup storage location and encryption
- Disaster recovery plan (RTO/RPO targets)
- Restore testing procedures
- High availability configuration

**Why it is unknown:**
- No backup scripts or configuration found
- No infrastructure documentation
- Docker setup does not include backup volumes

**How to discover:**
```bash
# Check for backup scripts
find . -name "*backup*" | grep -E "\.(sh|js|ts|py)$"

# Check for cron jobs (backup schedules)
find . -name "crontab" -o -name "*.cron"

# Check for backup documentation
find . -name "BACKUP.md" -o -name "DR.md" -o -name "DISASTER_RECOVERY.md"

# Check Docker volumes for persistence
cat flow_care_api/docker-compose.yml | grep -A 5 "volumes:"
```

**Evidence Reference:** Section 2.5.5 (line 1220 - missing volume mounts)

---

#### 9.1.18 Internationalization (i18n) Status

**What is unknown:**
- Whether multi-language support is planned
- Current language (Portuguese appears to be primary)
- Translation infrastructure (i18next, react-intl, etc.)
- Supported locales and translation coverage

**Why it is unknown:**
- Root layout sets language as Portuguese (`<html lang="pt-BR">`)
- No i18n library detected in dependencies
- No translation files found

**How to discover:**
```bash
# Search for i18n libraries
grep -E "i18next|react-intl|next-i18next" flowcare_app/package.json

# Check for translation files
find flowcare_app -name "*.json" | grep -E "locale|lang|translation|i18n"

# Check for locale configuration
grep -r "locale\|lang" flowcare_app/app/layout.tsx

# Search for hardcoded text vs translation keys
grep -r "t('.*')" flowcare_app/app --include="*.tsx"
```

**Evidence Reference:** Section 1.3 Frontend Entry Point (line 256 - lang: pt-BR)

---

### 9.2 TODOs & FIXMEs

#### Backend TODOs

1. **Redis Client Configuration** (`flow_care_api/src/services/AuthTokenService.ts:6`)
   - **TODO:** "Configurar Redis Client"
   - **Impact:** Authentication tokens stored in memory (not persistent, not scalable)
   - **Priority:** 🔴 HIGH (affects horizontal scaling and session persistence)

2. **Ticket Number Auto-generation** (`flow_care_api/src/schemas/queue.schema.ts`)
   - **TODO Comment:** "Generate Ticket-number"
   - **Impact:** Queue entry tickets must be manually provided
   - **Priority:** 🟡 MEDIUM (UX improvement)

3. **Database Synchronize Mode** (`flow_care_api/src/config/database.ts`)
   - **Production Risk:** `synchronize: true` automatically alters schema
   - **Action Required:** Implement TypeORM migrations before production deployment
   - **Priority:** 🔴 CRITICAL (data loss risk in production)

#### Frontend TODOs

No explicit TODO/FIXME comments found in initial scan. Deeper code inspection required.

---

### 9.3 Test Coverage

**Status:** 🔴 **ZERO TEST COVERAGE**

See Section 5 for complete testing gap analysis.

**Summary:**
- ❌ No unit tests (backend or frontend)
- ❌ No integration tests
- ❌ No E2E tests
- ❌ No test infrastructure configured
- ❌ No fixtures or test data

**Priority:** 🔴 CRITICAL - Implement testing before adding new features

## Appendix: Evidence Index

See `SYSTEM_STATE_EVIDENCE_INDEX.md` for detailed file paths and command outputs used to generate this document.
