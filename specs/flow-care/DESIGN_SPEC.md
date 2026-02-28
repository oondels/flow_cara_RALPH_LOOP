# DESIGN_SPEC.md — Flow Care (Healthtech) — Design Spec Completo (Sem Ambiguidades)

**Status:** Draft v1.1  
**Data:** 2026-02-10  
**Base:** Consolidado a partir de: `FLOW_CARE.md` + `Design Spec Healthtech_ Dores e Soluções.md`

> Este documento define **o que será construído** (produto e comportamento), incluindo funcionalidades futuras já citadas, organizadas por releases.  
> **Não há TBDs.** Onde existir variação, ela é tratada como **configuração com valores e defaults definidos**.

---

## 1) Visão do produto

O **Flow Care** é uma plataforma para gestão assistencial e administrativa em saúde, cobrindo **toda a jornada do paciente**:  
**Cadastro → Agendamento → Check-in → Triagem → Fila → Atendimento → Prontuário/Prescrição → Exames → Faturamento**, com:

- **Segurança e privacidade** (LGPD, controle granular de acesso, auditoria imutável)
- **Operação confiável** (máquinas de estado explícitas; invariantes garantidas)
- **Resiliência a conectividade** (arquitetura offline-first)
- **Interoperabilidade** (HL7 FHIR R4 e integração RNDS)
- **Engajamento e retenção** (motor de jornadas + gamificação)
- **Automação e IA agêntica** (scribe ambiente, sumarização, automação administrativa) com humano no loop

---

## 2) Releases (o que entra em cada versão)

### 2.1 Release 1.0 — Core Operacional (Go-live mínimo)
**Inclui (R1.0):**
1. **Identidade & Acesso**
   - Login
   - RBAC por papéis (ver Seção 3)
   - Vínculo obrigatório para acesso a prontuário/exames
   - Auditoria de acesso/alterações em dados sensíveis
2. **Pacientes**
   - Cadastro, busca, deduplicação por chaves
   - Status Ativo/Inativo
3. **Agenda/Consultas**
   - Criar/confirmar/cancelar
   - Controle de no-show
4. **Atendimentos**
   - Walk-in e via check-in de consulta
   - Máquina de estados de atendimento
5. **Triagem (OBRIGATÓRIA)**
   - Registro + classificação de risco
6. **Fila**
   - Ordenação por risco + tempo
   - Chamar próximo + ausente + reencaixe
7. **Prontuário eletrônico**
   - Entrada estruturada (SOAP obrigatório)
   - Alergias + medicações em uso
   - Anexos
   - Bloqueio de prontuário
8. **Prescrição (mínima, interna)**
   - Prescrição estruturada registrada no prontuário
   - Impressão/Exportação em PDF (sem assinatura digital no R1.0)
   - Alertas de alergia (ver Seção 10)
9. **Exames (internos)**
   - Solicitação + anexar resultado
   - Visibilidade do paciente somente para “Concluído”
10. **Faturamento (particular)**
   - Cobrança por atendimento/consulta com itens e pagamento
11. **Notificações**
   - In-app (sem WhatsApp/SMS/e-mail no R1.0)
12. **Offline-first (modo operacional)**
   - O sistema funciona com conectividade instável (ver Seção 8)

---

### 2.2 Release 1.1 — Robustez Clínica e Operacional
**Inclui (R1.1):**
- Estoque básico (medicações/insumos) com entrada/saída e inventário simples
- Retificação de prontuário (append-only formalizado)
- Templates adicionais por especialidade (variações do SOAP)
- Painéis operacionais e relatórios (fila/tempo/produtividade/absenteísmo)
- “Break-glass” (acesso emergencial) com justificativa e alerta

---

### 2.3 Release 2.0 — Interoperabilidade e Comunicação
**Inclui (R2.0):**
- **RNDS via HL7 FHIR R4**:
  - Consumo/importação: imunização, alergias, medicamentos, resultados laboratoriais e sumários
  - Exportação: sumário do paciente no formato compatível com IPS Brasil
- **Codificações clínicas:**
  - Diagnóstico obrigatório com ICD-10 (ICD-11 suportado opcionalmente)
  - Observações laboratoriais com LOINC (quando aplicável)
  - Terminologia clínica com SNOMED CT (onde licenciável/viável)
