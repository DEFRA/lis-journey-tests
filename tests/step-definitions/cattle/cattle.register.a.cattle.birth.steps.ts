import { expect } from 'playwright/test'
import { Given, Then, When } from '../../fixtures/test.fixture'
import { DataTable } from 'playwright-bdd'
import { resolveDisplayDate, resolveInputDate } from '../../utils/dates'
import { runInOrder } from '../../utils/run.in.order'

Given('I log into the herokuapp mvp', async ({ page }) => {
  const password = process.env.LIS_HEROKUAPP_PASSWORD
  if (!password) {
    throw new Error(
      'LIS_HEROKUAPP_PASSWORD is required to log into the Heroku MVP'
    )
  }

  await page.goto(
    'https://livestock-traceability-4f1c92f377cb.herokuapp.com/mvp-front-office/v7/my-holdings/holding-overview?holding-id=holding-001'
  )
  await page.getByRole('textbox', { name: 'Password' }).fill(password)
  await page.getByRole('button', { name: 'Continue' }).click()
})

When(
  'I select Register a cattle birth',
  async ({ lisFrontOfficeCattleHoldingOverviewPage }) => {
    await lisFrontOfficeCattleHoldingOverviewPage.registerCattleBirthLink.click()
  }
)

Then(
  'I submit valid calf details with {string}, {string}, {string}, and {string}',
  async (
    { lisFrontOfficeRegisterCalfDetailsPage, page },
    earTag: string,
    date: string,
    sex: 'Male' | 'Female',
    breed: string
  ) => {
    await page.waitForLoadState('networkidle')
    await expect(lisFrontOfficeRegisterCalfDetailsPage.heading).toBeVisible()
    await lisFrontOfficeRegisterCalfDetailsPage.submitCalfDetails(
      earTag,
      resolveInputDate(date),
      sex,
      breed
    )
  }
)

Then(
  'I submit the dam details as {string}',
  async (
    { lisFrontOfficeDamDetailsPage },
    damDetails: 'Calf born via genetic dam' | 'Calf born via surrogate dam'
  ) => {
    await expect(lisFrontOfficeDamDetailsPage.heading).toBeVisible()
    await lisFrontOfficeDamDetailsPage.submitDamDetails(damDetails)
  }
)
When(
  'I add the ear tag of the dam as {string}',
  async ({ lisFrontOfficeGeneticDamDetailsPage, page }, earTag: string) => {
    await page.waitForLoadState('domcontentloaded')
    await expect(lisFrontOfficeGeneticDamDetailsPage.heading).toBeVisible()
    await lisFrontOfficeGeneticDamDetailsPage.submitAnimalEarTagNumber(earTag)
  }
)

When(
  'I add a genetic dam ear tag number as {string} and a surrogate dam ear tag number as {string}',
  async (
    { lisFrontOfficeSurrogateDamDetailsPage },
    geneticDamEarTag: string,
    surrogateDamEarTag: string
  ) => {
    await expect(lisFrontOfficeSurrogateDamDetailsPage.heading).toBeVisible()
    await lisFrontOfficeSurrogateDamDetailsPage.submitGeneticAndSurrogateDamEarTagNumbers(
      geneticDamEarTag,
      surrogateDamEarTag
    )
  }
)

When('I add no sire details', async ({ lisFrontOfficeSireDetailsPage }) => {
  await expect(lisFrontOfficeSireDetailsPage.heading).toBeVisible()
  await lisFrontOfficeSireDetailsPage.submitNoSireDetails()
})

When(
  'I submit the sire ear tag number as {string}',
  async ({ lisFrontOfficeSireDetailsPage }, sireEarTagNumber: string) => {
    await expect(lisFrontOfficeSireDetailsPage.heading).toBeVisible()
    await lisFrontOfficeSireDetailsPage.submitSireDetails(sireEarTagNumber)
  }
)

When(
  'I add sire details with {string} and {string}',
  async ({ lisFrontOfficeSireDetailsPage }, earTag: string, name: string) => {
    await expect(lisFrontOfficeSireDetailsPage.heading).toBeVisible()
    await lisFrontOfficeSireDetailsPage.submitSireDetails(earTag, name)
  }
)

