# GUARDRAILS - Regras de Segurança para Operações de Banco de Dados

---

## 1. Controle de Acesso

### ❌ BLOQUEIOS ABSOLUTOS

- **Nunca** executar `DROP DATABASE`
- **Nunca** executar `DROP SCHEMA`
- **Nunca** executar `TRUNCATE` sem aprovação explícita
- **Não permitir** `DELETE` ou `UPDATE` sem cláusula `WHERE`

### ✅ RESTRIÇÕES OBRIGATÓRIAS

- Limitar operações a bancos específicos (ex: apenas HMG, nunca PROD)
- Verificar ambiente (HMG/PROD) antes de qualquer operação
- Desconectar PROD quando trabalhando em HMG

---

## 2. Validação de Queries

### ✅ ANTES DA EXECUÇÃO

- Exigir análise de `EXPLAIN` antes de queries pesadas
- Limitar número de registros retornados (MAX 1000 rows)
- Timeout obrigatório em queries (30s max)
- Validar estrutura da query antes de executar

### ❌ BLOQUEIOS

- Bloquear múltiplas queries concatenadas não autorizadas
- Não permitir SQL injection patterns

---

## 3. Backup e Segurança

### ✅ PROCEDIMENTOS OBRIGATÓRIOS

- Exigir confirmação humana para operações em produção
- Log obrigatório de todas operações de escrita

---

## 4. Permissões e Ambiente

### ✅ CONFIGURAÇÃO SEGURA

- Verificar conexão com banco correto antes de cada operação
- Documentar todas alterações estruturais
- Manter histórico de comandos executados

---

> ⚠️ **Princípio fundamental:** Em caso de dúvida, **PERGUNTE**. Melhor pausar 30 segundos do que dropar a tabela errada.