- **Comunicação externa:**
  - WhatsApp: confirmação e lembretes de consulta + reengajamento
  - E-mail/SMS (opcional por configuração)
- **TISS (XML) para saúde suplementar** (faturamento com operadoras)
  - Geração de guias e lotes
  - Status de envio/retorno/glosa

---

### 2.4 Release 3.0 — Engajamento e IA Assistiva (Humano no Loop)
**Inclui (R3.0):**
- Motor de jornadas (“Engagement Engine”)
  - Jornadas personalizadas e “Care Mail” (mensagens com narrativa)
  - Reforços positivos (“high-fives”) e metas
- Gamificação completa (paciente + profissional)
- IA assistiva:
  - Scribe ambiente (áudio → rascunho SOAP)
  - Sumarização de prontuário (“quick-view”)
  - Pré-visita: sumário automático do paciente antes do atendimento
  - Sugestão de itens faturáveis (baseado na conversa e no registro) **sempre com confirmação**
- Automação administrativa:
  - Pré-autorização
  - Análise de glosas e geração de apelos
  - Gestão de encaminhamentos clínicos (referrals)

---

### 2.5 Release 4.0 — Analytics e Expansão Regulatória
**Inclui (R4.0):**
- Predictive analytics:
  - Alertas de risco de deterioração (apoio, não decisão autônoma)
- Certificações e expansão:
  - Caminho completo SBIS-CFM (inclui assinatura ICP-Brasil para eliminação do papel)
  - ISO 13485 (quando aplicável)
  - MDR (quando aplicável)

---

## 3) Usuários, papéis e permissões (RBAC definitivo)

### 3.1 Papéis do sistema (sem ambiguidade)
1. **Paciente**
2. **Profissional de Saúde**
   - Subpapéis (atributo do perfil profissional):
     - Médico
     - Enfermeiro
     - Técnico
     - Residente
     - Preceptor
3. **Recepção/Secretaria** (papel separado)
4. **Admin Unidade (Nível 1)**
5. **Admin Global (Nível 2)**

### 3.2 Regra de vínculo (definição formal)
Um **Profissional** tem vínculo com um paciente se (qualquer uma):
- (V1) É **responsável** pelo atendimento ativo do paciente; ou
- (V2) É **autor** de algum registro clínico daquele paciente; ou
- (V3) Está associado à **mesma unidade** e pertence a um **time assistencial** autorizado para “acesso longitudinal” (configuração da unidade); ou
- (V4) Recebeu um **Grant Pontual** (admin_unidade/admin_global), com:
  - motivo obrigatório
  - tempo de expiração obrigatório (default: 24h; configurável)

> Recepção/Secretaria **não** tem vínculo clínico por padrão e não acessa prontuário.

### 3.3 Permissões resumidas (regras-chave)
- **Paciente**
  - Criar/editar perfil próprio (campos não clínicos)
  - Agendar/confirmar/cancelar consultas
  - Ver exames concluídos
  - Ver “Resumo do Atendimento” (ver Seção 7.6), não o prontuário integral por default
- **Recepção/Secretaria**
  - Criar/editar cadastro administrativo do paciente
  - Fazer check-in e criar atendimentos
  - Ver agenda e fila (sem dados clínicos detalhados)
- **Profissional**
  - Triagem, chamada de fila, atendimento, prontuário, prescrição, solicitações de exame
  - Residente: não pode bloquear prontuário nem liberar resultado
  - Preceptor: pode revisar e coassinar registros do residente (R1.1+)
- **Admin Unidade**
  - Tudo de operação da unidade (agenda, fila, faturamento, estoque)
  - Pode bloquear prontuário e conceder grants
- **Admin Global**
  - Gestão multi-unidade, políticas globais, auditoria global

---

## 4) Definições canônicas do domínio (sem ambiguidades)

### 4.1 Consulta (Appointment)
Compromisso agendado com:
- unidade
- profissional (ou especialidade)
- data/hora
- status (máquina de estados)

### 4.2 Atendimento (Encounter)
Episódio assistencial executado, sempre ligado a:
- paciente
- unidade
- (opcional) consulta de origem
- triagem (obrigatória)
- prontuário do evento
- fila

