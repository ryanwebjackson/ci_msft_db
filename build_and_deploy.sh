dotnet build database/Database.sqlproj -c Release

sqlpackage /Action:Publish \
  /SourceFile:database/bin/Release/Database.dacpac \
  /TargetConnectionString:"Server=localhost,1433;Database=AppDb;User Id=sa;Password=$SA_PASSWORD;TrustServerCertificate=True"
