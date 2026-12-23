import { Locator, Page } from '@playwright/test'
import { BasePage } from '../../base.page'

export class LisFrontOfficeCattleHoldingOverviewPage extends BasePage {
  readonly heading: Locator
  readonly overviewTab: Locator
  readonly activityHistoryTab: Locator
  readonly holdingDetailsTab: Locator
  readonly cattleOnHoldingAmount: Locator
  readonly cattleOnHoldingLink: Locator
  readonly inProgressAmount: Locator
  readonly inProgressLink: Locator
  readonly cattleErrorsAmount: Locator
  readonly cattleErrorsLink: Locator
  readonly registerCattleBirthLink: Locator
  readonly reportCattleMovementLink: Locator
  readonly reportCattleDeathLink: Locator
  readonly downloadListOfCattleOnYourHoldingLink: Locator
  readonly govUkGuidanceForCattleLink: Locator
  readonly contactBcmsLink: Locator
  // Set when the Cattle on holding link is clicked, for comparing with the list
  cattleOnHoldingCount?: number

  constructor(page: Page) {
    super(page)
    this.overviewTab = page.getByRole('link', { name: 'Overview' })
    this.holdingDetailsTab = page.getByRole('link', { name: 'Holding details' })
    this.activityHistoryTab = page.getByRole('link', {
      name: 'Activity history'
    })
    this.heading = page.getByRole('heading', { name: 'Cattle' })
    this.cattleOnHoldingAmount = page.locator('.lis-status-card__number').nth(0)
    this.cattleOnHoldingLink = page.getByRole('link', {
      name: 'Cattle on holding'
    })
    this.inProgressAmount = page.locator('.lis-status-card__number').nth(1)
    this.inProgressLink = page.getByRole('link', {
      name: 'In progress'
    })
    this.cattleErrorsAmount = page.locator('.lis-status-card__number').nth(2)
    this.cattleErrorsLink = page.getByRole('link', {
      name: 'Cattle errors'
    })
    this.registerCattleBirthLink = page.getByRole('link', {
      name: 'Register a cattle birth'
    })
    this.reportCattleMovementLink = page.getByRole('link', {
      name: 'Report a cattle movement'
    })
    this.reportCattleDeathLink = page.getByRole('link', {
      name: 'Report a cattle death'
    })
    this.downloadListOfCattleOnYourHoldingLink = page.getByRole('link', {
      name: 'Download a list of cattle on'
    })
    this.govUkGuidanceForCattleLink = page.getByRole('link', {
      name: 'GOV.UK guidance for cattle'
    })
    this.contactBcmsLink = page.getByRole('link', { name: 'Contact BCMS' })
  }

  async selectLink(linkName: string) {
    await this.page.getByRole('link', { name: linkName }).click()
  }
}
