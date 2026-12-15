import { expect } from 'playwright/test'
import { Given, Then, When } from '../../fixtures/test.fixture'
import { DataTable } from 'playwright-bdd'
import { resolveDisplayDate, resolveInputDate } from '../../utils/dates'
import { runInOrder } from '../../utils/run.in.order'

When(
  'I select Report a cattle death',
  async ({ lisFrontOfficeCattleHoldingOverviewPage }) => {
    await expect(lisFrontOfficeCattleHoldingOverviewPage.heading).toBeVisible()
    await lisFrontOfficeCattleHoldingOverviewPage.reportCattleDeathLink.click()
  }
)

When(
  'I select {string} to is the animal registered',
  async (
    { lisFrontOfficeIsTheAnimalRegisteredPage },
    isRegistered: 'Yes' | 'No'
  ) => {
    await expect(lisFrontOfficeIsTheAnimalRegisteredPage.heading).toBeVisible()
    await lisFrontOfficeIsTheAnimalRegisteredPage.submitAnimalRegistrationStatus(
      isRegistered
    )
  }
)

When(
  'I submit tag {string} and date of death {string}',
  async ({ lisFrontOfficeAnimalDetailsPage }, tag: string, date: string) => {
    await expect(lisFrontOfficeAnimalDetailsPage.heading).toBeVisible()
    await lisFrontOfficeAnimalDetailsPage.submitRegisteredAnimalDetails(
      tag,
      resolveInputDate(date)
    )
  }
)

Then(
  'I verify the Check animal details summary page has:',
  async ({ lisFrontOfficeCheckAnimalDetailsPage }, dataTable: DataTable) => {
    await expect(lisFrontOfficeCheckAnimalDetailsPage.heading).toBeVisible()
    const expectedDetails = Object.fromEntries(
      dataTable
        .rows()
        .map(([field, value]) => [field, resolveDisplayDate(value)])
    )
    await lisFrontOfficeCheckAnimalDetailsPage.verifySummaryDetails(
      expectedDetails
    )
  }
)

Then(
  'I verify death tag number {string} is {string}',
  async (
    { lisFrontOfficeReportCattleDeathsPage },
    tag: string,
    status: string
  ) => {
    await expect(lisFrontOfficeReportCattleDeathsPage.heading).toBeVisible()
    await lisFrontOfficeReportCattleDeathsPage.verifyTagStatus(tag, status)
  }
)

Then(
  'I submit {string} for add more animals for deaths',
  async (
    { lisFrontOfficeReportCattleDeathsPage },
    addMoreAnimals: 'Yes' | 'No'
  ) => {
    await expect(lisFrontOfficeReportCattleDeathsPage.heading).toBeVisible()
    await lisFrontOfficeReportCattleDeathsPage.submitAddMoreAnimals(
      addMoreAnimals
    )
  }
)

Then(
  'I send my cattle death report',
  async ({ lisFrontOfficeSubmitCattleDeathPage }) => {
    await expect(lisFrontOfficeSubmitCattleDeathPage.heading).toBeVisible()
    await lisFrontOfficeSubmitCattleDeathPage.acceptAndSendButton.click()
  }
)
When(
  'I submit valid animal details with {string}, {string},{string}, {string}, and {string}',
  async (
    { lisFrontOfficeAnimalDetailsPage },
    earTag: string,
    dateOfBirth: string,
    dateOfDeath: string,
    sexOfAnimal: 'Male' | 'Female',
    breed: string
  ) => {
    await expect(lisFrontOfficeAnimalDetailsPage.heading).toBeVisible()
    await lisFrontOfficeAnimalDetailsPage.submitUnregisteredAnimalDetails(
      earTag,
      resolveInputDate(dateOfBirth),
      resolveInputDate(dateOfDeath),
      sexOfAnimal,
      breed
    )
  }
)

// Adds unregistered animals one after another, from Is the animal registered to Report cattle
// deaths, answering Yes to add each one after the first. The ear tags count up from the first one
// in their last three digits, e.g. UK324537120001, UK324537120002 and so on
When(
  'I add {int} unregistered animal deaths, with ear tags from {string}',
  async (
    {
      $testInfo,
      lisFrontOfficeIsTheAnimalRegisteredPage,
      lisFrontOfficeAnimalDetailsPage,
      lisFrontOfficeCheckAnimalDetailsPage,
      lisFrontOfficeReportCattleDeathsPage
    },
    count: number,
    firstEarTag: string
  ) => {
    // Each animal takes three pages, so the test gets 10 minutes rather than the usual 30 seconds
    $testInfo.setTimeout(10 * 60_000)
    const earTagStart = firstEarTag.slice(0, -3)
    const firstNumber = Number(firstEarTag.slice(-3))

    await runInOrder(Array.from({ length: count }), async (_, index) => {
      if (index > 0) {
        await expect(lisFrontOfficeReportCattleDeathsPage.heading).toBeVisible()
        await lisFrontOfficeReportCattleDeathsPage.submitAddMoreAnimals('Yes')
      }
      const earTag = `${earTagStart}${String(firstNumber + index).padStart(3, '0')}`

      await expect(
        lisFrontOfficeIsTheAnimalRegisteredPage.heading
      ).toBeVisible()
      await lisFrontOfficeIsTheAnimalRegisteredPage.submitAnimalRegistrationStatus(
        'No'
      )
      await expect(lisFrontOfficeAnimalDetailsPage.heading).toBeVisible()
      await lisFrontOfficeAnimalDetailsPage.submitUnregisteredAnimalDetails(
        earTag,
        resolveInputDate('01/01/2025'),
        resolveInputDate('01/01/2026'),
        'Female',
        'Limousin (LIM)'
      )
      await expect(lisFrontOfficeCheckAnimalDetailsPage.heading).toBeVisible()
      await lisFrontOfficeCheckAnimalDetailsPage.continueButton.click()
    })
  }
)

