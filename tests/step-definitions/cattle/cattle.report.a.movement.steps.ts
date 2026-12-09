import { expect } from 'playwright/test'
import { Then, When } from '../../fixtures/test.fixture'
import { DataTable } from 'playwright-bdd'
import { resolveDisplayDate, resolveInputDate } from '../../utils/dates'

// The holding has one unsent movement report at a time, which every @cattlemovement
// scenario shares, and its pages show what earlier scenarios left in it. Until the
// cattle move BFF exists there is no way to clear it, so the steps clear the pages
// in the browser instead: the movement type here, and the animals in the next step.
// The @cattlemovement features run one at a time (see the cattle-movement project in
// playwright.config.ts), so this can't clear a report another scenario is still using
When(
  'I select Report a cattle movement',
  async ({
    lisFrontOfficeCattleHoldingOverviewPage,
    lisFrontOfficeOnOrOffMovementPage
  }) => {
    await lisFrontOfficeCattleHoldingOverviewPage.reportCattleMovementLink.click()
    await expect(lisFrontOfficeOnOrOffMovementPage.heading).toBeVisible()
    await lisFrontOfficeOnOrOffMovementPage.clearMovementType()
  }
)

When(
  'I select {string} and continue',
  async (
    {
      lisFrontOfficeOnOrOffMovementPage,
      lisFrontOfficeMovementDetailsPage,
      lisFrontOfficeCheckMovementDetailsPage
    },
    movementType: 'On movement' | 'Off movement'
  ) => {
    await expect(lisFrontOfficeOnOrOffMovementPage.heading).toBeVisible()
    await lisFrontOfficeOnOrOffMovementPage.submitMovementDetails(movementType)

    // A change from the Check movement details page goes back there, keeping the animals.
    // Otherwise the Movement details page opens with an earlier scenario's animals, so clear them
    const detailsHeading = lisFrontOfficeMovementDetailsPage.heading
    await expect(
      detailsHeading.or(lisFrontOfficeCheckMovementDetailsPage.heading)
    ).toBeVisible()
    if (await detailsHeading.isVisible()) {
      await lisFrontOfficeMovementDetailsPage.clearMovementDetails()
    }
  }
)

When(
  'I submit movement details',
  async ({ lisFrontOfficeMovementDetailsPage }, dataTable: DataTable) => {
    await expect(lisFrontOfficeMovementDetailsPage.heading).toBeVisible()
    await lisFrontOfficeMovementDetailsPage.submitMovementDetails(
      dataTable.hashes().map((animal) => ({
        earTag: animal['Ear tag number'],
        movementDate: resolveInputDate(animal['Movement date'])
      }))
    )
  }
)

When(
  'I verify the Check movement details page displays the following details',
  async ({ lisFrontOfficeCheckMovementDetailsPage }, dataTable: DataTable) => {
    await expect(lisFrontOfficeCheckMovementDetailsPage.heading).toBeVisible()
    // Animal rows, e.g. "Animal 1 ear tag number", are checked in that animal's card
    const animalRow = /^(Animal \d+) (ear tag number|movement date)$/
    const rows = dataTable
      .rows()
      .map(([field, value]) => [field, resolveDisplayDate(value)])
    const pageRows = rows.filter(([field]) => !animalRow.test(field))

    await lisFrontOfficeCheckMovementDetailsPage.verifySummaryDetails(
      Object.fromEntries(pageRows)
    )
    await Promise.all(
      rows.flatMap(([field, value]) => {
        const match = animalRow.exec(field)
        if (!match) return []
        return lisFrontOfficeCheckMovementDetailsPage.verifyAnimalDetail(
          match[1],
          match[2] as 'ear tag number' | 'movement date',
          value
        )
      })
    )
  }
)

When(
  'I send my movement report',
  async ({ lisFrontOfficeSubmitMovementReportPage }) => {
    await expect(lisFrontOfficeSubmitMovementReportPage.heading).toBeVisible()
    await lisFrontOfficeSubmitMovementReportPage.acceptAndSendButton.click()
  }
)

// The confirmation counts the animals sent, e.g. "1 movement reported" or "2 movements reported"
Then(
  'I confirm the Movement has been reported with {string}',
  async ({ page }, confirmationText: string) => {
    await expect(page.getByText(confirmationText)).toBeVisible()
  }
)

When(
  'I select change for {string}',
  async ({ lisFrontOfficeCheckMovementDetailsPage }, sectionName: string) => {
    await lisFrontOfficeCheckMovementDetailsPage.clickChangeLink(sectionName)
  }
)

When(
  'I remove {string}',
  async ({ lisFrontOfficeMovementDetailsPage }, animal: string) => {
    await expect(lisFrontOfficeMovementDetailsPage.heading).toBeVisible()
    await lisFrontOfficeMovementDetailsPage.removeAnimals([animal])
  }
)

When(
  'I select Back from the Check movement details page',
  async ({ lisFrontOfficeMovementDetailsPage }) => {
    await lisFrontOfficeMovementDetailsPage.backLink.click()
  }
)

When(
  'the previously entered movement animal details are still populated:',
  async ({ lisFrontOfficeMovementDetailsPage }, dataTable: DataTable) => {
    await lisFrontOfficeMovementDetailsPage.verifyInputValues(
      dataTable.rowsHash(),
      {
        'Ear tag number': lisFrontOfficeMovementDetailsPage.earTagInput,
        'Movement date': lisFrontOfficeMovementDetailsPage.dateInput
      }
    )
  }
)

// Fills the first animal's Ear tag number or Movement date, without picking a suggestion.
// Dates can be relative, e.g. "today"
When(
  'I enter {string} into the {string} field',
  async (
    { lisFrontOfficeMovementDetailsPage },
    value: string,
    field: 'Ear tag number' | 'Movement date'
  ) => {
    await expect(lisFrontOfficeMovementDetailsPage.heading).toBeVisible()
    if (field === 'Movement date') {
      await lisFrontOfficeMovementDetailsPage.dateInput
        .first()
        .fill(resolveInputDate(value))
    } else {
      await lisFrontOfficeMovementDetailsPage.earTagInput.first().fill(value)
    }
  }
)