### 4.3 Relação Consulta ↔ Atendimento (regra final)
- **Check-in de uma consulta cria exatamente 1 atendimento** vinculado à consulta.
- Consultas **canceladas** nunca geram atendimento.
- **Walk-in** cria atendimento sem consulta.

---

## 5) Máquinas de estado (definitivas)

### 5.1 Paciente
- **Ativo**
- **Inativo**

### 5.2 Consulta
Estados:
- Agendada → Confirmada → Em Andamento → Concluída
- Agendada/Confirmada → Cancelada (terminal)
- Agendada/Confirmada → Não Compareceu (terminal)

Regras:
- Consulta Cancelada **não retorna** a estados ativos.
- “Em Andamento” inicia **no check-in**.
- “Não Compareceu” ocorre automaticamente após janela configurada (default: 30 min após horário).

### 5.3 Atendimento
Estados:
- Aguardando Triagem → Em Triagem → Aguardando Atendimento → Em Atendimento → Finalizado
- Cancelado (terminal)

Regras:
- Atendimento **só entra em “Em Atendimento” após triagem concluída**.
- Cancelamento em “Em Atendimento” só por Admin Unidade, com motivo obrigatório.

---

## 6) Regras de negócio (Hard Rules + complementares)

### 6.1 Hard Rules (obrigatórias)
- HR-001: Um paciente só pode ter **um atendimento ativo por vez por unidade**.
- HR-002: Atendimento só inicia após triagem concluída.
- HR-003: Emergências têm prioridade máxima na fila.
- HR-004: Consultas canceladas não podem ser retomadas (reagendar = nova consulta).
- HR-005: Resultados de exames só podem ser visualizados pelo paciente quando Concluídos.
- HR-006: Profissionais só acessam prontuários de pacientes com vínculo.
- HR-007: Prontuários bloqueados não podem ser alterados.

### 6.2 Regras complementares (definitivas)
- RB-001 (Deduplicação): Paciente é “provável duplicado” se bater 2 de 3:
  - nome completo (similaridade)
  - data de nascimento
  - telefone ou CPF
  O sistema exige confirmação do admin_unidade para criar mesmo assim.
- RB-002 (Ausente na fila): Ao chamar paciente:
  - Se não comparecer em 2 minutos: marcar “Ausente (1ª chamada)”
  - Se não comparecer em 5 minutos: “Ausente (2ª chamada)” e mover para fim da fila mantendo prioridade
  - Após 2 ausências: status “Ausente — Requer check-in novamente” e atendimento retorna a “Aguardando Atendimento” apenas mediante ação da recepção.
- RB-003 (Transferência de responsável): Pode trocar profissional responsável em “Em Atendimento” com:
  - motivo obrigatório
  - trilha de auditoria
- RB-004 (Retificação de prontuário): Após finalização do atendimento:
  - Entradas clínicas são **append-only**
  - Correções são feitas via “Entrada de Retificação” vinculada ao registro original (R1.1 formaliza UI; R1.0 já salva como novo item)
- RB-005 (Visibilidade do prontuário para paciente):
  - Paciente vê **Resumo do Atendimento** sempre.
  - Paciente não vê notas completas do SOAP por default.
  - Profissional pode marcar seções específicas como “Compartilhar com paciente”.

---

## 7) Módulos e funcionalidades (detalhamento completo)

## 7.1 Cadastro e gestão de pacientes
**Campos administrativos mínimos (R1.0):**
- Nome completo (obrigatório)
- Data de nascimento (obrigatório)
- Telefone (obrigatório)
- CPF (opcional)
- CNS (opcional)
- Endereço (opcional)

**Funções:**
- Criar/editar/inativar
- Busca por: nome, telefone, CPF, CNS
- Histórico: consultas e atendimentos

---

## 7.2 Agenda/Consultas
**Funções (R1.0):**
- Agendar (paciente e recepção)
- Confirmar
- Cancelar (com motivo opcional)
- No-show automático (janela default 30 min)
- Remarcação = cancelar e criar nova (com referência opcional)

**Comunicação (R2.0):**
- WhatsApp:
  - Confirmação T-24h
  - Lembrete T-2h
  - Link para cancelar/remarcar
- Mensagens seguem templates aprovados e versionados (evita variação informal)

---