When(
  'I change the {string} of the animal',
  async ({ lisFrontOfficeCheckAnimalDetailsPage }, section: string) => {
    await expect(lisFrontOfficeCheckAnimalDetailsPage.heading).toBeVisible()
    await lisFrontOfficeCheckAnimalDetailsPage.clickChangeLink(section)
  }
)

When(
  'I select Back from the Check animal details page',
  async ({ lisFrontOfficeCheckAnimalDetailsPage }) => {
    await lisFrontOfficeCheckAnimalDetailsPage.backLink.click()
  }
)

Then(
  'the Accept and send button is disabled',
  async ({ lisFrontOfficeSubmitCattleDeathPage }) => {
    await expect(
      lisFrontOfficeSubmitCattleDeathPage.acceptAndSendButton
    ).toBeDisabled()
  }
)

// Placeholder until the devs give us a way to make the death report service return a 5xx
Given('the cattle death report service is failing', () => {
  throw new Error(
    'Not implemented: needs a dev way to force the death report service to fail'
  )
})

// Placeholder until we know how a keeper reaches an empty Report cattle deaths page
Given('I am on an empty Report cattle deaths page', () => {
  throw new Error(
    'Not implemented: no known way to reach an empty Report cattle deaths page'
  )
})

Then(
  'the Report cattle deaths page shows the add more animals options',
  async ({ lisFrontOfficeReportCattleDeathsPage }) => {
    const tracker = lisFrontOfficeReportCattleDeathsPage
    await expect(tracker.yesRadio).toBeVisible()
    await expect(tracker.noRadio).toBeVisible()
    await expect(tracker.continueButton).toBeVisible()
  }
)

When(
  'I select Back from the Report cattle deaths page',
  async ({ lisFrontOfficeReportCattleDeathsPage }) => {
    await expect(lisFrontOfficeReportCattleDeathsPage.heading).toBeVisible()
    await lisFrontOfficeReportCattleDeathsPage.backLink.click()
  }
)

When(
  'I select Back from the Now send your cattle death report page',
  async ({ lisFrontOfficeSubmitCattleDeathPage }) => {
    await expect(lisFrontOfficeSubmitCattleDeathPage.heading).toBeVisible()
    await lisFrontOfficeSubmitCattleDeathPage.backLink.click()
  }
)

When(
  'I select Back from the Animal details page',
  async ({ lisFrontOfficeAnimalDetailsPage }) => {
    await expect(lisFrontOfficeAnimalDetailsPage.heading).toBeVisible()
    await lisFrontOfficeAnimalDetailsPage.backLink.click()
  }
)

Then(
  'the animal registered answer {string} is still selected',
  async ({ lisFrontOfficeIsTheAnimalRegisteredPage }, answer: 'Yes' | 'No') => {
    const registeredPage = lisFrontOfficeIsTheAnimalRegisteredPage
    await expect(registeredPage.heading).toBeVisible()
    await expect(
      answer === 'Yes' ? registeredPage.yesRadio : registeredPage.noRadio
    ).toBeChecked()
  }
)

Then(
  'the previously entered registered animal details are still populated:',
  async ({ lisFrontOfficeAnimalDetailsPage }, dataTable: DataTable) => {
    await lisFrontOfficeAnimalDetailsPage.verifyInputValues(
      dataTable.rowsHash(),
      {
        'Animal ear tag number':
          lisFrontOfficeAnimalDetailsPage.animalEarTagInput,
        'Date of death': lisFrontOfficeAnimalDetailsPage.dodInput
      }
    )
  }
)

Then(
  'the previously entered unregistered animal details are still populated:',
  async ({ lisFrontOfficeAnimalDetailsPage }, dataTable: DataTable) => {
    const values = dataTable.rowsHash()

    await lisFrontOfficeAnimalDetailsPage.verifyInputValues(values, {
      'Animal ear tag number':
        lisFrontOfficeAnimalDetailsPage.animalEarTagInput,
      'Date of birth': lisFrontOfficeAnimalDetailsPage.dobInput,
      'Date of death': lisFrontOfficeAnimalDetailsPage.dodInput,
      'Breed': lisFrontOfficeAnimalDetailsPage.breedInput
    })

    let sexRadio

    if (values['Sex'] === 'Male') {
      sexRadio = lisFrontOfficeAnimalDetailsPage.maleRadio
    } else if (values['Sex'] === 'Female') {
      sexRadio = lisFrontOfficeAnimalDetailsPage.femaleRadio
    }

    if (!sexRadio) {
      throw new Error(`Unexpected animal sex: "${values['Sex']}"`)
    }

    await expect(sexRadio).toBeChecked()
  }
)

When(
  'I select {string} as the sex of the animal',
  async ({ lisFrontOfficeAnimalDetailsPage }, sexOfAnimal: string) => {
    await lisFrontOfficeAnimalDetailsPage.selectSexOfCalf(sexOfAnimal)
  }
)
