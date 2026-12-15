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
      grepInvert:
        /@cattlebirth|@cattlemovement|@cattledeath|@upstreamresilience|@bffupstreamresilience/
    },
    // Each register a cattle birth and report a cattle death feature has its own holding (its
    // @holding tag), and its scenarios share that holding's one draft for the journey, which a hook
    // clears before each scenario (cattle.drafts.hooks.ts). So a feature's scenarios run one at a
    // time, in one worker, while features on different holdings run in parallel
    {
      name: 'chromium-cattle-birth',
      use: { ...devices['Desktop Chrome'] },
      grep: /@cattlebirth/,
      fullyParallel: false,
      // One worker for each birth feature's holding: 22/001, 22/003, 22/004, 22/005, 22/006
      // and 22/007
      workers: 6
    },
    // The report a cattle movement scenarios share one draft on 22/001/0001, which the steps
    // clear in the browser (see cattle.report.a.movement.steps.ts), so they run one at a time
    // in one worker, while everything else still runs in parallel
    {
      name: 'chromium-cattle-movement',
      use: { ...devices['Desktop Chrome'] },
      grep: /@cattlemovement/,
      workers: 1
    },
    // Death has two holdings with both a registered animal and unregistered ear tags (the death
    // BFF's list in lis-dev): 22/001/0001 and 22/002/0002. Two death features share 22/002/0002, so
    // each holding has its own one-worker project: a holding's features run one after the other,
    // and the two holdings run in parallel
    {
      name: 'chromium-cattle-death',
      use: { ...devices['Desktop Chrome'] },
      grep: /@cattledeath/,
      grepInvert: /@holding-22-002-0002/,
      workers: 1
    },
    {
      name: 'chromium-cattle-death-22-002',
      use: { ...devices['Desktop Chrome'] },
      grep: /@cattledeath/,
      grepInvert: /@holding-22-001-0001/,
      workers: 1
    },
    // These two make a service's upstream calls fail, through a proxy on one port, and their scenarios
    // share that service's circuit breakers. So each runs one at a time, and isn't retried, as a retry
    // would start with the circuits the failed attempt left behind. They only call APIs
    {
      name: 'cattle-api-upstream-faults',
      grep: /@upstreamresilience/,
      workers: 1,
      retries: 0
    },
    {
      name: 'home-bff-upstream-faults',
      grep: /@bffupstreamresilience/,
      workers: 1,
      retries: 0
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
