#!/usr/bin/env bash
set -eo pipefail

source ./start_sqlserver.sh

# Create the project only if it doesn't exist yet
if [ ! -f database/Database.sqlproj ]; then
  source ./create_project.sh
fi

source ./build_and_deploy.sh
