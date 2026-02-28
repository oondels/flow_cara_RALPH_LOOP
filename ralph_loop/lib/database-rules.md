# Database Engineering Standards & Conventions (Flow Care)

Este documento define os padrões de persistência de dados para o projeto **Flow Care** (PostgreSQL + TypeORM).

---

## 1. Princípios Fundamentais (TypeORM)

### 1.1 Stack Tecnológico
* **ORM:** TypeORM é o padrão oficial.
* **Padrão de Acesso:** Utilize **Repository Pattern**.
  - Evite lógica de banco diretamente nos Controllers.
  - Injete Repositórios nos Services.

### 1.2 Migrations Obrigatórias
* **Nunca** altere o banco manualmente.
* Use o CLI do TypeORM para gerar e rodar migrations.
* Sincronize o schema (`synchronize: true`) APENAS em desenvolvimento local (`NODE_ENV=development`). Em produção, use `migration:run`.

---

## 2. Modelagem de Entidades

### 2.1 Decorators e Classes
* Use Classes TypeScript anotadas com `@Entity()`, `@Column()`, etc.
* Defina relações explicitamente (`@OneToMany`, `@ManyToOne`, `@ManyToMany`).
* Use `cascade: true` com cautela.

### 2.2 Integridade Referencial
* **Foreign Keys:** OBRIGATÓRIAS para garantir consistência. Use os decorators de relação do TypeORM para gerá-las.
* **Constraints:** Use constraints de banco (`unique`, `nullable: false`) sempre que a regra de negócio exigir.

### 2.3 Tipos de Dados (PostgreSQL)
* IDs: Use `uuid` (`@PrimaryGeneratedColumn('uuid')`) para evitar enumeração de ids públicos, ou `increment` se performance for crítica e id for interno.
* Datas: Use `timestamp with time zone`.
* JSON: Use `jsonb` para dados flexíveis, mas evite abusar (prefira colunas estruturadas).

---

## 3. Performance e Consultas

### 3.1 Fetch Strategies
* **Eager Loading:** EVITE `eager: true` em relações que podem crescer indefinidamente.
* Use `relations: []` ou `QueryBuilder` no repositório para carregar dados necessários sob demanda.

### 3.2 Índices
* Crie índices (`@Index`) em colunas usadas frequentemente em filtros (`WHERE`), ordenação (`ORDER BY`) e junções estrangeiras.

### 3.3 QueryBuilder vs Repository API
* Use a API simples (`find`, `findOne`, `save`) para operações CRUD básicas.
* Use `createQueryBuilder` para relatórios complexos, agregações ou performance crítica.

---

## 4. Segurança

### 4.1 SQL Injection
* O TypeORM sanitiza automaticamente parâmetros em métodos `find` e `QueryBuilder` (se usar `setParameter`).
* **Cuidado com Raw SQL:** Se precisar usar `.query()` ou `testes manuais`, garanta que os parâmetros não sejam concatenados.

---

## 5. Exemplo de Entidade Padrão

```typescript
@Entity('users')
export class User {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ length: 100 })
  name: string;

  @Column({ unique: true })
  email: string;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  // Relações...
}
```
