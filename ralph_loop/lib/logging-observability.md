# Logging and Observability (Flow Care)

## 1. Logging Standard

### 1.1 Winston Logger (Backend)
**REGRA**: Use **Winston** como biblioteca de logging padrão no Backend (`flow_care_api` no servidor).
No Frontend (`flowcare_app`), use `console` apenas em desenvolvimento ou ferramentas de observabilidade (Sentry/Datadog) em produção.

**Exemplo de Configuração (Backend)**:
```typescript
import winston from 'winston';

export const logger = winston.createLogger({
  level: 'info',
  format: winston.format.json(),
  defaultMeta: { service: 'flow-care-api' },
  transports: [
    new winston.transports.Console({
      format: winston.format.simple(),
    }),
    // Adicionar transporte de arquivo ou Datadog em produção
  ],
});
```

---

## 2. Padrão de Nomenclatura

### 2.1 Contexto:Ação
Mantenha o padrão `[Contexto]: [Ação]` nas mensagens para facilitar filtros no Datadog/Sentry.

**Exemplos**:
- `Auth:Login`
- `Appointment:Create`
- `Queue:Enqueue`

---

## 3. Quando Logar

### 3.1 Níveis de Log
- **ERROR**: Erros que afetam o funcionamento (Exceções não tratadas, Falha de conexão DB).
- **WARN**: Situações inesperadas mas recuperáveis (Input inválido, Tentativa de login falha).
- **INFO**: Eventos de negócio significativos (Usuário criado, Agendamento confirmado).
- **DEBUG**: Detalhes técnicos para desenvolvimento (Payloads de entrada, Query SQL bruta).

### 3.2 Estrutura
Sempre passe metadados estruturados como segundo argumento.

```typescript
// ✅ CORRETO
logger.info('Appointment created', { 
  appointmentId: 'ua-123', 
  patientId: 'pat-456', 
  hospitalId: 'hosp-789' 
});

// ❌ ERRADO (String interpolation perde estrutura)
logger.info(`Appointment created: ${id}`);
```

---

## 4. Segurança e Privacidade (HIPAA/LGPD)

### 4.1 PII (Personally Identifiable Information)
**CRÍTICO**: Nunca logue dados sensíveis de pacientes em texto plano.
- **CPF, Nome Completo, Endereço**: Devem ser anonimizados ou omitidos se não forem estritamente necessários para debug.
- **Dados Médicos (CID, Diagnóstico)**: Trate como altamente sensível.

### 4.2 Credenciais
**NUNCA** logue senhas, tokens JWT completos, OTPs ou chaves de API.

---

## 5. Observabilidade no Frontend

Captura de exceções e monitoramento de sessão.

1. **Error Boundaries**: Use componentes de React Error Boundary para capturar crashes de UI.
2. **Monitoramento Real (RUM)**: Em produção, integre com ferramentas de RUM (ex: Vercel Analytics, Sentry) e configure alertas de uso e erros JS.
