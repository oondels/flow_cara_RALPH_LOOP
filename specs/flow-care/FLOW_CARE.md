# DESIGN_SPEC.md — Flow Care (Healthtech) — Design Spec Completo

**Status:** Draft v1.0  
**Data:** 2026-02-10  
**Fontes:** FLOW_CARE.md; “Design Spec Healthtech: Dores e Soluções” :contentReference[oaicite:2]{index=2} :contentReference[oaicite:3]{index=3}

---

## 0) Sumário executivo

O Flow Care é uma plataforma para **gestão assistencial + administrativa** (do cadastro ao faturamento), centrada em reduzir fricção operacional e carga cognitiva, com trilha de auditoria e controle de acesso. :contentReference[oaicite:4]{index=4}  
O diferencial estratégico pretendido é ir além de “ERP de clínica”, oferecendo uma experiência **human-centered**, confiável sob conectividade ruim, com base para **interoperabilidade (RNDS/FHIR)** e (em fases) automações avançadas e engajamento. :contentReference[oaicite:5]{index=5}

Este Design Spec define:
- o “**o quê**” (funcionalidades/fluxos/regras),
- o “**como deve funcionar**” (UX e estados),
- os requisitos de **segurança/privacidade/auditoria**,
- e um **roadmap por camadas** para não explodir escopo.

---

## 1) Contexto e problema

### 1.1 Dor primária (mercado / operação)
- **Trabalho invisível** e burocracia aumentam burnout e reduzem qualidade do cuidado; software ruim vira “mais um fardo”. :contentReference[oaicite:6]{index=6}
- **Silos** (agenda separada do prontuário e do faturamento) geram perdas financeiras e fricção operacional. :contentReference[oaicite:7]{index=7} :contentReference[oaicite:8]{index=8}
- **Conectividade instável** em regiões do Brasil torna “online-only” um risco operacional. :contentReference[oaicite:9]{index=9}
- Caminho inevitável: **interoperabilidade** (RNDS/HL7 FHIR) e requisitos de segurança de dados sensíveis. :contentReference[oaicite:10]{index=10}

### 1.2 Tese do produto
“**Devolver tempo clínico** ao profissional e previsibilidade à operação, unificando a jornada do paciente (agenda/triagem/fila/atendimento/exames/faturamento) com **segurança e rastreabilidade**, e evoluindo para automações e interoperabilidade sem reescrever o sistema.”

---

## 2) Objetivos, não-objetivos e princípios

### 2.1 Objetivos (G)
- **G1 — Fluxo assistencial contínuo:** cadastro → triagem → fila → atendimento → exames → faturamento, sem lacunas.
- **G2 — Segurança e confiança:** RBAC + vínculo; auditoria de leitura/escrita; prontuário bloqueável.
- **G3 — Operação eficiente:** fila e agenda confiáveis, com exceções bem tratadas (no-show, walk-in, ausente, troca de profissional).
- **G4 — “UX de baixa carga cognitiva”:** sistema minimalista, com prevenção de erros e visibilidade de status.
- **G5 — Pronto para evoluir:** arquitetura e modelo de dados que não bloqueiam offline-first, interoperabilidade e automações futuras.

### 2.2 Não-objetivos (NG) — por fase
> Observação: seu documento inicial coloca integrações, telemedicina e IA clínica como fora de escopo. :contentReference[oaicite:11]{index=11}  
> O documento “Dores e Soluções” sugere interoperabilidade e IA como tendências fortes. :contentReference[oaicite:12]{index=12}  
> Para conciliar: **MVP sem integrações/IA**, mas **design “AI-ready / Interop-ready”** com roadmap.

- **NG-MVP:** telemedicina; integrações externas (WhatsApp/SMS/RNDS); IA clínica autônoma; faturamento avançado TISS/convênios.
- **NG-Fase2+:** (só entra com validação) agentes autônomos que alteram prontuário sem confirmação humana.

