# 🚀 TaskFlow API

Uma API REST desenvolvida com **ASP.NET Core** para gerenciamento de tarefas, seguindo boas práticas de arquitetura em camadas, autenticação JWT e persistência de dados utilizando Entity Framework Core.

> Projeto desenvolvido para estudo de desenvolvimento backend com .NET, APIs REST e arquitetura moderna.

---

# 📚 Tecnologias

- .NET 10
- ASP.NET Core Web API
- Entity Framework Core
- SQL Server
- JWT Authentication
- Swagger / OpenAPI
- Dependency Injection
- Repository Pattern
- Service Layer
- Docker (em desenvolvimento)
- Git
- GitHub

---

# 🏗 Arquitetura

O projeto foi organizado em camadas para facilitar manutenção e evolução.

```
TaskFlow.Api
│
├── Controllers
├── Data
├── DTOs
├── Models
├── Repositories
├── Services
├── Properties
│
├── Program.cs
├── appsettings.json
└── TaskFlow.Api.csproj
```

---

# ✨ Funcionalidades

- Cadastro de tarefas
- Consulta de tarefas
- Atualização de tarefas
- Exclusão de tarefas
- Autenticação JWT
- Documentação automática com Swagger
- Persistência utilizando Entity Framework Core

---

# 📦 Tecnologias Utilizadas

| Tecnologia | Descrição |
|------------|-----------|
| ASP.NET Core | Framework Web |
| Entity Framework Core | ORM |
| SQL Server | Banco de Dados |
| Swagger | Documentação da API |
| JWT | Autenticação |
| Git | Versionamento |

---

# 🔐 Autenticação

A API utiliza **JSON Web Token (JWT)** para autenticação.

Fluxo:

```
Login
     │
     ▼
Geração do Token JWT
     │
     ▼
Bearer Token
     │
     ▼
Endpoints protegidos
```

---

# 📋 Endpoints

## Autenticação

```
POST /api/auth/login
```

---

## Tarefas

### Listar

```
GET /api/tasks
```

### Buscar

```
GET /api/tasks/{id}
```

### Criar

```
POST /api/tasks
```

### Atualizar

```
PUT /api/tasks/{id}
```

### Excluir

```
DELETE /api/tasks/{id}
```

---

# 🗄 Banco de Dados

O projeto utiliza **Entity Framework Core**.

Após configurar a connection string:

```bash
dotnet ef database update
```

---

# ▶ Executando

Clone o projeto

```bash
git clone https://github.com/SEU_USUARIO/TaskFlow.Api.git
```

Entre na pasta

```bash
cd TaskFlow.Api
```

Restaure os pacotes

```bash
dotnet restore
```

Compile

```bash
dotnet build
```

Execute

```bash
dotnet run
```

---

# 📖 Swagger

Após iniciar a aplicação:

```
http://localhost:5070/swagger/index.html
```

---

# 📂 Estrutura

```
Controllers/
│
├── AuthController.cs
└── TasksController.cs

Repositories/
│
└── TaskRepository.cs

Services/
│
└── TaskService.cs

Data/
│
└── AppDbContext.cs

Models/
│
├── TaskItem.cs
└── User.cs

DTOs/
│
├── LoginDto.cs
├── TaskCreateDto.cs
└── TaskUpdateDto.cs
```

---

# 🔄 Fluxo da Aplicação

```
Cliente

     │

     ▼

Controller

     │

     ▼

Service

     │

     ▼

Repository

     │

     ▼

Entity Framework Core

     │

     ▼

SQL Server
```

---

# 🎯 Objetivos do Projeto

- Praticar desenvolvimento Backend com .NET
- Construção de APIs REST
- Organização em camadas
- Boas práticas de desenvolvimento
- Entity Framework Core
- Autenticação JWT
- Versionamento com Git
- Documentação de APIs

---

# 🚀 Próximas Melhorias

- [ ] Refresh Token
- [ ] Docker Compose
- [ ] Testes Unitários
- [ ] Testes de Integração
- [ ] FluentValidation
- [ ] AutoMapper
- [ ] Logging com Serilog
- [ ] Health Checks
- [ ] Paginação
- [ ] Filtros
- [ ] Cache
- [ ] Rate Limiting
- [ ] CI/CD com GitHub Actions
- [ ] Deploy em Azure

---

# 🧪 Status

✅ Em desenvolvimento

---

# 👨‍💻 Autor

**Marcel**

Backend Developer (.NET)

GitHub:

```
https://github.com/SEU_USUARIO
```

---

# 📄 Licença

Este projeto é distribuído sob a licença MIT.

---

## ⭐ Se este projeto foi útil para você

Considere deixar uma ⭐ no repositório.
## Como rodar

```bash
dotnet restore
dotnet run

# =========================
# Limpar build
# =========================
dotnet clean
dotnet build

# =========================
#  BUILD LIMPO FINAL
# =========================
dotnet clean
dotnet build
dotnet run

# =========================
#  BUILD + RUN DOCKER
# =========================
docker compose down -v
docker compose up --build