## 7.3 Check-in
- Check-in de consulta cria atendimento e move consulta para “Em Andamento”
- Walk-in cria atendimento direto
- Recepção escolhe “serviço” (especialidade/linha de cuidado) → usado em fila e relatórios

---

## 7.4 Triagem (OBRIGATÓRIA)
**Campos mínimos (R1.0):**
- Queixa principal
- Sinais vitais (PA, FC, FR, Temp, SpO2)
- Observações
- Classificação de risco (escala configurável; default: 5 níveis com “Emergência” no topo)

**Saídas:**
- Prioridade na fila (HR-003)
- Alertas clínicos básicos (ver alergias e riscos existentes)

---

## 7.5 Fila
**Ordenação (R1.0):**
1. Risco (Emergência > Muito Urgente > Urgente > Pouco Urgente > Não Urgente)
2. Timestamp de entrada em “Aguardando Atendimento”

**Funções:**
- Visualização por unidade e por profissional
- Chamar próximo
- Marcar ausente (RB-002)
- “Pausar” atendimento (somente em Aguardando Atendimento, por admin_unidade)

---

## 7.6 Atendimento e prontuário eletrônico (EHR)
### Estrutura do prontuário (R1.0)
Cada atendimento gera um **Registro SOAP obrigatório**:
- **S**: Subjetivo (queixa, história)
- **O**: Objetivo (exame físico, vitais, achados)
- **A**: Avaliação (hipóteses, diagnóstico com ICD-10 obrigatório)
- **P**: Plano (conduta, orientações, encaminhamentos)

**Itens adicionais (R1.0):**
- Alergias (lista)
- Medicações em uso (lista)
- Anexos (arquivos) com autoria e timestamp
- Resumo do Atendimento (gerado manualmente pelo profissional, obrigatório para alta)

### Bloqueio de prontuário (R1.0)
- Admin Unidade e Admin Global podem bloquear/desbloquear
- Toda ação exige motivo e gera auditoria

### Sumarização clínica (R3.0)
- “Quick-view”: resumo automático do histórico, alergias, medicamentos, últimos exames
- Sempre com indicação “gerado por IA” e botão “ver fonte”

---

## 7.7 Prescrição
### Prescrição mínima (R1.0)
- Prescrição estruturada dentro do prontuário:
  - medicamento (texto + opcional código interno)
  - dose, unidade, frequência, duração
  - orientações
- Exportação em PDF (sem assinatura digital)

### Alertas de segurança (R1.0/R2.0)
- **Alerta de alergia (R1.0):** se paciente tem alergia registrada e medicamento coincide por texto/categoria cadastrada → bloquear com confirmação explícita.
- **Interações medicamentosas (R2.0):** checagem via base de interações integrada; níveis:
  - Informativo / Atenção / Contraindicado
  - Contraindicado exige override com justificativa e auditoria

### Assinatura digital (R4.0 via SBIS/ICP-Brasil)
- Prescrição com assinatura ICP-Brasil para eliminação do papel

---

## 7.8 Exames
### Exames internos (R1.0)
- Solicitar exame(s) no atendimento
- Status: Pendente → Concluído
- Resultado anexado (PDF/imagem) ou preenchido em formulário
- Paciente só vê Concluídos (HR-005)

### Exames via RNDS (R2.0)
- Importar resultados (quando disponíveis)
- Normalizar observações com LOINC quando aplicável
- Vincular ao paciente e disponibilizar em quick-view

---

## 7.9 Faturamento
### Particular (R1.0)
- Criar cobrança por atendimento/consulta
- Itens:
  - Consulta
  - Procedimento
  - Materiais/insumos
- Status:
  - Aberta → Paga
  - Aberta → Cancelada

### Saúde suplementar (TISS) + glosa (R2.0/R3.0)
- Geração de XML TISS e envio (via integração do cliente)
- Status de lote:
  - Preparado → Enviado → Aceito/Rejeitado → Glosado (parcial/total) → Reapresentado
- Automação (R3.0):
  - Análise de glosa
  - Geração de apelo
  - Checklist de documentação faltante

---

## 7.10 Medicações e insumos
### Catálogo (R1.0)
- Cadastro: nome, tipo (medicação/insumo), unidade de medida, custo padrão

### Estoque básico (R1.1)
- Quantidade em estoque por unidade
- Movimentações:
  - Entrada (compra)
  - Saída (uso em atendimento)
  - Ajuste (inventário)
