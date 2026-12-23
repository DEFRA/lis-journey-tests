import { expect } from '@playwright/test'
import { Before, Then, When } from '../../fixtures/test.fixture'
import { LisFrontOfficeSubmitCattleRegistrationPage } from '../../page-objects/front-office/cattle/register.a.cattle.birth/submit.cattle.registration.page'
import { holdingOf } from '../../utils/holding.tag'
import { runInOrder } from '../../utils/run.in.order'
import { withLisDevDatabase } from '../../utils/lis.dev.database'

// Steps for sending a birth registration from the front office and checking what happened to it
// (register.a.cattle.birth.sending.feature). The steps that follow the registration through the
// Cattle API are in cattle.api.registrations.steps.ts

// The stored births of one holding ($1), deleted in this order because each refers to the next.
// An animal's status history is deleted with the animal (on delete cascade).
// cts.request is linked by the submission's reference rather than a foreign key.
// lis-dev's reference cattle are stored as a bundle for their holding too, submitted by
// lis-dev-seed, so those bundles are left alone: they hold the holding's dams
const testSubmissions = `intake.submission where county_parish_holding = $1
     and submitted_by <> 'lis-dev-seed'`
const submissions = `select id from ${testSubmissions}`
const animals = `select id from cattle.animal where submission_id in (${submissions})`
const movements = `select id from movement.movement where animal_id in (${animals})
     or off_submission_id in (${submissions}) or on_submission_id in (${submissions})`
const deleteStoredBirths = [
  `delete from movement.movement_error where movement_id in (${movements})`,
  `delete from movement.movement_history where movement_id in (${movements})`,
  `delete from movement.movement where id in (${movements})`,
  `delete from cattle.animal_error where animal_id in (${animals})`,
  `delete from cattle.animal_identity where animal_id in (${animals})`,
  `delete from cattle.animal_relationship where animal_id in (${animals})
     or related_animal_id in (${animals})`,
  `delete from cattle.animal where submission_id in (${submissions})`,
  `delete from intake.submission_animal_error where submission_animal_id in
     (select id from intake.submission_animal where submission_id in (${submissions}))`,
  `delete from intake.submission_animal where submission_id in (${submissions})`,
  `delete from cts.request where submission_reference in
     (select reference from ${testSubmissions})`,
  `delete from ${testSubmissions}`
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

// The page only confirms that the registration was sent. The Cattle API stores it from its queue
// a moment later. Keeps the registration's reference, from the page address, as the client
// reference the Cattle API stored it under, so the bundle steps can find it
Then(
  'the birth registration is sent, with the confirmation {string}',
  async ({ $testInfo, page, cattleApiClient }, confirmation: string) => {
    // The bundle steps wait up to 30 seconds for the bundle to be stored, so the test gets longer than the usual 30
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

When(
  'I double-click Accept and send on my cattle birth report',
  async ({ lisFrontOfficeSubmitCattleRegistrationPage }) => {
    await expect(
      lisFrontOfficeSubmitCattleRegistrationPage.heading
    ).toBeVisible()
    await lisFrontOfficeSubmitCattleRegistrationPage.acceptAndSendButton.dblclick()
  }
)

// Opens the page the first tab is on in a second tab, and sends from there. The first tab is
// left where it was, still showing Accept and send
When(
  'I send the same cattle birth report from a second tab',
  async ({ page, lisFrontOfficeSubmitCattleRegistrationPage }) => {
    await expect(
      lisFrontOfficeSubmitCattleRegistrationPage.heading
    ).toBeVisible()
    const secondTab = await page.context().newPage()
    await secondTab.goto(page.url())
    await new LisFrontOfficeSubmitCattleRegistrationPage(
      secondTab
    ).acceptAndSendButton.click()
    await expect(secondTab).toHaveURL(/\/confirmation$/)
    await secondTab.close()
  }
)

// Every page of a registration has its ID in the web address, after /register/
When(
  'I open the confirmation page of my draft registration',
  async ({ page }) => {
    const path = /^.*\/register\/[^/]+/.exec(new URL(page.url()).pathname)?.[0]
    if (!path) {
      throw new Error(`No registration in ${page.url()}`)
    }
    await page.goto(`${path}/confirmation`)
  }
)

When('I go back in the browser', async ({ page }) => {
  await page.goBack()
})

// Looks at every registration stored for the holding, as a second one would have the same ear tag
Then(
  'ear tag {string} has been sent once for holding {string}',
  async ({ cattleApiClient }, earTag: string, cph: string) => {
    await cattleApiClient.send('GET', `/v1/holdings/${cph}/bundles`)
    const bundles = cattleApiClient.json() as {
      animals: { earTag: string }[]
    }[]
    const timesSent = bundles
      .flatMap((bundle) => bundle.animals)
      .filter((animal) => animal.earTag === earTag).length
    expect(timesSent, `Times ${earTag} was sent`).toBe(1)
  }
)
