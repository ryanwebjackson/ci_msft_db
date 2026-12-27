# Continuous Integration for SQL Server and Entity Framework Core schema changes

A plan for versioning a database schema in source control and validating it on every change.

*Rough outline, updated December 2026. The pipeline is not implemented yet.*

## Target stack

| Area | Choice |
|---|---|
| Runtime | .NET 10 (LTS) |
| Data access | EF Core 10 |
| Database | SQL Server 2025 |
| Schema as code | SDK-style SQL project (`Microsoft.Build.Sql`) |
| Schema tooling | SqlPackage |
| CI | Azure DevOps Pipelines |

.NET 11 and EF Core 11 are newer, but .NET 11 is a standard-term release. This plan uses the long-term support release.

## Plan

1. **Extract the existing schema** from the command line.

   ```bash
   dotnet tool install -g Microsoft.SqlPackage
   sqlpackage /Action:Extract /TargetFile:database \
     /SourceConnectionString:"<connection-string>" \
     /p:ExtractTarget=SchemaObjectType
   ```

2. **Create the SQL project** around the extracted files.

   ```bash
   dotnet new install Microsoft.Build.Sql.Templates
   dotnet new sqlproj -n Database -o database -tp Sql170
   ```

3. **Commit schema changes with the related application code.**

4. **Build the schema in CI.** This validates object references and produces a `.dacpac`.

   ```bash
   dotnet build database/Database.sqlproj -c Release
   ```

5. **Deploy to a temporary database**, using a SQL Server 2025 container (`mcr.microsoft.com/mssql/server:2025-latest`).

   ```bash
   sqlpackage /Action:Publish \
     /SourceFile:database/bin/Release/Database.dacpac \
     /TargetConnectionString:"<ci-connection-string>"
   ```

6. **Scaffold the EF Core model** from that database. The application project needs the `Microsoft.EntityFrameworkCore.Design` package.

   ```bash
   dotnet tool install -g dotnet-ef --version "10.*"
   dotnet ef dbcontext scaffold "<ci-connection-string>" \
     Microsoft.EntityFrameworkCore.SqlServer \
     --project src/App --output-dir Models \
     --context AppDbContext --no-onconfiguring --force
   ```

7. **Build and test** the application with `dotnet build` and `dotnet test`.

8. **Remove the temporary database container**, even if an earlier step fails.

## Notes

- The SQL project is the source of truth for the schema. Don't also manage the same objects with EF Core migrations.
- Keep hand-written model code in separate partial classes, because scaffolding overwrites generated files.
- Store connection strings and passwords as secret pipeline variables, never in the repository.

## Changes from the 2015 outline

| Then | Now |
|---|---|
| Visual Studio Online / TFS | Azure DevOps Services / Server |
| SSMS or ordered scripts | SQL project and SqlPackage |
| EdmGen.exe and EDMX | EF Core scaffolding |
| T4 build step | Not required by default |
