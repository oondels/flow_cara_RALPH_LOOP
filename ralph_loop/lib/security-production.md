# Security Standards & Hardening (HealthTech)

Este documento define os padrões de segurança para o **Flow Care**, com foco crítico em dados de saúde (HIPAA/LGPD).

## 1. Proteção de Dados de Saúde (HIPAA/LGPD)

### 1.1 Princípio do Menor Privilégio
- Dados de pacientes só devem ser acessíveis por profissionais de saúde diretamente envolvidos no atendimento.
- Implemente **Role-Based Access Control (RBAC)** estrito (Médico, Enfermeiro, Recepcionista, Admin).

### 1.2 Auditoria (Audit Logging)
**OBRIGATÓRIO**: Toda visualização ou alteração de prontuário deve ser logada.
- Quem acessou?
- Quando?
- Qual registro?
- Motivo (se aplicável).
- Use `logger.info("AUDIT:PatientView", { userId, patientId })` para eventos.

---

## 2. Validação de Dados (Input)

### 2.1 Zod Schemas
Use **Zod** para validar todos os inputs no Backend e Frontend.

```typescript
const UpdatePatientSchema = z.object({
  id: z.string().uuid(),
  name: z.string().min(3),
  cpf: z.string().regex(/^\d{11}$/, 'Invalid CPF'), 
  phone: z.string().optional()
});
```

### 2.2 Sanitização
Previna NoSQL/SQL Injection validando tipos estritamente. O TypeORM e Zod ajudam, mas evite queries concatenadas manualmente (`${userInput}`).

---

## 3. Autenticação e Sessão (Zero Trust)

### 3.1 NextAuth.js
Use NextAuth para gerenciar sessões no frontend.
- Prefira JWT (JWE/JWS) para sessões stateless.
- Configure tempo de expiração curto para sessões em terminais compartilhados (hospitais), use Refresh Tokens.

### 3.2 Senhas
- Nunca armazene senhas em texto plano.
- Use `bcryptjs` ou `argon2` para hash das senhas.
- Implemente força mínima de senha (8 chars, nums, symbols).

---

## 4. Infraestrutura e Segredos

### 4.1 Variáveis de Ambiente
- Nunca commite `.env`.
- Use Secret Managers em produção (Vercel Env Vars, AWS Secrets Manager).

### 4.2 Rate Limiting
Proteja rotas públicas (Login, Register, Reset Password) contra Brute Force.
Use `upstash/ratelimit` ou middlewares de rate limit no Nginx/Express.

### 4.3 Headers de Segurança (Helmet)
Mantenha headers HTTP de segurança no backend (CSP, X-Frame-Options, HSTS).
Use `helmet` no Express.
