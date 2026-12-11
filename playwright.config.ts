import * as dotenv from 'dotenv'
import * as fs from 'node:fs'
import { defineConfig, devices } from '@playwright/test'
import { defineBddConfig } from 'playwright-bdd'
import { ReporterDescription } from 'playwright/test'

const serverTimeout = 5 * 60 * 1000
// Set Environment
const ENV = process.env.ENVIRONMENT ?? 'local'
const isLocal = ENV === 'local'

// Local and docker runs both use the lis-dev stack, so they share .env.docker: its addresses and
// the public local-dev API keys. Without them, local runs had no API keys for the API tests and
// the birth draft hook
const envFiles: Record<string, string> = {
  local: '.env.docker',
  docker: '.env.docker',
  dev: '.env.dev'
}
const envFile = envFiles[ENV] ?? '.env'

if (fs.existsSync(envFile)) {
  dotenv.config({ path: envFile, override: ENV === 'dev' })
}

// Read values from environment variables
const frontOfficeUrl =
  process.env.LIS_FRONTOFFICE_BASE_URL || 'https://front-office.lis.defra'
const backOfficeUrl =
  process.env.LIS_BACKOFFICE_BASE_URL || 'https://back-office.lis.defra'
const isCDPEnvironment = ENV === 'dev' || ENV === 'test'

process.env.isLocal = isLocal.toString()
process.env.frontOfficeUrl = frontOfficeUrl
process.env.backOfficeUrl = backOfficeUrl
process.env.isCDPEnvironment = isCDPEnvironment.toString()

// Allure adds to allure-results on every run and never clears it, so remove
// the previous run's results here. Workers load this config too, so only do
// it in the main process (workers have TEST_WORKER_INDEX set).
if (!process.env.TEST_WORKER_INDEX) {
  fs.rmSync('allure-results', { recursive: true, force: true })
}

const reporters: ReporterDescription[] = [
  ['list'], // CLI console output
  [
    'html',
    {
      outputFolder: 'playwright-report/html',
      open: isCDPEnvironment ? 'never' : 'on-failure'
    }
  ],
  ['json', { outputFile: 'playwright-report/results.json' }],
  ['allure-playwright', { reportDir: 'allure-report' }]
]

// Enable GitHub reporter ONLY inside GitHub Actions runner
if (process.env.GITHUB_ACTIONS === 'true') {
  reporters.push([
    'playwright-ctrf-json-reporter',
    {
      outputDir: 'playwright-report', // Optional: Output directory path. Defaults to '.' (project root).
      screenshot: true, // Optional: Include screenshots in the report. Defaults to 'false'.
      testType: 'Journey tests', // Optional: Specify the test type (e.g., 'api', 'e2e'). Defaults to 'e2e'.
      buildName: 'LIS Journey Tests Build' // Optional: Specify the build name.
    }
  ])
}

const testDir = defineBddConfig({
  features: 'tests/features/**/*.feature',
  steps: ['tests/step-definitions/**/*.ts', 'tests/fixtures/**/*.fixture.ts']
})

const isGitHubActions = process.env.GITHUB_ACTIONS === 'true'
const prototypeSpecs =
  '**/tests/features/front-office/cattle-prototype/**/*.feature.spec.js'

const testIgnore: string[] = []
// The prototype suite is opt-in: a CDP run with no profile skips it, so
// nobody gets false negatives from it by accident. Choosing a profile
// (PROFILE becomes --grep in entrypoint.sh) brings it back.
if (isGitHubActions || (isCDPEnvironment && !process.env.PROFILE)) {
  testIgnore.push(prototypeSpecs)
}

export default defineConfig({
  testDir,
  testIgnore,
  /* Local runs only: seed the lis-dev database with test ear tags once lis-dev is up */
  globalSetup: isLocal ? './tests/global.setup.ts' : undefined,
  /* Run tests in files in parallel */
  fullyParallel: true,
  /* Fail the build on CI if you accidentally left test.only in the source code. */
  forbidOnly: !!process.env.CI,
  /* Retry on CI only */
  retries: process.env.CI ? 2 : 1,
  /* Opt out of parallel tests on CI. */
  workers: process.env.CI ? 1 : undefined,
  /* Reporter to use. See https://playwright.dev/docs/test-reporters */
  reporter: reporters,
  /* Shared settings for all the projects below. See https://playwright.dev/docs/api/class-testoptions. */
  use: {
    /* Base URL to use in actions like `await page.goto('')`. */
    baseURL: frontOfficeUrl,
    screenshot: 'only-on-failure',
    /* Collect trace when retrying the failed test. See https://playwright.dev/docs/trace-viewer */
    trace: 'retain-on-failure',
    video: 'retain-on-failure',
    ignoreHTTPSErrors: true
  },

  /* Configure projects for major browsers */
  projects: [
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'] },
      grepInvert: /@cattlebirth|@cattledeath/
    },
    // The register a cattle birth scenarios all share one draft on the same holding, and so do
    // the report a cattle death scenarios. A hook clears the draft before each scenario
    // (cattle.drafts.hooks.ts). One worker per journey runs its scenarios one at a time,
    // while everything else still runs in parallel
    {
      name: 'chromium-cattle-birth',
      use: { ...devices['Desktop Chrome'] },
      grep: /@cattlebirth/,
      workers: 1
    },
    {
      name: 'chromium-cattle-death',
      use: { ...devices['Desktop Chrome'] },
      grep: /@cattledeath/,
      workers: 1
    }

    /* Test against mobile viewports. */
    // {
    //   name: 'Mobile Chrome',
    //   use: { ...devices['Pixel 5'] },
    // },
    // {
    //   name: 'Mobile Safari',
    //   use: { ...devices['iPhone 12'] },
    // },

    /* Test against branded browsers. */
    // {
    //   name: 'Microsoft Edge',
    //   use: { ...devices['Desktop Edge'], channel: 'msedge' },
    // },
    // {
    //   name: 'Google Chrome',
    //   use: { ...devices['Desktop Chrome'], channel: 'chrome' },
    // },
  ],

  /* Run your local dev server before starting the tests if we are in a local development environment */
  webServer: isLocal
    ? [
        {
          name: 'lis-dev',
          command: 'bin/platform.sh up',
          gracefulShutdown: { signal: 'SIGTERM', timeout: serverTimeout },
          url: 'https://front-office.lis.defra/health',
          reuseExistingServer: !process.env.CI,
          timeout: serverTimeout,
          ignoreHTTPSErrors: true
        }
      ]
    : []
})
