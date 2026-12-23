import { expect } from '@playwright/test'
import { Before } from '../../fixtures/test.fixture'
import {
  CattleService,
  CattleServiceClient,
  HubUser,
  cattleDeathBff,
  cattleRegisterBff
} from '../../features/support/api/cattle.api.client'
import { fakeUsers } from '../../utils/fake.users'
import { holdingOf } from '../../utils/holding.tag'

// A user has one draft at a time on a holding for each journey: one birth registration and one
// death report, each kept by that journey's own BFF. Every scenario in a feature shares its
// holding's draft. Before each scenario, the animals left in the draft by earlier scenarios or failed runs
// are removed through the journey's BFF, so every scenario starts with an empty draft.
// A feature's scenarios run one at a time (see the cattle-birth and cattle-death projects in
// playwright.config.ts) and no two features of a journey share a holding, so this can't clear
// a draft another scenario is still using.
// The BFFs keep drafts per user, and the hook runs before the scenario signs in, so it clears
// the drafts of both front office users the birth and death features sign in as. The token
// says they came through the front office hub, as the browser's requests do
const frontOfficeUsers: HubUser[] = [
  fakeUsers.singleCph,
  fakeUsers.multipleCph
].map(({ sub }) => ({ issuer: 'https://front-office.lis.defra', sub }))

async function clearDrafts(
  bff: CattleServiceClient,
  service: CattleService,
  holding: string
) {
  // Without the BFF key (e.g. on CDP until it is added to the suite secrets) nothing is cleared
  if (!service.apiKey) {
    console.log(
      `${service.apiKeyVariable} is not set: the ${service.name} drafts were not cleared`
    )
    return
  }

  // One user at a time, as the client keeps the latest response
  let clears = Promise.resolve()
  for (const user of frontOfficeUsers) {
    clears = clears.then(() => clearDraft(bff, service, holding, user))
  }
  await clears
}

async function clearDraft(
  bff: CattleServiceClient,
  service: CattleService,
  holding: string,
  user: HubUser
) {
  await bff.send('GET', `/submission/${holding}/start`, { user })
  expect(bff.status, `Starting the ${service.name} draft to clear it`).toBe(200)
  bff.saveField('submission-id', 'submissionId')

  const animals = (bff.field('animals') ?? []) as { 'animal-id': string }[]

  // One at a time, because each check reads the status of the latest response
  const removeAnimal = async (animalId: string) => {
    await bff.send(
      'DELETE',
      `/submission/${holding}/{submissionId}/${animalId}`,
      { user }
    )
    expect(bff.status, `Removing ${animalId} from the draft`).toBe(200)
  }
  let removals = Promise.resolve()
  for (const animal of animals) {
    removals = removals.then(() => removeAnimal(animal['animal-id']))
  }
  await removals
}

Before({ tags: '@cattlebirth' }, async ({ cattleRegisterBffClient, $tags }) => {
  await clearDrafts(
    cattleRegisterBffClient,
    cattleRegisterBff,
    holdingOf($tags, '@cattlebirth')
  )
})

Before({ tags: '@cattledeath' }, async ({ cattleDeathBffClient, $tags }) => {
  await clearDrafts(
    cattleDeathBffClient,
    cattleDeathBff,
    holdingOf($tags, '@cattledeath')
  )
})