Then(
  'I verify the Check calf details summary page has:',
  async ({ lisFrontOfficeCheckCalfDetailsPage }, dataTable: DataTable) => {
    await expect(lisFrontOfficeCheckCalfDetailsPage.heading).toBeVisible()
    const expectedDetails = Object.fromEntries(
      dataTable
        .rows()
        .map(([field, value]) => [field, resolveDisplayDate(value)])
    )
    await lisFrontOfficeCheckCalfDetailsPage.verifySummaryDetails(
      expectedDetails
    )
  }
)

Then(
  'the Check calf details summary page does not show {string}',
  async ({ page, lisFrontOfficeCheckCalfDetailsPage }, field: string) => {
    await expect(lisFrontOfficeCheckCalfDetailsPage.heading).toBeVisible()
    await expect(
      page.locator('.govuk-summary-list__key').getByText(field, { exact: true })
    ).toHaveCount(0)
  }
)

Then(
  'I verify birth tag number {string} is {string}',
  async (
    { lisFrontOfficeRegisterNewCattleBirthPage },
    tag: string,
    status: string
  ) => {
    await expect(lisFrontOfficeRegisterNewCattleBirthPage.heading).toBeVisible()
    await lisFrontOfficeRegisterNewCattleBirthPage.verifyTagStatus(tag, status)
  }
)

Then(
  'I submit the sire name as {string}',
  async ({ lisFrontOfficeSireDetailsPage }, sireName: string) => {
    await expect(lisFrontOfficeSireDetailsPage.heading).toBeVisible()
    await lisFrontOfficeSireDetailsPage.submitSireDetails(undefined, sireName)
  }
)

When(
  'I submit {string} for add more animals for births',
  async (
    { lisFrontOfficeRegisterNewCattleBirthPage },
    addMoreAnimals: 'Yes' | 'No'
  ) => {
    await expect(lisFrontOfficeRegisterNewCattleBirthPage.heading).toBeVisible()
    await lisFrontOfficeRegisterNewCattleBirthPage.submitAddMoreAnimals(
      addMoreAnimals
    )
  }
)

// Adds calves one after another, from the Calf details page to Register new cattle births,
// answering Yes to add each one after the first. The ear tags count up from the first one in
// its last three digits, e.g. UK324792100001, UK324792100002 and so on
When(
  'I add {int} calves born to genetic dam {string}, with ear tags from {string}',
  async (
    {
      $testInfo,
      lisFrontOfficeRegisterCalfDetailsPage,
      lisFrontOfficeDamDetailsPage,
      lisFrontOfficeGeneticDamDetailsPage,
      lisFrontOfficeSireDetailsPage,
      lisFrontOfficeCheckCalfDetailsPage,
      lisFrontOfficeRegisterNewCattleBirthPage
    },
    count: number,
    damEarTag: string,
    firstEarTag: string
  ) => {
    // Each calf takes five pages, so the test gets 10 minutes rather than the usual 30 seconds
    $testInfo.setTimeout(10 * 60_000)
    const earTagStart = firstEarTag.slice(0, -3)
    const firstNumber = Number(firstEarTag.slice(-3))

    await runInOrder(Array.from({ length: count }), async (_, index) => {
      if (index > 0) {
        await expect(
          lisFrontOfficeRegisterNewCattleBirthPage.heading
        ).toBeVisible()
        await lisFrontOfficeRegisterNewCattleBirthPage.submitAddMoreAnimals(
          'Yes'
        )
      }
      const earTag = `${earTagStart}${String(firstNumber + index).padStart(3, '0')}`

      await expect(lisFrontOfficeRegisterCalfDetailsPage.heading).toBeVisible()
      await lisFrontOfficeRegisterCalfDetailsPage.submitCalfDetails(
        earTag,
        resolveInputDate('27 days ago'),
        'Female',
        'Charolais (CH)'
      )
      await expect(lisFrontOfficeDamDetailsPage.heading).toBeVisible()
      await lisFrontOfficeDamDetailsPage.submitDamDetails(
        'Calf born via genetic dam'
      )
      await expect(lisFrontOfficeGeneticDamDetailsPage.heading).toBeVisible()
      await lisFrontOfficeGeneticDamDetailsPage.submitAnimalEarTagNumber(
        damEarTag
      )
      await expect(lisFrontOfficeSireDetailsPage.heading).toBeVisible()
      await lisFrontOfficeSireDetailsPage.submitNoSireDetails()
      await expect(lisFrontOfficeCheckCalfDetailsPage.heading).toBeVisible()
      await lisFrontOfficeCheckCalfDetailsPage.continueButton.click()
    })
  }
)