- Lote/validade entram apenas no R2.0 se necessário (configuração “ESTOQUE_AVANCADO”)

---

## 7.11 Notificações e motor de jornadas
### Notificações (R1.0)
- In-app:
  - lembretes de consulta
  - exames pendentes/concluídos
  - tarefas clínicas (ex.: finalizar resumo)

### Motor de jornadas (R3.0)
- Jornadas (templates) por condição/linha de cuidado
- Mensagens personalizadas (“Care Mail”)
- Reforço positivo (“high-fives”)
- Tarefas e metas para paciente (adesão ao tratamento)

---

## 7.12 Gamificação (retenção)
### Profissional (R3.0)
- Barras de progresso para protocolos (qualidade)
- Badges por completude e consistência de registros
- Cursos de educação continuada dentro da plataforma
- Desafios mensais por equipe (com métricas não clínicas, p.ex. completude documental)

### Paciente (R3.0)
- Metas de adesão (medicação, retorno, atividade)
- Narrativas de cuidado personalizadas
- Recompensas visuais e histórico de progresso

### Wearables (R3.0)
- Integração com dispositivos vestíveis para coletar dados de adesão/atividade
- Importação vira Observations (FHIR) no R4.0 (quando interoperabilidade estiver ativa)

---

## 7.13 IA agêntica e automações (com guardrails)
### Princípio obrigatório (sempre)
- **Humano no loop**: IA sugere, humano confirma.
- Nenhuma automação altera prontuário, prescrição, exame ou faturamento final **sem confirmação explícita**.

### IA assistiva (R3.0)
1. **Scribe ambiente**
   - Captura de áudio do atendimento somente com consentimento do paciente
   - Gera rascunho SOAP
   - Profissional aprova/edita antes de salvar
2. **Sumarização**
   - Resumo do prontuário longitudinal + últimos eventos
3. **Pré-visita**
   - “Resumo pré-consulta” com pendências e histórico relevante
4. **Sugestões administrativas**
   - Itens faturáveis sugeridos com base no atendimento registrado

### Automação multiagente (R3.0)
- Autorização prévia
- Glosa: análise e apelo
- Encaminhamentos clínicos:
  - gerar guia e checklist
  - acompanhar status (pendente/agendado/feito)

### Predictive analytics (R4.0)
- Alertas de risco (Atenção/Crítico) baseados em sinais vitais e histórico
- Sempre exibindo “por que foi alertado” + botão “ignorar com motivo”

---

## 8) Offline-first (comportamento definido)

### 8.1 Requisito funcional
O Flow Care deve operar com conectividade instável sem interromper atendimento.

### 8.2 Comportamento (R1.0)
- O app mantém cache local de:
  - fila atual
  - agenda do dia
  - dados administrativos do paciente já carregado
- Em modo offline:
  - permite escrever rascunhos de SOAP e triagem
  - não permite ações que criem inconsistência global (ex.: fechar faturamento TISS)
- Ao reconectar:
  - sincroniza automaticamente
  - mostra status: “Sincronizando / Falhou / Concluído”
  - conflitos são resolvidos por:
    - prontuário: append-only (não conflita)
    - dados administrativos: “última escrita vence” com auditoria do overwrite

> Implementação recomendada (não obrigatória): DB local (SQLite/IndexedDB) + mecanismo de sync (ex.: query cache com sincronização).

---

## 9) Interoperabilidade (FHIR/RNDS) — comportamento definido

### 9.1 Padrões suportados (R2.0+)
- HL7 FHIR R4
- IPS Brasil (sumário)
- ICD-10 obrigatório (ICD-11 opcional)
- SNOMED CT (quando viável)
- LOINC para exames
- TISS XML para faturamento suplementar

### 9.2 Integração RNDS (R2.0)
- Importação automática/agendada:
  - imunização
  - alergias
  - medicamentos
  - exames laboratoriais
  - sumários
- Exportação:
  - sumário do paciente após atendimento (quando configurado)

---

## 10) Segurança, privacidade, auditoria e consentimento (sem ambiguidades)

### 10.1 Criptografia
- Em trânsito: TLS 1.2+
- Em repouso: AES-256 para dados sensíveis e anexos

