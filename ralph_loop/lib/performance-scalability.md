# Performance and Scalability (Flow Care)

## 1. Banco de Dados e TypeORM

### 1.1 Select Específico
**REGRA**: Nunca use `find()` com `SELECT *` implícito se você não precisa de todas as colunas.
Otimize a transferência de dados e memória da aplicação.

### 1.2 Relações e N+1
**Cuidado** com `relations: []`. Carregar relações profundas pode gerar queries ineficientes e sobrecarregar o banco.
- Use `QueryBuilder` para joins complexos onde a performance é crítica.
- Prefira carregar dados com loaders (DataLoader) para GraphQL/Listagens.
- Em REST, tente carregar as colunas de FK e deixe o front buscar os detalhes apenas se necessário.

### 1.3 Paginação (Offset-based)
**OBRIGATÓRIO** em todas as listagens com potencial de >50 itens (Filas, Pacientes, Logs).
Use `skip/take` no Repositório.

---

## 2. Cache e Redis

### 2.1 Estratégia de Cache
O sistema de filas e hospitais exige alta disponibilidade.
- **Dados Estáticos**: Cacheie listas de (Estados, Cidades, Convênios) com TTL longo.
- **Filas em Tempo Real**: Considere manter o estado da fila no Redis para leitura rápida, persistindo no Postgres em background.
- **Sessões**: Use Redis para store de sessão do Express (se usar).

### 2.2 Redis Client
Use `ioredis` para conexão com Redis.
Mantenha um Singleton da conexão.

---

## 3. Processamento em Background (Filas)

Para tarefas assíncronas pesadas (geração de relatórios PDF, envio de e-mails em massa, processamento de OCR):
- Não bloqueie o Event Loop do Node.js.
- Use filas de mensagens (**BullMQ** sobre Redis).

**Fluxo Ideal do Backend**:
1. Controller recebe requisição.
2. Valida input.
3. Adiciona Job na fila de mensagens (`queue.add('process-ocr', { fileUrl })`).
4. Retorna `202 Accepted` imediatamente com o ID do Job.
5. Worker processa o job em outra instância/processo.

---

## 4. Frontend Performance (Next.js 15)

### 4.1 Server Components (RSC)
Prefira **Server Components** para buscar dados iniciais da página. Isso reduz o JavaScript enviado ao cliente e melhora o SEO/FCP.

### 4.2 Otimização de Imagens
Use sempre `<Image />` do `next/image` para otimização automática e lazy loading de assets.

### 4.3 Code Splitting
O Next.js faz isso automaticamente por rota, mas evite importar bibliotecas pesadas (ex: Chart.js, PDF.js, Editores Rich Text) no bundle principal do layout.
Use `dynamic imports` (`next/dynamic`) para carregá-las apenas quando o componente for renderizado na tela.

---

## 5. Web Vitals (Client-side)
Monitore métricas de performance (LCP, CLS, FID/INP).
- Evite Layout Shifts (defina width/height em imagens e skeletons).
- Otimize fontes (use `next/font`).
