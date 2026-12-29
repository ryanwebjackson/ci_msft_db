read -rsp "Choose a strong SA password: " SA_PASSWORD; echo
export SA_PASSWORD

docker run -d --name sqlci -p 1433:1433 \
  -e ACCEPT_EULA=Y -e MSSQL_SA_PASSWORD="$SA_PASSWORD" \
  mcr.microsoft.com/mssql/server:2025-latest

for i in {1..30}; do
  docker exec sqlci /opt/mssql-tools18/bin/sqlcmd -C \
    -S localhost -U sa -P "$SA_PASSWORD" -Q "SELECT 1" \
    >/dev/null 2>&1 && echo "Ready" && break
  sleep 2
done
