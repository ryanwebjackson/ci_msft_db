dotnet tool install -g Microsoft.SqlPackage
dotnet new install Microsoft.Build.Sql.Templates
dotnet new sqlproj -n Database -o database -tp Sql170

mkdir -p database/Tables
cat > database/Tables/Customer.sql <<'SQL'
CREATE TABLE dbo.Customer
(
    CustomerId INT IDENTITY(1,1) NOT NULL
        CONSTRAINT PK_Customer PRIMARY KEY,
    Name       NVARCHAR(100) NOT NULL,
    CreatedAt  DATETIME2 NOT NULL
        CONSTRAINT DF_Customer_CreatedAt DEFAULT SYSUTCDATETIME()
);
SQL