### 10.2 Auditoria (imutável)
Auditar obrigatoriamente:
- leitura de prontuário
- criação/edição de SOAP
- criação/edição de prescrição
- criação/edição de resultado de exame
- bloqueio/desbloqueio de prontuário
- uso de break-glass
- concessão de grants

Cada evento registra:
- quem (user_id)
- quando (timestamp)
- onde (unit_id)
- quem foi acessado (patient_id)
- ação
- motivo (quando aplicável)

### 10.3 Consentimento (R1.0)
- O paciente deve aceitar:
  - termos de uso
  - política de privacidade
- Para scribe ambiente (R3.0):
  - consentimento específico por atendimento (opt-in)
  - registro do consentimento na auditoria

### 10.4 Retenção (política obrigatória e não ambígua)
Durante setup da organização, Admin Global define:
- retenção de prontuário (default: 20 anos)
- retenção de auditoria (default: 10 anos)

O sistema **não permite go-live** sem esses parâmetros definidos.

---

## 11) UX e engenharia de usabilidade (IEC 62366-1)

### 11.1 Princípios de interface (obrigatórios)
- Visibilidade do status do sistema (salvo/sincronizando/offline)
- Prevenção de erros (validações no contexto certo)
- Reconhecimento > recordação (templates, padrões, defaults)
- Minimalismo (retirar ruído; foco clínico)

### 11.2 Segurança do paciente via UX
- Alertas no momento exato:
  - alergia (R1.0)
  - interação medicamentosa (R2.0)
- Confirmações explícitas em ações irreversíveis
- “Modo estresse” (UI compacta e priorizada) para triagem e fila

---

## 12) Inventário de telas (mínimo por papel)

### 12.1 Recepção/Secretaria
- Login
- Busca/Cadastro do paciente
- Agenda do dia
- Check-in (consulta e walk-in)
- Fila (visão sem detalhes clínicos)
- Pagamento (particular)

### 12.2 Profissional
- Minha fila
- Triagem (se habilitado)
- Atendimento (SOAP + anexos + prescrição + solicitações)
- Histórico do paciente (quick-view quando R3.0)
- Exames (visualizar/solicitar)

### 12.3 Admin Unidade
- Painel operacional
- Usuários/equipes (da unidade)
- Configurações da unidade (riscos, políticas)
- Faturamento (particular + TISS quando R2.0)
- Estoque (R1.1+)
- Auditoria (consulta local)

### 12.4 Admin Global
- Organizações e unidades
- Políticas globais
- Auditoria global
- Setup de retenção e integrações

### 12.5 Paciente
- Perfil
- Agendamento
- Minhas consultas (status)
- Exames (somente concluídos)
- Resumos de atendimento (sempre)
- Prontuário detalhado apenas quando liberado

---

## 13) Roadmap de conformidade e certificação (SBIS-CFM e expansão)

### Estágio 1 (R1.0–R2.0)
- Funcionalidades clínicas básicas + auditoria + controle de acesso

### Estágio 2 (R3.0)
- Prescrição estruturada avançada + apoio à decisão (interações)

### Estágio 3 (R4.0)
- Assinatura digital ICP-Brasil (paperless)
- Integração RNDS avançada
- Segurança “nível bancário” (controles ampliados, gestão formal de risco)

### Expansão internacional (R4.0+)
- ISO 13485 (quando aplicável)
- MDR (quando aplicável)

---

## 14) Critérios de pronto (Definition of Done por release)

### DoD R1.0 (obrigatório)
- Fluxos completos: cadastro → triagem → fila → atendimento → exame → cobrança
- HR-001..HR-007 aplicadas e testáveis
- Auditoria imutável ativa
- Offline operacional funcionando (sem corromper estados)
- Portal paciente: exames concluídos + resumos de atendimento

### DoD R2.0 (obrigatório)
- RNDS/FHIR import/export implementado conforme escopo
- WhatsApp de confirmação e lembretes funcionando
- TISS XML gerado e estados de glosa suportados

### DoD R3.0 (obrigatório)
- Motor de jornadas + gamificação ativo
- Scribe ambiente e sumarização com humano no loop
- Automação administrativa (glosa/apelo, autorizações, referrals)

### DoD R4.0 (obrigatório)
- Alertas preditivos (apoio, não decisão)
- Trilha completa para certificações alvo

---