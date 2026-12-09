import { expect, Locator, Page } from '@playwright/test'
import { BasePage } from '../../../base.page'

export class LisFrontOfficeCheckMovementDetailsPage extends BasePage {
  readonly heading: Locator
  readonly cancelBirthRegistrationButton: Locator

  constructor(page: Page) {
    super(page)
    this.heading = page.getByRole('heading', { name: 'Check movement details' })
    this.cancelBirthRegistrationButton = page.getByRole('button', {
      name: 'Cancel birth registration'
    })
  }

  // Each animal is a summary card headed e.g. "Animal 1". The card has no role, so it's found by class
  animalCard(animal: string) {
    return this.page.locator('.govuk-summary-card').filter({
      has: this.page.getByRole('heading', { name: animal, exact: true })
    })
  }

  // The date row is "On movement date" or "Off movement date", so it's matched by its ending.
  // The key's text has spaces and line breaks around it, which a regex must allow for
  animalRow(animal: string, field: 'ear tag number' | 'movement date') {
    const keyElement = this.page.locator('.govuk-summary-list__key')
    const key =
      field === 'ear tag number'
        ? keyElement.getByText('Ear tag number', { exact: true })
        : keyElement.getByText(/movement date\s*$/)
    return this.animalCard(animal)
      .locator('.govuk-summary-list__row')
      .filter({ has: key })
  }

  async verifyAnimalDetail(
    animal: string,
    field: 'ear tag number' | 'movement date',
    expectedValue: string
  ) {
    await expect(
      this.animalRow(animal, field).locator('.govuk-summary-list__value')
    ).toHaveText(expectedValue)
  }

  // Each Change link names what it changes, e.g. "Change movement type" or "Change animal 1"
  async clickChangeLink(sectionName: string) {
    await this.page
      .getByRole('link', { name: new RegExp(`^Change ${sectionName}$`, 'i') })
      .click()
  }
}
