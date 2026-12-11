import { expect } from '@playwright/test'
import { Before } from '../../fixtures/test.fixture'
import {
  CattleService,
  CattleServiceClient,
  cattleDeathBff,
  cattleRegisterBff
} from '../../features/support/api/cattle.api.client'

// Each @cattlebirth and @cattledeath feature runs on its own holding, named by a feature tag
// such as @holding-22-005-0005 (for 22/005/0005)
const holdingTagPrefix = '@holding-'

// A holding has one draft at a time for each journey: one birth registration and one death
// report, each kept by that journey's own BFF. Every scenario in a feature shares its holding's
// draft. Before each scenario, the animals left in the draft by earlier scenarios or failed runs
// are removed through the journey's BFF, so every scenario starts with an empty draft.
// A feature's scenarios run one at a time (see the cattle-birth and cattle-death projects in
// playwright.config.ts) and no two features of a journey share a holding, so this can't clear
// a draft another scenario is still using
function holdingOf(tags: string[], journeyTag: string) {
  const holdingTag = tags.find((tag) => tag.startsWith(holdingTagPrefix))
  if (!holdingTag) {
    throw new Error(
      `Every ${journeyTag} feature needs a tag naming its holding, e.g. @holding-22-005-0005`
    )
  }
  return holdingTag.slice(holdingTagPrefix.length).replaceAll('-', '/')
}

async function clearDraft(
  bff: CattleServiceClient,
  service: CattleService,
  holding: string
) {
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

Before({ tags: '@cattlebirth' }, async ({ cattleRegisterBffClient, $tags }) => {
  await clearDraft(
    cattleRegisterBffClient,
    cattleRegisterBff,
    holdingOf($tags, '@cattlebirth')
  )
})

Before({ tags: '@cattledeath' }, async ({ cattleDeathBffClient, $tags }) => {
  await clearDraft(
    cattleDeathBffClient,
    cattleDeathBff,
    holdingOf($tags, '@cattledeath')
  )
})
