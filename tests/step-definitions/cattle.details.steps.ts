import { Then } from '../fixtures/test.fixture'
import { expect } from '@playwright/test'
import { DataTable } from 'playwright-bdd'

Then(
  'I should be navigated to the Cattle Details page',
  async ({ lisFrontOfficeCattleDetailsPage }) => {
    await lisFrontOfficeCattleDetailsPage.heading.scrollIntoViewIfNeeded()
    await expect(lisFrontOfficeCattleDetailsPage.heading).toBeVisible()
  }
)

Then(
  'I should see the following Cattle Details:',
  async ({ lisFrontOfficeCattleDetailsPage }, dataTable: DataTable) => {
    const expectedDAnimalsOnHolding = dataTable.hashes()
    await lisFrontOfficeCattleDetailsPage.verifyCattleDetails(
      expectedDAnimalsOnHolding
    )
  }
)

// The list shows a breed as "AA, Aberdeen Angus". Cattle Details shows either
// "Aberdeen Angus (AA)" or just "AA", depending on the animal, so only the code is compared
function breedCode(listedBreed: string) {
  return listedBreed.split(',')[0].trim()
}

// Compares with the row clicked on the Cattle on holding list, so it works whatever the data
Then(
  'the Cattle Details match the animal I selected',
  async ({ page, lisFrontOfficeAnimalsOnHoldingPage }) => {
    const animal = lisFrontOfficeAnimalsOnHoldingPage.selectedAnimal
    if (!animal) {
      throw new Error('No animal was selected from the Cattle on holding list')
    }

    const detail = (key: string) =>
      page
        .locator('.govuk-summary-list__row')
        .filter({
          has: page
            .locator('.govuk-summary-list__key')
            .getByText(key, { exact: true })
        })
        .locator('.govuk-summary-list__value')

    await expect(detail('Ear tag number')).toHaveText(animal['Ear tag number'])
    await expect(detail('Date of birth')).toHaveText(animal['Date of birth'])
    await expect(detail('Date on holding')).toHaveText(
      animal['Date on holding']
    )
    // Dev has both "Male" and "male"
    await expect(detail('Sex')).toHaveText(animal['Sex'], { ignoreCase: true })
    await expect(detail('Breed')).toContainText(breedCode(animal['Breed']))
  }
)
