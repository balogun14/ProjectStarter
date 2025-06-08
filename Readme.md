---

```markdown
# 🏗️ Clean Architecture Project Bootstrapper

This script automates the creation of a Clean Architecture-style folder and project structure for a C# Web API solution. It works cross-platform on both **Windows (PowerShell)** and **Linux/macOS (Bash)** environments.

---

## 📁 Structure

After running the script, your solution will look like this:

```

<YourProjectName>/
├── src/
│   ├── <ProjectName>.API/
│   ├── <ProjectName>.Application/
│   ├── <ProjectName>.Domain/
│   └── <ProjectName>.Infrastructure/
├── tests/
│   ├── <ProjectName>.UnitTests/
│   └── <ProjectName>.IntegrationTests/
└── <ProjectName>.sln

````

---

## ⚙️ Prerequisites

- [.NET SDK 8.0+](https://dotnet.microsoft.com/en-us/download/dotnet)
- (Optional) [Visual Studio Code](https://code.visualstudio.com/)
- Git Bash / WSL for Linux-like environments on Windows (if using the Bash script)

---

## 🪟 Windows (PowerShell) Setup

### 🔧 Steps

1. Open **PowerShell**.
2. Set execution policy to allow script execution (optional, temporary):

    ```powershell
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
    ```

3. Run the script:

    ```powershell
         # Without MediatR
        .\create-project.ps1 -ProjectName "SchoolManagementSystem"

        # With MediatR
        .\create-project.ps1 -ProjectName "SchoolManagementSystem" -IncludeMediatR

    ```

---

## 🐧 Linux / macOS Setup

### 🔧 Steps

1. Open a terminal.
2. Make the script executable:

    ```bash
    chmod +x create-project.sh
    ```

3. Run the script:

    ```bash
    ./create-project.sh SchoolManagementSystem
    ```

---

## 🚀 Next Steps

Once the solution is generated:

```bash
cd SchoolManagementSystem
dotnet build
code .
````

---

## 📦 What’s Included

* Clean architecture folder structure
* Project references automatically wired
* xUnit test projects
* No HTTPS for simplicity (can be added manually)

---

## 🤝 Contributing

Feel free to modify the scripts to:

* Scaffold sample domain models
* Install common NuGet packages

---

## 🧠 Credits

Inspired by Clean Architecture principles and tailored for scalable C# Web API projects.

---
🔧 Environment

    The Web API runs on port 5000

    PostgreSQL runs on port 5432

    Default DB credentials:

        User: postgres

        Password: postgres

        Database: school_db

You can update the connection string in appsettings.Development.json.