### 2.3 Princípios de design (P)
- **P1 — Assistente invisível:** reduzir digitação, cliques e duplicidade; antecipar o próximo passo.
- **P2 — Segurança é feature:** dados sensíveis exigem controle de acesso e auditoria desde o dia 1.
- **P3 — Estados explícitos:** toda entidade crítica tem máquina de estados; sem “status implícito”.
- **P4 — Offline-tolerant:** o produto deve falhar de forma segura e manter atendimento possível (mesmo degradado).
- **P5 — Humano no loop:** automações sugerem, usuário confirma (especialmente em clínica).

---

## 3) Perfis, papéis e jornadas

### 3.1 Papéis (Roles)
- **Paciente**
- **Profissional**
- **Admin Unidade (Nível 1)**
- **Admin Global (Nível 2)** :contentReference[oaicite:13]{index=13}

### 3.2 Personas (exemplos práticos)
- **Recepção/Admin Unidade:** precisa check-in rápido, fila ordenada, faturamento simples e relatórios.
- **Enfermeiro/Técnico (triagem):** precisa registrar sinais/vitais rápido e classificar risco sem erro.
- **Médico/Profissional:** precisa chamar paciente, registrar atendimento com mínimo atrito, solicitar exames, concluir.
- **Paciente:** quer agendar, acompanhar, acessar exames e parte do prontuário sem confusão.

### 3.3 JTBD (Jobs-to-be-done)
- “Quando estou em plantão/rotina corrida, quero **registrar o essencial** sem perder tempo, para focar no paciente.”
- “Quando gerencio unidade, quero **previsibilidade da operação** (fila/tempo/produção) para otimizar equipe e receita.”
- “Quando sou paciente, quero **transparência e controle** do que foi feito e acesso aos resultados.”

---

## 4) Escopo por camadas (para evitar ‘scope creep’)

### 4.1 Camada 1 — Core (MVP operacional)
- Cadastro paciente + deduplicação básica
- Agenda/Consultas (básico) + confirmação manual
- Atendimento (Encounter) + Triagem + Fila
- Prontuário mínimo (entradas por atendimento + anexos)
- Exames (solicitação + resultado anexado + visibilidade por status)
- Faturamento simples (particular / itens básicos)
- Usuários, RBAC, vínculo, auditoria, bloqueio de prontuário
- Notificações in-app

### 4.2 Camada 2 — Robustez (pós-MVP)
- Offline-tolerant (modo degradado / sync)
- Relatórios operacionais avançados
- Catálogo de insumos/medicações + (opcional) estoque
- Templates clínicos (SOAP, especialidade)
- Mecanismos de consentimento e compartilhamento

### 4.3 Camada 3 — Interoperabilidade e automação
- Integração RNDS via HL7 FHIR (import/export)
- Integrações de comunicação (WhatsApp/SMS/e-mail)
- Automação administrativa (ex.: glosa, autorização prévia)
- Gamificação/engajamento (médico e paciente)

### 4.4 Camada 4 — Inteligência agêntica (com guardrails)
- “Scribe” (rascunho de nota clínica) com confirmação
- Sugestão de codificação/itens faturáveis
- Orquestração de tarefas (follow-ups, pendências, encaminhamentos)
> Nunca: agente finalizando atendimento/alterando dados críticos sem confirmação.

---

## 5) Modelo conceitual e definições (Glossário + relações)

### 5.1 Definições canônicas
- **Consulta (Appointment):** compromisso agendado.
- **Atendimento (Encounter):** episódio assistencial real; é onde vive o prontuário do evento.
- **Triagem:** coleta inicial + classificação de risco.
- **Fila:** ordenação de atendimentos aguardando.
- **Vínculo:** regra de autorização sobre prontuário.
- **Prontuário:** histórico longitudinal com entradas por atendimento. :contentReference[oaicite:14]{index=14}

