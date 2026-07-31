#!/usr/bin/env bash
set -euo pipefail

read -r -p "Type DESTROY to remove the environment: " confirmation
if [[ "$confirmation" != "DESTROY" ]]; then
  echo "Cancelled."
  exit 0
fi

terraform destroy
