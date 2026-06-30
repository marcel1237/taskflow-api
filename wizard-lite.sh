#!/usr/bin/env bash

set -e

PROJECT_NAME="TaskFlow"
SOLUTION_NAME="TaskFlow"

echo "======================================"
echo " DotNet Project Wizard Lite"
echo "======================================"

echo "[1/8] Criando estrutura base..."

mkdir -p $PROJECT_NAME
cd $PROJECT_NAME

dotnet new sln -n $SOLUTION_NAME

dotnet new webapi -n TaskFlow.Api -o src/TaskFlow.Api

dotnet sln add src/TaskFlow.Api/TaskFlow.Api.csproj

echo "[2/8] Instalando pacotes NuGet..."

cd src/TaskFlow.Api

dotnet add package Microsoft.EntityFrameworkCore
dotnet add package Microsoft.EntityFrameworkCore.SqlServer
dotnet add package Microsoft.EntityFrameworkCore.Design
dotnet add package Swashbuckle.AspNetCore
dotnet add package Microsoft.AspNetCore.Authentication.JwtBearer
dotnet add package BCrypt.Net-Next

cd ../..

echo "[OK] Base criada com sucesso."


echo "[3/8] Criando Models, DTOs e Data layer..."

cd src/TaskFlow.Api

# =========================
# STRUCTURE
# =========================
mkdir -p Models DTOs Data

# =========================
# MODELS
# =========================
cat << 'EOF' > Models/User.cs
namespace TaskFlow.Api.Models;

public class User
{
    public int Id { get; set; }
    public string Username { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
}
EOF

cat << 'EOF' > Models/TaskItem.cs
namespace TaskFlow.Api.Models;

public class TaskItem
{
    public int Id { get; set; }
    public string Title { get; set; } = string.Empty;
    public string? Description { get; set; }
    public bool IsCompleted { get; set; }
}
EOF

# =========================
# DTOs
# =========================
cat << 'EOF' > DTOs/LoginDto.cs
namespace TaskFlow.Api.DTOs;

public class LoginDto
{
    public string Username { get; set; } = string.Empty;
    public string Password { get; set; } = string.Empty;
}
EOF

cat << 'EOF' > DTOs/TaskDto.cs
namespace TaskFlow.Api.DTOs;

public class TaskDto
{
    public string Title { get; set; } = string.Empty;
    public string? Description { get; set; }
}
EOF

# =========================
# DB CONTEXT
# =========================
cat << 'EOF' > Data/AppDbContext.cs
using Microsoft.EntityFrameworkCore;
using TaskFlow.Api.Models;

namespace TaskFlow.Api.Data;

public class AppDbContext : DbContext
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

    public DbSet<User> Users => Set<User>();
    public DbSet<TaskItem> Tasks => Set<TaskItem>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
    }
}
EOF

cd ../..

echo "[OK] Models, DTOs e DbContext criados."


echo "[4/8] Criando Repositories e Services..."

cd src/TaskFlow.Api

# =========================
# STRUCTURE
# =========================
mkdir -p Repositories Services

# =========================
# REPOSITORY INTERFACE
# =========================
cat << 'EOF' > Repositories/ITaskRepository.cs
using TaskFlow.Api.Models;

namespace TaskFlow.Api.Repositories;

public interface ITaskRepository
{
    IEnumerable<TaskItem> GetAll();
    TaskItem? GetById(int id);
    void Add(TaskItem task);
    void Update(TaskItem task);
    void Delete(TaskItem task);
    void Save();
}
EOF

# =========================
# REPOSITORY IMPLEMENTATION
# =========================
cat << 'EOF' > Repositories/TaskRepository.cs
using TaskFlow.Api.Data;
using TaskFlow.Api.Models;

namespace TaskFlow.Api.Repositories;

public class TaskRepository : ITaskRepository
{
    private readonly AppDbContext _context;

    public TaskRepository(AppDbContext context)
    {
        _context = context;
    }

    public IEnumerable<TaskItem> GetAll()
        => _context.Tasks.ToList();

    public TaskItem? GetById(int id)
        => _context.Tasks.FirstOrDefault(x => x.Id == id);

    public void Add(TaskItem task)
        => _context.Tasks.Add(task);

    public void Update(TaskItem task)
        => _context.Tasks.Update(task);

    public void Delete(TaskItem task)
        => _context.Tasks.Remove(task);

    public void Save()
        => _context.SaveChanges();
}
EOF

# =========================
# SERVICE
# =========================
cat << 'EOF' > Services/TaskService.cs
using TaskFlow.Api.Models;
using TaskFlow.Api.Repositories;

namespace TaskFlow.Api.Services;

public class TaskService
{
    private readonly ITaskRepository _repository;

