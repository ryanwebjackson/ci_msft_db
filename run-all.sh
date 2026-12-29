#!/usr/bin/env bash
set -eo pipefail

source ./start_sqlserver.sh

# Create the project only if it doesn't exist yet
if [ ! -f database/Database.sqlproj ]; then
  source ./02-create-project.sh
fi

source ./03-build-deploy.sh
