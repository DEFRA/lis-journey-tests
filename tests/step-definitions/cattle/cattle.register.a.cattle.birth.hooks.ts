import { expect } from '@playwright/test'
import { Before } from '../../fixtures/test.fixture'
import { cattleRegisterBff } from '../../features/support/api/cattle.api.client'

// Each @cattlebirth feature registers births on its own holding, named by a feature tag
// such as @holding-22-005-0005 (for 22/005/0005)
const holdingTagPrefix = '@holding-'

// A holding has one draft registration at a time, which every scenario in the feature shares.
// Before each one, the animals left in the draft by earlier scenarios or failed runs are
// removed through the cattle register BFF, so every scenario starts with an empty draft.
// The scenarios in a feature run one at a time (see the cattle-birth project in
// playwright.config.ts) and no two features share a holding, so this can't clear a draft
// another scenario is still using
Before(
  { tags: '@cattlebirth' },
  async ({ cattleRegisterBffClient: bff, $tags }) => {
    const holdingTag = $tags.find((tag) => tag.startsWith(holdingTagPrefix))
    if (!holdingTag) {
      throw new Error(
        'Every @cattlebirth feature needs a tag naming its holding, e.g. @holding-22-005-0005'
      )
    }
    const birthHolding = holdingTag
      .slice(holdingTagPrefix.length)
      .replaceAll('-', '/')

    // Without the BFF key (e.g. on CDP until it is added to the suite secrets) nothing is cleared
    if (!cattleRegisterBff.apiKey) {
      console.log(
        'LIS_CATTLE_REGISTER_BFF_API_KEY is not set: the birth draft was not cleared'
      )
      return
    }

    await bff.send('GET', `/submission/${birthHolding}/start`)
    expect(bff.status, 'Starting the birth draft to clear it').toBe(200)
    bff.saveField('submission-id', 'submissionId')

    const animals = (bff.field('animals') ?? []) as { 'animal-id': string }[]

    // One at a time, because each check reads the status of the latest response
    const removeAnimal = async (animalId: string) => {
      await bff.send(
        'DELETE',
        `/submission/${birthHolding}/{submissionId}/${animalId}`
      )
      expect(bff.status, `Removing ${animalId} from the draft`).toBe(200)
    }
    let removals = Promise.resolve()
    for (const animal of animals) {
      removals = removals.then(() => removeAnimal(animal['animal-id']))
    }
    await removals
  }
)