### 5.2 Relação Consulta ↔ Atendimento (decisão recomendada)
**Recomendação (padrão do produto):**
- Consulta é “planejamento”; Atendimento é “execução”.
- Consulta **pode** gerar Atendimento no **check-in** (comparecimento).
- Walk-in cria Atendimento sem Consulta.
Isso mantém agenda limpa e prontuário consistente.

> Se você preferir “Consulta sempre vira Atendimento automaticamente no horário”, isso altera regras e concorrência; manter como opção configurável.

---

## 6) Entidades e estados (produto)

### 6.1 Estados (do documento base)
**Paciente:** Ativo / Inativo  
**Atendimento:** Aguardando Triagem → Em Triagem → Aguardando Atendimento → Em Atendimento → Finalizado | Cancelado  
**Consulta:** Agendada → Confirmada → Em Andamento → Concluída | Cancelada | Não Compareceu :contentReference[oaicite:15]{index=15}

### 6.2 Regras duras (Hard rules)
- **HR1:** 1 paciente não pode ter **2 atendimentos ativos** simultâneos (escopo configurável: por unidade vs organização). :contentReference[oaicite:16]{index=16}
- **HR2:** atendimento não pode entrar “Em Atendimento” sem triagem concluída (se triagem obrigatória para aquele fluxo). :contentReference[oaicite:17]{index=17}
- **HR3:** emergência sempre prioridade máxima na fila. :contentReference[oaicite:18]{index=18}
- **HR4:** consulta cancelada não é retomável (reagendar = nova consulta). :contentReference[oaicite:19]{index=19}
- **HR5:** paciente só vê exame “Concluído”. :contentReference[oaicite:20]{index=20}
- **HR6:** profissional sem vínculo não acessa prontuário. :contentReference[oaicite:21]{index=21}
- **HR7:** prontuário bloqueado não pode ser alterado. :contentReference[oaicite:22]{index=22}

### 6.3 Transições com atores (resumo)
- Quem pode criar/cancelar/transferir atendimento: Admin Unidade; Profissional (restrito).
- Quem pode finalizar atendimento: Profissional responsável.
- Quem pode bloquear prontuário: Admin Unidade (se permitido) / Admin Global.
- Quem pode alterar resultado de exame: somente roles autorizados + auditoria reforçada.

---

## 7) UX e Information Architecture (IA)

### 7.1 Produtos de interface (módulos por papel)
**Console da Unidade (Admin + Operação)**
- Dashboard de operação (fila, agenda do dia, alertas)
- Cadastro e busca de pacientes
- Check-in e criação de atendimento
- Gestão de filas (visão global)
- Gestão de usuários e permissões
- Faturamento
- Catálogo/estoque (se ativado)
- Auditoria (consulta)

**Workspace do Profissional**
- “Minha fila” e “chamar próximo”
- Tela de triagem (se habilitado)
- Tela de atendimento (prontuário do evento)
- Solicitação e visualização de exames
- Resumo do paciente (com limites de acesso)

**Portal do Paciente**
- Perfil
- Agendamento/consultas
- Exames (concluídos)
- Prontuário (visão permitida/liberada)

### 7.2 Heurísticas (para baixa carga cognitiva)
- **Status sempre visível:** “Salvo”, “Sincronizando”, “Offline”, “Falha ao salvar”
- **Prevenção de erro:** bloqueios claros, validações no ponto certo, confirmações para ações irreversíveis
- **Reconhecimento > recordação:** templates, listas curtas, defaults inteligentes
- **Fluxos de 1 tela quando possível:** triagem e evolução com campos essenciais primeiro

### 7.3 Componentes e padrões de UI
- Barra superior com: Unidade ativa | status online/offline | busca global (paciente/consulta)
- Painel lateral por módulos
- “Ações rápidas” (criar atendimento, check-in, chamar próximo, finalizar)
- “Ficha do paciente” sempre com: identificação mínima + alertas (alergias, riscos, pendências)

---

## 8) Fluxos ponta-a-ponta (detalhados)

