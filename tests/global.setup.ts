import { readFileSync } from 'node:fs'
import { withLisDevDatabase } from './utils/lis.dev.database'

// Runs once before every local run, after lis-dev is up (playwright.config.ts only sets it
// for ENVIRONMENT=local, so dev and CDP runs never touch a database).
// Clears the births sent by earlier runs, seeds the lis-dev Cattle API database with the test ear
// tags and resets their statuses, so every run starts with the same unallocated ear tags and the
// same cattle on each holding (see bin/seed-local-eartags.sql).
// It connects to lis-dev's Postgres directly (LIS_DEV_POSTGRES_URL in .env.docker) rather
// than running docker, so it doesn't depend on which programs are on the PATH
export default async function globalSetup(): Promise<void> {
  await withLisDevDatabase((client) =>
    client.query(readFileSync('bin/seed-local-eartags.sql', 'utf8'))
  )
}
