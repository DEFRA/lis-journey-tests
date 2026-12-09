import { Locator, Page } from '@playwright/test'
import { BasePage } from '../../../base.page'

export class LisFrontOfficeOnOrOffMovementPage extends BasePage {
  readonly heading: Locator
  readonly onMovementRadio: Locator
  readonly offMovementRadio: Locator

  constructor(page: Page) {
    super(page)
    this.heading = page.getByRole('heading', {
      name: 'Select movement type'
    })
    this.onMovementRadio = page.getByRole('radio', {
      name: 'On movement',
      exact: true
    })
    this.offMovementRadio = page.getByRole('radio', {
      name: 'Off movement',
      exact: true
    })
  }

  // Temporary hack: the page keeps the movement type from an earlier scenario, and a radio
  // can't be unticked by clicking, so untick them in the browser. Remove when the cattle
  // move BFF exists and a hook can clear the draft through it, as for births
  async clearMovementType() {
    await Promise.all(
      [this.onMovementRadio, this.offMovementRadio].map((radio) =>
        radio.evaluate((input: HTMLInputElement) => {
          input.checked = false
        })
      )
    )
  }

  async submitMovementDetails(movementType: 'On movement' | 'Off movement') {
    if (movementType === 'On movement') {
      await this.onMovementRadio.check()
    } else {
      await this.offMovementRadio.check()
    }
    await this.continueButton.click()
  }
}
