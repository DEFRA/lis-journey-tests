import { readFileSync } from 'node:fs'
import { Client } from 'pg'

// Runs once before every local run, after lis-dev is up (playwright.config.ts only sets it
// for ENVIRONMENT=local, so dev and CDP runs never touch a database).
// Seeds the lis-dev Cattle API database with the test ear tags and resets their statuses,
// so every run starts with the same unallocated ear tags (see bin/seed-local-eartags.sql).
// It connects to lis-dev's Postgres directly (LIS_DEV_POSTGRES_URL in .env.docker) rather
// than running docker, so it doesn't depend on which programs are on the PATH
export default async function globalSetup(): Promise<void> {
  const connectionString = process.env.LIS_DEV_POSTGRES_URL
  if (!connectionString) {
    throw new Error(
      'LIS_DEV_POSTGRES_URL is not set: local runs read it from .env.docker'
    )
  }

  const client = new Client({ connectionString })
  await client.connect()
  try {
    await client.query(readFileSync('bin/seed-local-eartags.sql', 'utf8'))
  } finally {
    await client.end()
  }
}
