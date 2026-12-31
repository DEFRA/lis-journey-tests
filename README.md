lis-journey-tests

A Playwright-based end-to-end and API test suite for the LIS Front and Back office services.  
Tests can be executed locally, in CI (GitHub Actions), or on the CDP Platform using the published Docker image.

- [Local Development](#local-development)
  - [Requirements](#requirements)
    - [Node.js](#nodejs)
    - [Prerequisites](#Prerequisites)
  - [Setup](#setup)
  - [Running tests](#running-tests)
  - [Environment Configuration](#environment-configuration)
  - [Debugging tests](#debugging-tests)
- [Project Structure](#project-structure)
- [Production](#production)
- [Licence](#licence)

## Local Development

### Prerequisites

- **.NET 10 SDK** - [Download](https://dotnet.microsoft.com/download/dotnet/10.0)
- **Docker & Docker Compose** - [Download](https://www.docker.com/products/docker-desktop)
- **Git** LIS Dev (Front and Back office ochestration) - [Download](https://github.com/DEFRA/lis-dev)

#### Node.js

Please install [Node.js](http://nodejs.org/) `>= v22.13.1` and [npm](https://nodejs.org/). You will find it
easier to use the Node Version Manager [nvm](https://github.com/creationix/nvm).

To use the correct version of Node.js for this application, via nvm:

```bash
nvm use
```

### Setup

Install application dependencies:

```bash
npm install
```

Install Playwright browsers:

```bash
npx playwright install
```

### Running tests

Run the full test script for the local environment:

```powershell
$env:ENVIRONMENT = 'local'
npm run test
```

Run the full test script against CDP dev:

```powershell
$env:ENVIRONMENT = 'dev'
npm run test
```

Set `ENVIRONMENT` explicitly before each run, especially when reusing a
terminal: PowerShell keeps the value set for later commands. `npm run test`
installs Playwright browsers, cleans previous reports, regenerates the BDD
tests, then runs Playwright.

For local runs, Playwright starts the `lis-dev` platform and uses the local
hostnames `front-office.lis.defra` and `back-office.lis.defra`. Do not set
`LIS_FRONTOFFICE_BASE_URL` or `LIS_BACKOFFICE_BASE_URL` to a CDP URL for a local
run: those variables override the local hostnames independently of
`ENVIRONMENT`.

For direct CDP runs, keep credentials in a local `.env.dev` file rather than
entering them in the terminal. Create it from the example and fill in the
Front Office user credentials and dev base URLs:

```powershell
Copy-Item .env.dev.example .env.dev
```

`.env.dev` is ignored by Git. The example file contains blank credential
entries; add your dev Back Office URL if needed. Do not put real credentials in
`.env.dev.example` or commit `.env.dev`.

The dev URLs and Front Office credentials are loaded from `.env.dev`.
`ENVIRONMENT=dev` selects that file and the dev authentication flow. In dev
mode, values in `.env.dev` take precedence over existing terminal variables,
so there is no need to clear old URL overrides before a dev run.

Set `ENVIRONMENT` to `local` when switching back to local. Values loaded from
`.env.dev` apply only to that test process and do not persist in the terminal.
Credentials in `.env.dev` can remain there; the local fake-user authentication
flow does not use them.

```powershell
$env:ENVIRONMENT = 'local'
npm run test
```

For Bash, select the environment explicitly for each run:

```bash
ENVIRONMENT=dev npm run test
```

```bash
ENVIRONMENT=local npm run test
```

Run tests in UI mode (interactive):

```bash
npx bddgen
npx playwright test --ui
```

Run a specific feature or scenario:

```bash
npx bddgen
npx playwright test --grep "No CPH holdings"
```

To regenerate the tests each time you save a feature file or step definition, keep this running in another terminal:

```bash
npx bddgen --watch
```

Scenarios that share data, such as a holding's draft, need the same `@lock:name` tag, e.g. `@lock:birth-22-005-0005`. Playwright never runs two scenarios with the same lock at the same time.

### Running tests from VS Code

Install the recommended Microsoft Playwright Test for VS Code extension and use its Testing view. This project uses the Playwright Test runner; `playwright-bdd` generates Playwright test files from the Gherkin feature files.

Generate the Playwright tests before opening the Testing view, and regenerate them after changing feature files or step definitions. Refresh the Testing view after regenerating:

```bash
npx bddgen
```

The generated tests are under `.features-gen/` and are ignored by Git. The VS Code Playwright extension discovers and runs those generated tests using `playwright.config.ts`. The CLI test script runs `bddgen` before starting Playwright.

### Environment Configuration

The test environment is configured via the `ENVIRONMENT` environment variable in `playwright.config.ts`. It is a shell environment variable, not a Playwright CLI option: `npx playwright test --ENV=dev` does not select dev.

- `local` (default): Starts the `lis-dev` platform and runs against its local hostnames. Loads `.env.docker` for the lis-dev API addresses and public local-dev API keys, and seeds the local ear tags before the run. Use it for the API tests too: the `@localonly` tests only run here.
- `docker`: Used by the journey-tests Docker container to run against the `lis-dev` platform on the shared Docker network. This is the mode used by the GitHub Actions journey-test workflow; it does not mean the deployed CDP dev environment.
- `dev`: Loads `.env.dev` and uses the dev authentication flow to target CDP. The local `.env.dev` file supplies the Front Office URL and credentials; provide the Back Office URL there if needed.

For VS Code runs, environment variables can be provided through the Playwright extension's `playwright.env` setting or the relevant local env file. VS Code settings are not automatically inherited by commands run in a separate terminal; set `ENVIRONMENT` in that terminal when using the CLI.

### Debugging tests

Run tests in debug mode:

```bash
npx playwright test --debug
```

Run tests with Playwright Inspector:

```bash
npx playwright test --headed
```

View test reports:

```bash
npx playwright show-report
```

## Project Structure

```
tests/
├── features               # API tests
│   ├── front-office/      # All frontend related tests
│   |── back-office/       # All backend related tests
│   ├── support/           # Test support and setup
│   └── step-definitions/  # Step definition classes
├── fixtures/              # Playwright test fixtures
├── types/                 # TypeScript type definitions
└── utils/                 # Utility functions and constants
```

## Production

### Running the tests

Tests are run from the CDP-Portal under the Test Suites section. Before any changes can be run, a new docker image must be built, this will happen automatically when a pull request is merged into the `main` branch.
You can check the progress of the build under the actions section of this repository. Builds typically take around 1-2 minutes.

The results of the test run are made available in the portal.

### Test Reports

Test reports is generated in the following format:

- **HTML Report**: `allure-report` - Interactive HTML report
- **JSON Report**: `allure-results` - Machine-readable test results
- **Console Output**: Real-time test execution output

View the HTML report:

```bash
npx playwright show-report
```

## Running on the CDP Platform

The CDP Platform runs the published Docker image of this test suite.

**How it works**

- A new Docker image is built and published automatically when changes are merged into main.
- CDP Portal always runs the latest published image.
- CDP injects environment variables:
  - PROFILE (optional test filter)
  - ENVIRONMENT (dev/test/perf-test)
- The container runs `entrypoint.sh`, which:
  - generates Playwright tests from Gherkin feature files with `playwright-bdd`
  - executes the generated tests with the Playwright Test runner
  - generates `allure-results/`
  - builds the Allure HTML report (`allure-report/`)
  - publishes the report via `./bin/publish-tests.sh` to S3.
- CDP Portal displays the final HTML report

### Requirements for CDP

The Docker image must be published via `.github/workflows/publish.yml`.

`entrypoint.sh` must exit with:

- 0 on success
- non-zero on failure

`./bin/publish-tests.sh` must upload the Allure HTML report to S3.

### Running the Test Suite via GitHub Workflow

You can also run the test suite directly from GitHub using the composite action in:

```
Code
./run-journey-tests/action.yml
```

This runs Playwright without Docker, using CDP environment variables if provided.

Useful for:

- smoke testing
- running against dev/test environments
- debugging failures outside CDP Portal

## Running on GitHub

CI runs the test suite inside Docker using docker compose.
Reports are mounted out of the container and uploaded as artifacts.

CI uploads:

- allure-results/ (raw Allure data)
- playwright-report/html/ (Playwright HTML report)
- ctrf-report (A merged CTRF JSON formatted report for Github Actions)
- docker-logs (Docker related logs)

CI does not generate the Allure HTML report (allure-report/), because the entrypoint intentionally skips publishing when GITHUB_ACTIONS=true.

## Platform Orchestration (`lis-dev docker compose`)

The test suite includes a helper script located at:

`bin/platform.sh`

```

This script provides a consistent way to start and stop the **local/docker LIS platform**, including:

- shared infrastructure (LocalStack, Redis, PostgreSQL, etc.)
- back office service (`lis-hubs-back-office`)
- front office service (`lis-hubs-front-office`)

It is used in **local development**, **GitHub Actions CI**, and **CDP‑style local simulation**.

---

### How `platform.sh` Works

The script:

1. Resolves paths to:
   - `lis-dev` (infra, back-office and front-office)
2. Ensures the shared Docker network `lis-dev` exists
3. Checks that every path the compose stack reads from disk exists (it runs from published
   images and needs nothing from the other lis-* repos, so they are not cloned)
4. Adds the /etc/hosts entries for the local domain names (lis-dev's `.scripts/setup-hosts.sh`;
   prompts for sudo when the entries need changing)
5. Ensures certificates are setup for TLS
6. Starts or stops:
   - shared infra
   - back-office
   - front-office

---
```

### Commands

Start the lis-dev platform:

```bash
./bin/platform.sh up
```

Stop the lis-dev platform:

```bash
./bin/platform.sh down
```

`bin/platform.sh` provides a **unified orchestration layer** for local and CI environments:

- Ensures consistent Docker networking
- Ensures correct override files
- Starts back-office, front-office, and shared infra
- Makes local and CI environments match
- Not used by CDP Portal (which runs the Docker image directly)

This gives you:

- Local parity with CI
- CI parity with CDP
- Predictable, reproducible test environments

### How lis-dev Behaves in Each Environment

#### Local Development

When running locally:

The script starts:

- Local Nuget Server
- Mock Defra CI and Entra ID
- Caddy
- Back and front office Redis
- Local NPM server
- Back Office (lis-hubs-back-office-1)
- Front Office (lis-hubs-front-office-1)

Uses `docker-compose.yml` unless an override is provided.

Ensures the `lis-dev` Docker network exists.

Allows you to run tests against a fully local LIS Service.

Typical workflow:

```
./bin/platform.sh up
npm run test
./bin/platform.sh down
```

lis-dev starts with no ear tags in the Cattle API database, so the register a cattle birth
journey has no unallocated ear tags to pick. Every local run (`ENVIRONMENT=local`, the default)
seeds the test ear tags and resets their statuses once lis-dev is up, through Playwright's global
setup (`tests/global.setup.ts`). Runs against dev or CDP never seed. The tags and their statuses
are listed at the top of `bin/seed-local-eartags.sql`. To seed them without running the tests,
for example to try the journey by hand:

```
npm run seed:local-eartags
```

####GitHub Actions (CI)

In CI:

- CI=true is set automatically
- The scripts run in exactly the same way as they run locally for parity

This ensures:

- deterministic builds
- no local-only overrides
- correct networking
- correct environment variables
- reproducible test runs

CI uses the script to start:

- shared infra
- back-office
- front-office

Then the test suite runs inside Docker.

After the run, CI calls:

```
./bin/platform.sh down
```

to clean up.

#### CDP Platform

Important:

The CDP Platform **does NOT** use `./bin/platform.sh`.

CDP Portal runs the **published Docker image** of the test suite directly:

```
docker run <image>
```

## Licence

THIS INFORMATION IS LICENSED UNDER THE CONDITIONS OF THE OPEN GOVERNMENT LICENCE found at:

<http://www.nationalarchives.gov.uk/doc/open-government-licence/version/3>

The following attribution statement MUST be cited in your products and applications when using this information.

> Contains public sector information licensed under the Open Government licence v3

### About the licence

The Open Government Licence (OGL) was developed by the Controller of Her Majesty's Stationery Office (HMSO) to enable
information providers in the public sector to license the use and re-use of their information under a common open
licence.

It is designed to encourage use and re-use of information freely and flexibly, with only a few conditions.
