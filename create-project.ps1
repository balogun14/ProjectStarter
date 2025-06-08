param(
    [string]$ProjectName = "SchoolManagementSystem",
    [switch]$IncludeMediatR = $false
)

$srcDir = "src"
$testsDir = "tests"
$solutionDir = $ProjectName

Write-Host "📁 Creating project folders..."
New-Item -ItemType Directory -Force -Path "$solutionDir\$srcDir"
New-Item -ItemType Directory -Force -Path "$solutionDir\$testsDir"

Set-Location $solutionDir

Write-Host "🧠 Creating solution..."
dotnet new sln -n $ProjectName

Write-Host "🔧 Creating projects..."
dotnet new webapi -n "$ProjectName.API" -o "$srcDir\$ProjectName.API" --no-https
dotnet new classlib -n "$ProjectName.Application" -o "$srcDir\$ProjectName.Application"
dotnet new classlib -n "$ProjectName.Domain" -o "$srcDir\$ProjectName.Domain"
dotnet new classlib -n "$ProjectName.Infrastructure" -o "$srcDir\$ProjectName.Infrastructure"
dotnet new xunit -n "$ProjectName.UnitTests" -o "$testsDir\$ProjectName.UnitTests"
dotnet new xunit -n "$ProjectName.IntegrationTests" -o "$testsDir\$ProjectName.IntegrationTests"

Write-Host "🔗 Adding projects to solution..."
dotnet sln add "$srcDir\$ProjectName.API\$ProjectName.API.csproj"
dotnet sln add "$srcDir\$ProjectName.Application\$ProjectName.Application.csproj"
dotnet sln add "$srcDir\$ProjectName.Domain\$ProjectName.Domain.csproj"
dotnet sln add "$srcDir\$ProjectName.Infrastructure\$ProjectName.Infrastructure.csproj"
dotnet sln add "$testsDir\$ProjectName.UnitTests\$ProjectName.UnitTests.csproj"
dotnet sln add "$testsDir\$ProjectName.IntegrationTests\$ProjectName.IntegrationTests.csproj"

Write-Host "🔁 Adding references between projects..."
dotnet add "$srcDir\$ProjectName.Application\$ProjectName.Application.csproj" reference "$srcDir\$ProjectName.Domain\$ProjectName.Domain.csproj"
dotnet add "$srcDir\$ProjectName.Infrastructure\$ProjectName.Infrastructure.csproj" reference "$srcDir\$ProjectName.Application\$ProjectName.Application.csproj"
dotnet add "$srcDir\$ProjectName.Infrastructure\$ProjectName.Infrastructure.csproj" reference "$srcDir\$ProjectName.Domain\$ProjectName.Domain.csproj"
dotnet add "$srcDir\$ProjectName.API\$ProjectName.API.csproj" reference "$srcDir\$ProjectName.Application\$ProjectName.Application.csproj"
dotnet add "$srcDir\$ProjectName.API\$ProjectName.API.csproj" reference "$srcDir\$ProjectName.Infrastructure\$ProjectName.Infrastructure.csproj"

Write-Host "📦 Installing NuGet packages..."

# PostgreSQL EF Core
dotnet add "$srcDir\$ProjectName.Infrastructure\$ProjectName.Infrastructure.csproj" package Npgsql.EntityFrameworkCore.PostgreSQL
dotnet add "$srcDir\$ProjectName.Infrastructure\$ProjectName.Infrastructure.csproj" package Microsoft.EntityFrameworkCore.Design

# API Layer
dotnet add "$srcDir\$ProjectName.API\$ProjectName.API.csproj" package Microsoft.EntityFrameworkCore
dotnet add "$srcDir\$ProjectName.API\$ProjectName.API.csproj" package Swashbuckle.AspNetCore
dotnet add "$srcDir\$ProjectName.API\$ProjectName.API.csproj" package FluentValidation.AspNetCore



Write-Host "🐳 Generating Docker support..."

# Dockerfile
$dockerfilePath = "$srcDir\$ProjectName.API\Dockerfile"
@"
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 80

FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src
COPY . .
RUN dotnet restore "$srcDir/$ProjectName.API/$ProjectName.API.csproj"
RUN dotnet publish "$srcDir/$ProjectName.API/$ProjectName.API.csproj" -c Release -o /app/publish

FROM base AS final
WORKDIR /app
COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "$ProjectName.API.dll"]
"@ | Set-Content $dockerfilePath

# docker-compose.yml
$composePath = "docker-compose.yml"
@"
version: '3.8'

services:
  api:
    build:
      context: .
      dockerfile: $srcDir/$ProjectName.API/Dockerfile
    ports:
      - "5000:80"
    environment:
      - ASPNETCORE_ENVIRONMENT=Development
      - ConnectionStrings__DefaultConnection=Host=db;Database=school_db;Username=postgres;Password=postgres
    depends_on:
      - db

  db:
    image: postgres:15
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: school_db
    ports:
      - "5432:5432"
"@ | Set-Content $composePath

Write-Host "✅ Done! Project scaffolded with Docker and NuGet dependencies."

Write-Host "`n👉 To build and run the app:"
Write-Host "   cd $ProjectName"
Write-Host "   dotnet build"
Write-Host "   docker-compose up --build"
