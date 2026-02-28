# Naming and Language

## 1. IDIOMA: ENGLISH ONLY

### 1.1 REGRA ABSOLUTA
**TODO O CÓDIGO DEVE SER ESCRITO EM INGLÊS**: variáveis, funções, arquivos, classes, constantes, comentários técnicos.

**Justificativa**: Padrão internacional para manter consistência e facilitar o uso de libs JS/TS.

**Exceções Permitidas**:
- Mensagens de i18n/erro exibidas ao usuário final.
- Termos de domínio governamental (CPF, CNPJ, SUS).

---

## 2. CONVENÇÕES DE CASE (TypeScript/JavaScript/React)

### 2.1 camelCase
**Escopo**: Variáveis do código JS/TS, propriedades de objeto, funções, métodos, argumentos.
- ✅ `userId`, `createAppointment`, `isValid`.
- ✅ `useProfile` (Hooks).
- ✅ `appRouter` (Instância).

### 2.2 PascalCase
**Escopo**: **Classes**, **Interfaces**, **Types**, **Enums**, **Componentes React**.
- ✅ `UserService`, `IAppointmentRepository`, `PatientType`.
- ✅ `ButtonPrimary`, `LoginForm`.

### 2.3 UPPER_SNAKE_CASE
**Escopo**: Constantes Globais (Environment, Config).
- ✅ `API_BASE_URL`, `MAX_FILE_SIZE_BYTES`.
- ✅ `DEFAULT_THEME_COLOR`.

### 2.4 kebab-case ou snake_case (Arquivos/Pastas)
**Escopo**: Nomes de arquivos e diretórios. Siga o padrão do módulo onde estiver.
- Frontend (Next.js): Frequentemente usa `kebab-case` (`user-profile.tsx`) ou `PascalCase` (`UserProfile.tsx`) dependendo da convenção. Se houver dúvida, siga `kebab-case`.
- Backend (Nest/Express): Frequentemente usa `kebab-case` (`user.service.ts`).

---

## 3. NOMENCLATURA SEMÂNTICA

### 3.1 Interfaces (TypeScript)
Evite prefixo `I` a não ser que haja conflito direto com uma Classe de mesmo nome. Prefira sufixos descritivos:
- `CreateUserProps` (Argumentos)
- `UserDTO` (Transferência de Dados)
- `UserRepository` (Interface do Repositório)

### 3.2 Verbos de Ação (Funções)
- `find`: Busca que retorna `T | null`.
- `get`: Busca que retorna `T` ou lança Erro.
- `create`, `save`: Persistência.
- `update`, `patch`: Atualização.
- `delete`, `remove`: Exclusão.
- `on...`: Handler de eventos (`onSubmit`, `onClick`).

---

## 4. COMPONENTES REACT

**Componentes**: Devem ter nomes que descrevem sua função na UI.
- Prefixo de domínio se necessário: `PatientCard`, `AppointmentList`.
- Sufixo de tipo: `...Modal`, `...Button`, `...Form` é útil.

**Hooks**: Prefixo `use` OBRIGATÓRIO (Regra do React).

---

## 5. ORGANIZAÇÃO DE IMPORTS (ESLint)

Agrupe imports:
1. React / Next.js / Libs Externas.
2. Alias Absolute Imports (`@/components`, `@/services`).
3. Relative Imports (`./styles`, `../utils`).