### 8.1 Fluxo 1 — Walk-in (sem consulta)
1) Recepção busca paciente (dedup)  
2) Se novo: cadastro mínimo → paciente Ativo  
3) Cria Atendimento (Aguardando Triagem)  
4) Triagem (Em Triagem → Aguardando Atendimento) define prioridade  
5) Fila ordena e profissional chama → Em Atendimento  
6) Profissional registra evolução (prontuário) + solicita exames (opcional)  
7) Finaliza atendimento (Finalizado)  
8) Admin gera faturamento (se aplicável)

**UX:** 3 ações essenciais em destaque: “Criar Atendimento”, “Iniciar Triagem”, “Chamar Próximo”.

### 8.2 Fluxo 2 — Agendamento pelo paciente
1) Paciente escolhe unidade/profissional/horário  
2) Consulta criada (Agendada)  
3) Confirmação (Confirmada)  
4) Check-in no dia: cria/associa Atendimento (conforme política)  
5) Atendimento ocorre e consulta vira Concluída ou Não Compareceu

**UX:** reduzir “no-show” com confirmação simples e lembretes (in-app no MVP).

### 8.3 Fluxo 3 — Check-in e fila (unidade)
- Check-in marca chegada e (se aplicável) abre atendimento e adiciona à fila.
- Se triagem obrigatória: atendimento começa em “Aguardando Triagem”.
- Se triagem não obrigatória: vai direto a “Aguardando Atendimento”.

### 8.4 Fluxo 4 — Exames
- Profissional solicita exame(s) com contexto (motivo/hipótese)
- Exame inicia como Pendente
- Resultado anexado/lançado por role autorizado
- Exame “Concluído” aparece no portal do paciente

### 8.5 Fluxo 5 — Prontuário + bloqueio
- Durante “Em Atendimento”: edição livre do registro do evento (com autosave)
- Após “Finalizado”: registro entra em modo “retificação” (preferência: append-only)
- Bloqueio impede alterações e exige motivo; desbloqueio (se existir) também audita

---

## 9) Requisitos funcionais (FR) por módulo

### 9.1 Identidade, autenticação e autorização (FR-IA)
- Login seguro (MVP: e-mail + senha; evolução: SSO)
- RBAC por papel + escopo por unidade
- Vínculo obrigatório para prontuário/exames (ex.: responsável do atendimento; time da unidade; grant pontual com motivo)
- “Break-glass” (opcional pós-MVP): acesso emergencial com justificativa e alerta

### 9.2 Pacientes (FR-PT)
- Cadastro mínimo configurável (ex.: nome + nascimento + telefone; CPF/CNS opcional)
- Deduplicação: alerta de possível duplicata; merge com auditoria (pós-MVP)
- Status Ativo/Inativo
- Histórico de atendimentos e consultas

### 9.3 Agenda/Consultas (FR-AP)
- Criar/editar/cancelar consulta
- Confirmar consulta
- Marcar no-show após janela configurável
- Visualizar agenda por profissional/unidade

### 9.4 Atendimentos (FR-EN)
- Criar atendimento (walk-in ou via check-in)
- Máquina de estados com validações
- Transferir responsável (com auditoria)
- Cancelar (com motivo e restrição)

### 9.5 Triagem (FR-TR)
- Registro de sinais vitais e campos essenciais
- Classificação de risco (modelo configurável)
- Bloqueio de “Em Atendimento” sem triagem concluída quando aplicável

### 9.6 Fila (FR-QU)
- Ordenação por: prioridade (risco) + timestamp de entrada
- Ação “chamar próximo”
- Marcar “ausente” e reencaixe (política configurável)
- Visualizações: fila da unidade; minha fila; fila por setor

### 9.7 Prontuário (FR-EHR)
- Entrada clínica por atendimento (mínimo: queixa, HDA/anamnese, exame físico, hipótese/conduta, orientação)
- Anexos com autoria e timestamp
- Alergias, medicações em uso (mínimo)
- Bloqueio de prontuário (admin)
- Exportação (pós-MVP)

