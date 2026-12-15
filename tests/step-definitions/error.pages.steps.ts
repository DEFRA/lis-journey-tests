import { expect } from '@playwright/test'
import { When, Then } from '../fixtures/test.fixture'

// Steps for the error pages the MVP front ends share (from @defra/lis-infra-ui-services).
// The front office address (https://front-office.lis.defra) goes through a proxy that answers a
// malformed address itself with a plain "400 Bad Request", so these steps open each cattle front
// end on its own lis-dev port instead. That only works against a local lis-dev stack.
// The *_APP_BASE_URL variables can override the ports if lis-dev changes them.
const cattleFrontEnds: Record<string, string | undefined> = {
  home: process.env.LIS_CATTLE_HOME_APP_BASE_URL ?? 'http://localhost:3221',
  death: process.env.LIS_CATTLE_DEATH_APP_BASE_URL ?? 'http://localhost:3207',
  register:
    process.env.LIS_CATTLE_REGISTER_APP_BASE_URL ?? 'http://localhost:3201'
}

// %E0%A4 is not valid UTF-8, so the front end can't read the address and answers with a 400,
// which shows the generic "Sorry, there is a problem with the service" page
When(
  'I open an address the cattle {word} front end cannot read',
  async ({ page }, frontEnd: string) => {
    const baseUrl = cattleFrontEnds[frontEnd]
    if (!baseUrl) {
      throw new Error(
        `No cattle front end called "${frontEnd}": use home, death or register`
      )
    }
    const response = await page.goto(`${baseUrl}/%E0%A4`)
    expect(response?.status()).toBe(400)
  }
)

// Opens a page through the front office hub (the baseURL) and checks the status it answered with,
// e.g. 503 while the hub is in scheduled maintenance
When(
  'I open {string} on the front office, which responds with status {int}',
  async ({ page }, path: string, status: number) => {
    const response = await page.goto(path)
    expect(response?.status()).toBe(status)
  }
)

// Template tags or values that were never filled in, e.g. "{{ context }}" or "undefined"
Then('the page has no unfilled placeholders', async ({ page }) => {
  await expect(page.locator('main')).not.toContainText(
    /\{\{|\}\}|\{%|%\}|\bundefined\b|\bNaN\b/
  )
})

// The GOV.UK Prototype Kit adds these links to every page
Then('the page has no prototype controls', async ({ page }) => {
  await expect(
    page.getByRole('link', { name: /Manage your prototype|Clear data/ })
  ).toHaveCount(0)
})

// 502 when the page tried its backend and couldn't reach it, 503 once it has stopped trying for a while
When(
  'I open {string} on the front office while its backend is down',
  async ({ page }, path: string) => {
    const response = await page.goto(path)
    expect([502, 503]).toContain(response?.status())
  }
)
