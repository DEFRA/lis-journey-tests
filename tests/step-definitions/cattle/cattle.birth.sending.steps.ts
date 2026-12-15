import { expect } from '@playwright/test'
import { Before, Then } from '../../fixtures/test.fixture'
import { holdingOf } from '../../utils/holding.tag'
import { runInOrder } from '../../utils/run.in.order'
import { withLisDevDatabase } from '../../utils/lis.dev.database'

// Steps for sending a birth registration from the front office and checking what happened to it
// (register.a.cattle.birth.sending.feature). The steps that follow the registration through the
// Cattle API and CTS are in cattle.api.registrations.steps.ts

// The stored births of one holding ($1), deleted in this order because each refers to the next
const submissions = `select id from submissions where county_parish_holding = $1`
const deleteStoredBirths = [
  `delete from animal_errors where animal_id in
     (select id from animals where submission_id in (${submissions}))`,
  `delete from animals where submission_id in (${submissions})`,
  `delete from submission_animal_errors where animal_id in
     (select id from submission_animals where submission_id in (${submissions}))`,
  `delete from submission_animals where submission_id in (${submissions})`,
  `delete from cts_requests where submission_id in (${submissions})`,
  `delete from submissions where county_parish_holding = $1`
]
const newEarTagStatus = 1

// For every feature that sends births, named by its @holding tag. No two of them share a holding.
// An ear tag can only be registered once, so before each scenario the holding's stored births are
// deleted and all its ear tags are made NEW again. That lets a scenario be retried, or run again
// from the VS Code runner, which doesn't seed the database before every run
Before({ tags: '@sendsbirths' }, async ({ $tags }) => {
  if (process.env.isLocal !== 'true') return
  const holding = holdingOf($tags, '@sendsbirths')
  await withLisDevDatabase(async (client) => {
    await runInOrder(deleteStoredBirths, (sql) => client.query(sql, [holding]))
    await client.query('update eartag.eartag set status = $1 where cph = $2', [
      newEarTagStatus,
      holding
    ])
  })
})

// The page only confirms that the registration was sent. CTS accepts or rejects each calf a few
// seconds later. Keeps the registration's reference, from the page address, as the client
// reference the Cattle API stored it under, so the bundle steps can find it
Then(
  'the birth registration is sent, with the confirmation {string}',
  async ({ $testInfo, page, cattleApiClient }, confirmation: string) => {
    // The bundle steps wait up to 90 seconds for CTS, so the test gets longer than the usual 30
    $testInfo.setTimeout(3 * 60_000)
    await expect(
      page.getByRole('heading', { name: confirmation, exact: true })
    ).toBeVisible()
    const reference = /\/register\/([^/]+)\/confirmation/.exec(page.url())?.[1]
    if (!reference) {
      throw new Error(`No registration reference in ${page.url()}`)
    }
    cattleApiClient.saved.clientReference = reference
  }
)