When(
  'I send my cattle birth report',
  async ({ lisFrontOfficeSubmitCattleRegistrationPage }) => {
    await expect(
      lisFrontOfficeSubmitCattleRegistrationPage.heading
    ).toBeVisible()
    await lisFrontOfficeSubmitCattleRegistrationPage.acceptAndSendButton.click()
  }
)

Then(
  'I verify that {string}',
  async ({ page }, confirmationMessage: string) => {
    await expect(page.getByText(confirmationMessage)).toBeVisible()
  }
)

When(
  'I cancel the cattle birth registration',
  async ({ lisFrontOfficeCheckCalfDetailsPage }) => {
    await expect(lisFrontOfficeCheckCalfDetailsPage.heading).toBeVisible()
    await lisFrontOfficeCheckCalfDetailsPage.cancelBirthRegistrationButton.click()
  }
)

When(
  'I select {string} on the cancellation confirmation page',
  async (
    { lisFrontOfficeCancelThisRegistrationPage },
    confirmation: 'Yes' | 'No'
  ) => {
    await expect(lisFrontOfficeCancelThisRegistrationPage.heading).toBeVisible()
    await lisFrontOfficeCancelThisRegistrationPage.confirmCancellation(
      confirmation
    )
  }
)

When(
  'I select Back on the cancellation confirmation page',
  async ({ lisFrontOfficeCancelThisRegistrationPage }) => {
    await expect(lisFrontOfficeCancelThisRegistrationPage.heading).toBeVisible()
    await lisFrontOfficeCancelThisRegistrationPage.backLink.click()
  }
)

// The URL is a guess: replace it with the real cancel page URL if this fails
When('I open the cancel registration page directly', async ({ page }) => {
  await page.goto('/cattle/births/cancel-registration')
})

Then(
  'birth tag number {string} is not listed',
  async ({ lisFrontOfficeRegisterNewCattleBirthPage }, tag: string) => {
    await expect(lisFrontOfficeRegisterNewCattleBirthPage.heading).toBeVisible()
    await lisFrontOfficeRegisterNewCattleBirthPage.verifyTagNotListed(tag)
  }
)

Then(
  'I am returned to Register new cattle births page',
  async ({ lisFrontOfficeRegisterNewCattleBirthPage }) => {
    await expect(lisFrontOfficeRegisterNewCattleBirthPage.heading).toBeVisible()
  }
)

Then(
  'the Add more animals question has the options Yes and No',
  async ({ lisFrontOfficeRegisterNewCattleBirthPage }) => {
    await expect(
      lisFrontOfficeRegisterNewCattleBirthPage.yesRadio
    ).toBeVisible()
    await expect(lisFrontOfficeRegisterNewCattleBirthPage.noRadio).toBeVisible()
  }
)

When(
  'I select Back from the Register new cattle births page',
  async ({ lisFrontOfficeRegisterNewCattleBirthPage }) => {
    await expect(lisFrontOfficeRegisterNewCattleBirthPage.heading).toBeVisible()
    await lisFrontOfficeRegisterNewCattleBirthPage.backLink.click()
  }
)

Then(
  'I am returned to Check calf details summary page',
  async ({ lisFrontOfficeCheckCalfDetailsPage }) => {
    await expect(lisFrontOfficeCheckCalfDetailsPage.heading).toBeVisible()
  }
)

When(
  'I select Cancel on Draft registrations',
  async ({ lisFrontOfficeRegisterCattleBirthPage }) => {
    await lisFrontOfficeRegisterCattleBirthPage.cancelLink.click()
  }
)

When(
  'I select Continue on Draft registrations',
  async ({ lisFrontOfficeRegisterCattleBirthPage }) => {
    await lisFrontOfficeRegisterCattleBirthPage.continueLink.click()
  }
)

When(
  'I confirm the cancellation',
  async ({ lisFrontOfficeCancelDraftRegistrationPage }) => {
    await expect(
      lisFrontOfficeCancelDraftRegistrationPage.heading
    ).toBeVisible()
    await lisFrontOfficeCancelDraftRegistrationPage.cancelDraftButton.click()
  }
)