### 9.8 Exames (FR-EX)
- Solicitação por atendimento
- Resultado anexado/registrado
- Controle de visibilidade por status (“Concluído” para paciente)
- Auditoria reforçada em alterações

### 9.9 Faturamento (FR-BL) — MVP recomendado
- Gerar cobrança por atendimento/consulta
- Itens simples (consulta/procedimento/material) com valores
- Status: Aberta / Paga / Cancelada
- Relatório básico (produção por período)

> TISS/convênios como fase posterior. :contentReference[oaicite:23]{index=23}

### 9.10 Medicações/Insumos (FR-IV)
- MVP: catálogo (nome, tipo, unidade de medida)
- Pós-MVP opcional: estoque com lote/validade e movimentação

### 9.11 Notificações (FR-NT)
- In-app: lembretes de consulta, pendências de exame, alertas de fila
- Pós-MVP: canais externos (WhatsApp/SMS/e-mail)

### 9.12 Auditoria e administração (FR-AU/AD)
- Log de leitura e escrita em prontuário e exames
- Painel de auditoria por paciente/usuário/período
- Configurações globais/unidade (políticas de triagem, escopo HR1, janela no-show)

---

## 10) Requisitos não-funcionais (NFR)

### 10.1 Segurança e privacidade (LGPD como base de produto)
- Princípios: minimização, necessidade, rastreabilidade
- Criptografia em trânsito; criptografia em repouso (para PII/PHI e anexos)
- Logs de aplicação sem dados clínicos em texto (somente IDs)
- Auditoria imutável (append-only)
- Sessões com expiração; proteção contra acesso indevido

### 10.2 Offline-tolerant (MVP + evolução)
**MVP:** “degradado seguro”
- Se cair internet, usuário deve: visualizar o que já carregou; criar rascunhos locais (opcional); não corromper estados.

**Pós-MVP (offline-first real):**
- Cache local de filas/agenda do dia
- Escrita local (drafts de prontuário) + sincronização quando voltar
- Resolução de conflitos (política: prioridade por “carimbo de tempo” + papel + evento; prontuário preferencialmente append-only reduz conflito)
- UI mostrando estado de sync (“Sincronizando / Falhou / Requer ação”) :contentReference[oaicite:24]{index=24}

### 10.3 Confiabilidade e consistência
- Transições de estado são atômicas e validadas
- Regra HR1 garantida contra concorrência
- Recuperação de falhas sem perda de registros

### 10.4 Observabilidade e qualidade
- Métricas: tempos de fila, triagem, throughput
- Alertas: erros de sync, falhas de gravação, tentativas de acesso negado

---

## 11) Interoperabilidade (roadmap orientado)

### 11.1 Diretriz
Mesmo que não entre no MVP, o design deve mapear entidades para equivalentes FHIR:
- Patient, Practitioner, Encounter, Observation, MedicationRequest, DiagnosticReport, etc. :contentReference[oaicite:25]{index=25}

### 11.2 Estratégia gradual
- **Fase 1:** normalizar dados internos com estrutura compatível (campos e códigos)
- **Fase 2:** exportar sumário (IPS-like) e importar dados selecionados
- **Fase 3:** integração RNDS (quando houver escopo e validação)

---

## 12) Engajamento e gamificação (opcional e criterioso)

### 12.1 Para equipe (clínica)
- “Higiene de dados”: badges por completar registros mínimos
- “Qualidade”: trilhas de protocolos (sem incentivar comportamento clínico perigoso)

### 12.2 Para pacientes
- Jornadas de cuidado (metas simples: retorno, exames pendentes)
- Recompensas não-financeiras (feedback e progresso)
> Sempre com política ética para não distorcer decisões clínicas. :contentReference[oaicite:26]{index=26}

---

## 13) Inteligência agêntica e automação (somente em fases; com guardrails)

### 13.1 Casos de uso priorizáveis
- Rascunho de nota clínica (scribe) a partir de estrutura e inputs do profissional (não autônomo)
- Sugestão de itens de faturamento (com confirmação)
- Orquestração de pendências (exames a liberar, retornos)