    public TaskService(ITaskRepository repository)
    {
        _repository = repository;
    }

    public IEnumerable<TaskItem> GetAll()
        => _repository.GetAll();

    public TaskItem? GetById(int id)
        => _repository.GetById(id);

    public void Create(TaskItem task)
    {
        _repository.Add(task);
        _repository.Save();
    }

    public void Update(TaskItem task)
    {
        _repository.Update(task);
        _repository.Save();
    }

    public void Delete(TaskItem task)
    {
        _repository.Delete(task);
        _repository.Save();
    }
}
EOF

cd ../..

echo "[OK] Repositories e Services criados."]


echo "[5/8] Configurando autenticação JWT..."

cd src/TaskFlow.Api

# =========================
# STRUCTURE
# =========================
mkdir -p Services/Auth Controllers

# =========================
# JWT SERVICE
# =========================
cat << 'EOF' > Services/Auth/JwtService.cs
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.IdentityModel.Tokens;

namespace TaskFlow.Api.Services.Auth;

public class JwtService
{
    private readonly string _key = "THIS_IS_A_SUPER_SECRET_KEY_CHANGE_IT";

    public string GenerateToken(string username)
    {
        var tokenHandler = new JwtSecurityTokenHandler();
        var key = Encoding.ASCII.GetBytes(_key);

        var tokenDescriptor = new SecurityTokenDescriptor
        {
            Subject = new ClaimsIdentity(new[]
            {
                new Claim(ClaimTypes.Name, username)
            }),
            Expires = DateTime.UtcNow.AddHours(2),
            SigningCredentials = new SigningCredentials(
                new SymmetricSecurityKey(key),
                SecurityAlgorithms.HmacSha256Signature
            )
        };

        var token = tokenHandler.CreateToken(tokenDescriptor);
        return tokenHandler.WriteToken(token);
    }
}
EOF

# =========================
# AUTH SERVICE
# =========================
cat << 'EOF' > Services/Auth/AuthService.cs
using TaskFlow.Api.DTOs;
using TaskFlow.Api.Models;

namespace TaskFlow.Api.Services.Auth;

public class AuthService
{
    private readonly JwtService _jwt;

    // fake user for lite version
    private readonly List<User> _users = new()
    {
        new User
        {
            Id = 1,
            Username = "admin",
            PasswordHash = BCrypt.Net.BCrypt.HashPassword("123")
        }
    };

    public AuthService(JwtService jwt)
    {
        _jwt = jwt;
    }

    public string? Login(LoginDto dto)
    {
        var user = _users.FirstOrDefault(x => x.Username == dto.Username);

        if (user == null)
            return null;

        bool valid = BCrypt.Net.BCrypt.Verify(dto.Password, user.PasswordHash);

        if (!valid)
            return null;

        return _jwt.GenerateToken(user.Username);
    }
}
EOF

# =========================
# AUTH CONTROLLER
# =========================
cat << 'EOF' > Controllers/AuthController.cs
using Microsoft.AspNetCore.Mvc;
using TaskFlow.Api.DTOs;
using TaskFlow.Api.Services.Auth;

namespace TaskFlow.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly AuthService _auth;

    public AuthController(AuthService auth)
    {
        _auth = auth;
    }

    [HttpPost("login")]
    public IActionResult Login(LoginDto dto)
    {
        var token = _auth.Login(dto);

        if (token == null)
            return Unauthorized();

        return Ok(new { token });
    }
}
EOF

cd ../..

echo "[OK] JWT e Auth configurados."


echo "[6/8] Configurando Program.cs e appsettings..."

cd src/TaskFlow.Api

# =========================
# APPSETTINGS
# =========================
cat << 'EOF' > appsettings.json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost,1433;Database=TaskFlowDb;User Id=sa;Password=YourStrong!Passw0rd;TrustServerCertificate=True"
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  },
  "AllowedHosts": "*"
}
EOF

# =========================
# PROGRAM.CS
# =========================
cat << 'EOF' > Program.cs
using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.IdentityModel.Tokens;
using System.Text;
using TaskFlow.Api.Data;
using TaskFlow.Api.Repositories;
using TaskFlow.Api.Services;
using TaskFlow.Api.Services.Auth;

var builder = WebApplication.CreateBuilder(args);

// =========================
// SERVICES
// =========================
builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// DB CONTEXT
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection"))
);

// REPOSITORY + SERVICES
builder.Services.AddScoped<ITaskRepository, TaskRepository>();
builder.Services.AddScoped<TaskService>();

// AUTH SERVICES
builder.Services.AddScoped<JwtService>();
builder.Services.AddScoped<AuthService>();