When(
  'I select Go back on the cancellation confirmation page',
  async ({ lisFrontOfficeCancelDraftRegistrationPage }) => {
    await expect(
      lisFrontOfficeCancelDraftRegistrationPage.heading
    ).toBeVisible()
    await lisFrontOfficeCancelDraftRegistrationPage.goBackLink.click()
  }
)

Then(
  'I am returned to Register cattle births page',
  async ({ lisFrontOfficeRegisterCattleBirthPage }) => {
    await expect(lisFrontOfficeRegisterCattleBirthPage.heading).toBeVisible()
  }
)

When(
  'I verify reference number {string} is {string}',
  async (
    { lisFrontOfficeRegisterCattleBirthPage },
    referenceNumber: string,
    status: string
  ) => {
    await expect(lisFrontOfficeRegisterCattleBirthPage.heading).toBeVisible()
    await lisFrontOfficeRegisterCattleBirthPage.verifyRegistrationStatus(
      referenceNumber,
      status
    )
  }
)

When(
  'I click on reference number {string} from the history registrations',
  async (
    { lisFrontOfficeRegisterCattleBirthPage },
    referenceNumber: string
  ) => {
    await lisFrontOfficeRegisterCattleBirthPage.clickRegistrationHistoryReferenceLink(
      referenceNumber
    )
  }
)

Then(
  'I verify the submission details page has:',
  async ({ lisFrontOfficeSubmissionDetailsPage }, dataTable: DataTable) => {
    await expect(lisFrontOfficeSubmissionDetailsPage.heading).toBeVisible()
    const expectedDetails = Object.fromEntries(dataTable.rows())
    await lisFrontOfficeSubmissionDetailsPage.verifySummaryDetails(
      expectedDetails
    )
  }
)

Then(
  'I verify the Animals registered table has:',
  async ({ lisFrontOfficeSubmissionDetailsPage }, dataTable: DataTable) => {
    await lisFrontOfficeSubmissionDetailsPage.verifyRegisteredAnimals(
      dataTable.hashes()
    )
  }
)

Then(
  'I verify birth tag number {string} is in {string} status',
  async (
    { lisFrontOfficeRegisterNewCattleBirthPage },
    tagNumber: string,
    status: string
  ) => {
    await expect(lisFrontOfficeRegisterNewCattleBirthPage.heading).toBeVisible()
    await lisFrontOfficeRegisterNewCattleBirthPage.verifyTagStatus(
      tagNumber,
      status
    )
  }
)

Then(
  'I change the {string} of the calf',
  async ({ lisFrontOfficeCheckCalfDetailsPage }, sectionName: string) => {
    await expect(lisFrontOfficeCheckCalfDetailsPage.heading).toBeVisible()
    await lisFrontOfficeCheckCalfDetailsPage.clickChangeLink(sectionName)
  }
)

When(
  'I select Back from the Check calf details page',
  async ({ lisFrontOfficeCheckCalfDetailsPage }) => {
    await lisFrontOfficeCheckCalfDetailsPage.backLink.click()
  }
)

When(
  'the previously entered calf details are still populated:',
  async ({ lisFrontOfficeRegisterCalfDetailsPage }, dataTable: DataTable) => {
    await expect(lisFrontOfficeRegisterCalfDetailsPage.heading).toBeVisible()
    const values = dataTable.rowsHash()
    values['Date of birth'] = resolveInputDate(values['Date of birth'])

    await lisFrontOfficeRegisterCalfDetailsPage.verifySexSelected(values['Sex'])

    await lisFrontOfficeRegisterCalfDetailsPage.verifyInputValues(values, {
      'Animal ear tag number':
        lisFrontOfficeRegisterCalfDetailsPage.animalEarTagInput,
      'Date of birth': lisFrontOfficeRegisterCalfDetailsPage.dateInput,
      'Breed': lisFrontOfficeRegisterCalfDetailsPage.breedInput
    })
  }
)

When(
  'I select Back from the Sire details page',
  async ({ lisFrontOfficeSireDetailsPage }) => {
    await lisFrontOfficeSireDetailsPage.backLink.click()
  }
)