### 13.2 Guardrails obrigatórios
- Sempre “humano confirma”
- Indicar claramente o que foi sugerido por automação
- Auditoria: registrar aceitação/edição/rejeição de sugestões

> IA clínica autônoma fora de escopo do MVP. :contentReference[oaicite:27]{index=27} :contentReference[oaicite:28]{index=28}

---

## 14) Políticas e decisões configuráveis (para product-market fit)
- Escopo HR1: 1 atendimento ativo por unidade vs por organização
- Triagem obrigatória: por fluxo/especialidade/serviço
- Janela de no-show e tolerância de atraso
- Regras de vínculo: por responsável, equipe, grants pontuais
- Nível de visibilidade do prontuário ao paciente (compliance e experiência)

---

## 15) Critérios de sucesso e aceitação (DoD do produto)

### 15.1 Aceitação funcional (Core)
- Cadastro e busca funcionam com dedup básico
- Fluxos: walk-in, agendamento, check-in, triagem, fila, atendimento, exame, faturamento
- Regras HR1–HR7 aplicadas e testáveis
- Portal paciente exibe somente exames concluídos

### 15.2 Aceitação de confiança
- Auditoria de leitura/escrita em prontuário e exame ativa e consultável
- Acesso negado para não vinculados
- Bloqueio de prontuário impede alteração

### 15.3 Aceitação de UX
- Tarefas críticas em ≤ 3 passos (check-in, iniciar triagem, chamar próximo, finalizar)
- Feedback de status de gravação/sync sempre visível

---

## 16) Riscos e mitigação (produto)
- **R1 — Escopo grande (ERP clínico-lite):** mitigar com camadas e feature flags.
- **R2 — Ambiguidade Consulta↔Atendimento:** mitigar com decisão padrão (check-in cria atendimento) e política configurável.
- **R3 — Segurança/Auditoria “depois”:** mitigar implementando desde o MVP (produto exige).
- **R4 — Offline-first complexo:** mitigar com MVP “degradado seguro” + evolução incremental. :contentReference[oaicite:29]{index=29}
- **R5 — Interoperabilidade cedo demais:** mitigar preparando modelo e adiar integração real até validação.

---

## 17) Assunções explícitas (até você redefinir)
- O produto começa em contexto de **clínicas/unidades** (não hospital full).
- Consulta gera Atendimento no check-in (padrão).
- MVP foca em operação e segurança; integrações/IA entram depois por roadmap.
- Notificações do MVP são in-app.

---

## 18) Questões em aberto (para fechar ainda no design)
1) HR1 vale por unidade ou por organização?
2) Cadastro mínimo: quais campos obrigatórios (CPF/CNS/telefone)?
3) Triagem é obrigatória para todos os atendimentos?
4) Portal paciente: vê prontuário completo ou resumo/liberado?
5) Faturamento MVP: particular apenas? itens e regras de desconto?
6) Inventory: catálogo apenas ou estoque já no MVP?
7) Política de retificação do prontuário: editar vs append-only?

---

## CHECKPOINT — Design Spec

### O que está claro
- Core do produto (cadastro/triagem/fila/atendimento/prontuário/exames/faturamento) e regras HR1–HR7.
- Direção estratégica (human-centered, offline-tolerant, interop/IA por camadas). :contentReference[oaicite:30]{index=30} :contentReference[oaicite:31]{index=31}

### O que está assumido
- Relação Consulta↔Atendimento (check-in cria atendimento) e notificações in-app no MVP.

### Riscos/pendências
- Fechar decisões configuráveis e escopo do MVP (principalmente HR1, triagem obrigatória, visibilidade ao paciente).

### Mini-checklist de validação
- [ ] Decidir escopo HR1 e triagem obrigatória
- [ ] Definir cadastro mínimo e dedup
- [ ] Definir visibilidade do prontuário no portal paciente
- [ ] Confirmar recorte de faturamento e inventory no MVP