import { expect } from '@playwright/test'
import { Before } from '../../fixtures/test.fixture'
import {
  CattleService,
  CattleServiceClient,
  cattleDeathBff,
  cattleRegisterBff
} from '../../features/support/api/cattle.api.client'

// The single CPH front office user registers births and reports deaths on this holding
const holding = '22/001/0001'

// A holding has one draft at a time for each journey: one birth registration, which every
// @cattlebirth scenario shares, and one death report, which every @cattledeath scenario shares.
// Each journey has its own BFF, which keeps its own drafts.
// Before each scenario, the animals left in its journey's draft by earlier scenarios or failed
// runs are removed through that BFF, so every scenario starts with an empty draft.
// Each journey's features run one at a time (see the cattle-birth and cattle-death projects in
// playwright.config.ts), so this can't clear a draft another scenario is still using
async function clearDraft(bff: CattleServiceClient, service: CattleService) {
  // Without the BFF key (e.g. on CDP until it is added to the suite secrets) nothing is cleared
  if (!service.apiKey) {
    console.log(
      `${service.apiKeyVariable} is not set: the ${service.name} draft was not cleared`
    )
    return
  }

  await bff.send('GET', `/submission/${holding}/start`)
  expect(bff.status, `Starting the ${service.name} draft to clear it`).toBe(200)
  bff.saveField('submission-id', 'submissionId')

  const animals = (bff.field('animals') ?? []) as { 'animal-id': string }[]

  // One at a time, because each check reads the status of the latest response
  const removeAnimal = async (animalId: string) => {
    await bff.send(
      'DELETE',
      `/submission/${holding}/{submissionId}/${animalId}`
    )
    expect(bff.status, `Removing ${animalId} from the draft`).toBe(200)
  }
  let removals = Promise.resolve()
  for (const animal of animals) {
    removals = removals.then(() => removeAnimal(animal['animal-id']))
  }
  await removals
}

Before({ tags: '@cattlebirth' }, async ({ cattleRegisterBffClient }) => {
  await clearDraft(cattleRegisterBffClient, cattleRegisterBff)
})

Before({ tags: '@cattledeath' }, async ({ cattleDeathBffClient }) => {
  await clearDraft(cattleDeathBffClient, cattleDeathBff)
})