// =========================
// JWT CONFIG
// =========================
var key = Encoding.ASCII.GetBytes("THIS_IS_A_SUPER_SECRET_KEY_CHANGE_IT");

builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuer = false,
        ValidateAudience = false,
        ValidateIssuerSigningKey = true,
        IssuerSigningKey = new SymmetricSecurityKey(key),
        ClockSkew = TimeSpan.Zero
    };
});

builder.Services.AddAuthorization();

var app = builder.Build();

// =========================
// PIPELINE
// =========================
if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();

app.Run();
EOF

cd ../..

echo "[OK] Program.cs e configuração finalizados."


echo "[7/8] Criando Controllers de Tasks..."

cd src/TaskFlow.Api

# =========================
# CONTROLLER
# =========================
cat << 'EOF' > Controllers/TasksController.cs
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using TaskFlow.Api.Models;
using TaskFlow.Api.Services;

namespace TaskFlow.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class TasksController : ControllerBase
{
    private readonly TaskService _service;

    public TasksController(TaskService service)
    {
        _service = service;
    }

    [HttpGet]
    public IActionResult GetAll()
    {
        return Ok(_service.GetAll());
    }

    [HttpGet("{id}")]
    public IActionResult GetById(int id)
    {
        var task = _service.GetById(id);

        if (task == null)
            return NotFound();

        return Ok(task);
    }

    [HttpPost]
    public IActionResult Create(TaskItem task)
    {
        _service.Create(task);
        return Ok(task);
    }

    [HttpPut("{id}")]
    public IActionResult Update(int id, TaskItem task)
    {
        var existing = _service.GetById(id);

        if (existing == null)
            return NotFound();

        existing.Title = task.Title;
        existing.Description = task.Description;
        existing.IsCompleted = task.IsCompleted;

        _service.Update(existing);

        return Ok(existing);
    }

    [HttpDelete("{id}")]
    public IActionResult Delete(int id)
    {
        var task = _service.GetById(id);

        if (task == null)
            return NotFound();

        _service.Delete(task);

        return NoContent();
    }
}
EOF

cd ../..

echo "[OK] TasksController criado com CRUD completo."


echo "[8/8] Criando Docker, Gitignore e README..."

cd src/TaskFlow.Api

# =========================
# DOCKERFILE
# =========================
cat << 'EOF' > Dockerfile
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /app

COPY . ./
RUN dotnet restore
RUN dotnet publish -c Release -o out

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app

COPY --from=build /app/out .

EXPOSE 8080

ENTRYPOINT ["dotnet", "TaskFlow.Api.dll"]
EOF

# =========================
# DOCKER COMPOSE
# =========================
cat << 'EOF' > docker-compose.yml
version: '3.9'

services:
  db:
    image: mcr.microsoft.com/mssql/server:2022-latest
    environment:
      SA_PASSWORD: "YourStrong!Passw0rd"
      ACCEPT_EULA: "Y"
    ports:
      - "1433:1433"

  api:
    build: .
    ports:
      - "5070:8080"
    depends_on:
      - db
    environment:
      ConnectionStrings__DefaultConnection: "Server=db;Database=TaskFlowDb;User Id=sa;Password=YourStrong!Passw0rd;TrustServerCertificate=True"
EOF

cd ../..

# =========================
# GITIGNORE
# =========================
cat << 'EOF' > .gitignore
bin/
obj/
.vs/
.vscode/
*.user
*.suo
*.db
*.log
appsettings.Development.json
EOF

# =========================
# README
# =========================
cat << 'EOF' > README.md
# 🚀 TaskFlow API

API REST simples gerada pelo **DotNet Project Wizard Lite**

## Tecnologias
- .NET 10
- ASP.NET Core Web API
- Entity Framework Core
- SQL Server
- JWT Authentication
- Swagger
- Docker

## Executar local

```bash
dotnet restore
dotnet run


echo "[9/8] Finalizando setup do projeto..."

cd src/TaskFlow.Api

# =========================
# RESTORE
# =========================
echo "[INFO] Restaurando dependências..."
dotnet restore

# =========================
# BUILD
# =========================
echo "[INFO] Compilando projeto..."
dotnet build

cd ../..

# =========================
# FINAL MESSAGE
# =========================
echo ""
echo "======================================"
echo "  DotNet Project Wizard Lite - DONE"
echo "======================================"
echo ""
echo "✔ Projeto criado com sucesso!"
echo ""
echo "Próximos passos:"
echo ""
echo "cd $PROJECT_NAME/src/TaskFlow.Api"
echo "dotnet run"
echo ""
echo "Swagger:"
echo "http://localhost:5070/swagger"
echo ""
echo "Docker:"
echo "docker-compose up --build"
echo ""
echo "======================================"