When(
  'the previously entered sire details are still populated:',
  async ({ lisFrontOfficeSireDetailsPage }, dataTable: DataTable) => {
    await expect(lisFrontOfficeSireDetailsPage.heading).toBeVisible()
    const values = dataTable.rowsHash()

    await lisFrontOfficeSireDetailsPage.verifyInputValues(values, {
      'Sire ear tag number':
        lisFrontOfficeSireDetailsPage.sireEarTagNumberInput,
      'Sire name': lisFrontOfficeSireDetailsPage.sireNameInput
    })
  }
)

When(
  'the previously entered Genetic Dam details are still populated:',
  async ({ lisFrontOfficeGeneticDamDetailsPage }, dataTable: DataTable) => {
    await expect(lisFrontOfficeGeneticDamDetailsPage.heading).toBeVisible()
    const values = dataTable.rowsHash()

    await lisFrontOfficeGeneticDamDetailsPage.verifyInputValues(values, {
      'Genetic dam ear tag number':
        lisFrontOfficeGeneticDamDetailsPage.animalEarTagInput
    })
  }
)

When(
  'the previously entered Surrogate Dam details are still populated:',
  async ({ lisFrontOfficeSurrogateDamDetailsPage }, dataTable: DataTable) => {
    await expect(lisFrontOfficeSurrogateDamDetailsPage.heading).toBeVisible()
    const values = dataTable.rowsHash()

    await lisFrontOfficeSurrogateDamDetailsPage.verifyInputValues(values, {
      'Genetic dam ear tag number':
        lisFrontOfficeSurrogateDamDetailsPage.geneticDamEarTagInput,
      'Surrogate dam ear tag number':
        lisFrontOfficeSurrogateDamDetailsPage.surrogateDamEarTagInput
    })
  }
)

When(
  'I select Back from the Dam details page',
  async ({ lisFrontOfficeDamDetailsPage }) => {
    await lisFrontOfficeDamDetailsPage.backLink.click()
  }
)

When(
  'the previously entered Dam type {string} is still checked:',
  async ({ lisFrontOfficeDamDetailsPage }, damType: string) => {
    await expect(lisFrontOfficeDamDetailsPage.heading).toBeVisible()
    await lisFrontOfficeDamDetailsPage.verifyDamTypeSelected(damType)
  }
)

When(
  'I select Back from the Calf details page',
  async ({ lisFrontOfficeRegisterCalfDetailsPage }) => {
    await expect(lisFrontOfficeRegisterCalfDetailsPage.heading).toBeVisible()
    await lisFrontOfficeRegisterCalfDetailsPage.backLink.click()
  }
)

// The Register a cattle birth link is how the journey was started, so it shows we're back
Then(
  'I am returned to the holding overview page',
  async ({ lisFrontOfficeCattleHoldingOverviewPage }) => {
    await expect(
      lisFrontOfficeCattleHoldingOverviewPage.registerCattleBirthLink
    ).toBeVisible()
  }
)

When(
  'I select Back from the Dam type page',
  async ({ lisFrontOfficeDamDetailsPage }) => {
    await lisFrontOfficeDamDetailsPage.backLink.click()
  }
)

// Placeholders for the @fixme send checks: sending a registration doesn't work on lis-dev yet.
// Fill them in when it does. The ear tag stock steps need SQL against lis-dev's Postgres
// (LIS_DEV_POSTGRES_URL, as global.setup.ts uses), so those scenarios are local only.
// Each names its scenario in the error, so it's clear which one reached it
When(
  'the ear tag {string} is marked as used in the ear tag stock',
  ({ $testInfo }, earTag: string) => {
    throw new Error(
      `Not implemented (${$testInfo.title}): mark ${earTag} USED in eartag.eartag, once sending works on lis-dev`
    )
  }
)

Then(
  'the ear tag stock shows {string} as used',
  ({ $testInfo }, earTag: string) => {
    throw new Error(
      `Not implemented (${$testInfo.title}): check ${earTag} is USED in eartag.eartag, once sending works on lis-dev`
    )
  }
)

Then(
  'the registration is refused because ear tag {string} is already in use',
  ({ $testInfo }, earTag: string) => {
    throw new Error(
      `Not implemented (${$testInfo.title}): check the registration is refused for ${earTag}, once sending works on lis-dev`
    )
  }
)
