import { execFileSync } from 'node:child_process'
import { readFileSync } from 'node:fs'

// Runs once before every local run, after lis-dev is up (playwright.config.ts only sets it
// for ENVIRONMENT=local, so dev and CDP runs never touch a database).
// Seeds the lis-dev Cattle API database with the test ear tags and resets their statuses,
// so every run starts with the same unallocated ear tags (see bin/seed-local-eartags.sql)
export default function globalSetup(): void {
  execFileSync(
    'docker',
    [
      'exec',
      '-i',
      'lis-dev-postgres-1',
      'psql',
      '--quiet',
      '-U',
      'lis_api_cattle_ddl',
      '-d',
      'lis_cattle',
      '-v',
      'ON_ERROR_STOP=1'
    ],
    {
      input: readFileSync('bin/seed-local-eartags.sql'),
      stdio: ['pipe', 'ignore', 'inherit']
    }
  )
}
