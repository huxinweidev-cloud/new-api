#!/usr/bin/env bash
# Read-only CI jobs only. Never supply repository write credentials to builds.
set -euo pipefail
cd "$(dirname "$0")/.."
(
  cd web
  bun install --frozen-lockfile
  bun run typecheck
  bun run build
  node node_modules/vitest/vitest.mjs run --maxWorkers=2 \
    src/lib/auth-session.test.ts src/features/auth/lib/ src/features/security/__tests__/
)
export GOWORK=off
go build ./...
(cd relaykit && go build ./...)
go test -p=2 ./controller ./middleware ./service -run 'Auth|Session|Login' -count=1
