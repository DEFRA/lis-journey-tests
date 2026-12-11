import { expect, Locator, Page } from '@playwright/test'
import { BasePage } from '../../../base.page'
import { runInOrder } from '../../../../utils/run.in.order'

// Off movements look up the holding's cattle, so the ear tag is a combobox.
// On movements bring cattle in from elsewhere, so it's a plain textbox
const earTagCombobox = (scope: Page | Locator) =>
  scope.getByRole('combobox', { name: 'Ear tag number' })
const earTagField = (scope: Page | Locator) =>
  earTagCombobox(scope).or(
    scope.getByRole('textbox', { name: 'Ear tag number' })
  )

export class LisFrontOfficeMovementDetailsPage extends BasePage {
  readonly heading: Locator
  readonly earTagInput: Locator
  readonly animalItems: Locator
  readonly addAnotherAnimalButton: Locator
  readonly removeButton: Locator
  readonly dateInput: Locator

  constructor(page: Page) {
    super(page)
    this.heading = page.getByRole('heading', { name: 'Movement details' })
    this.earTagInput = earTagField(page)
    // Each animal is a fieldset with a legend, e.g. "Animal 1"
    this.animalItems = page.getByRole('group', { name: /^Animal \d+/ })
    this.addAnotherAnimalButton = page.getByRole('button', {
      name: 'Add another animal'
    })
    this.removeButton = page.getByRole('button', { name: 'Remove' })
    this.dateInput = page.getByRole('textbox', { name: 'Movement date' })
  }

  async submitMovementDetails(
    animals: { earTag: string; movementDate: string }[]
  ) {
    if (animals.length === 0) {
      throw new Error('At least one animal must be provided')
    }

    const currentAnimalCount = await this.earTagInput.count()
    const rowsToAdd = Math.max(animals.length - currentAnimalCount, 0)
    // Each click adds a row, which must appear before the next click
    await runInOrder(Array.from({ length: rowsToAdd }), async (_, index) => {
      await this.addAnotherAnimalButton.click()
      await expect(this.earTagInput).toHaveCount(currentAnimalCount + index + 1)
    })

    let lookupHasNoResults = false
    await runInOrder(animals, async (animal, index) => {
      if (lookupHasNoResults) return

      const animalItem = this.animalItems.nth(index)
      const earTagInput = earTagField(animalItem)
      const isLookup = (await earTagCombobox(animalItem).count()) > 0

      // An empty ear tag leaves the field blank, e.g. to test the missing ear tag error
      if (animal.earTag && isLookup) {
        await this.searchAutocomplete(earTagInput, animal.earTag)
        const suggestion = this.page.getByRole('option', {
          name: animal.earTag,
          exact: true
        })
        const noResults = animalItem
          .getByRole('option')
          .filter({ hasText: 'No results found' })
        await expect(suggestion.or(noResults)).toBeVisible()
        if (await noResults.isVisible()) {
          lookupHasNoResults = true
          return
        }
        await suggestion.click()
        await expect(earTagInput).toHaveValue(animal.earTag)
      } else if (animal.earTag) {
        await earTagInput.fill(animal.earTag)
        await expect(earTagInput).toHaveValue(animal.earTag)
      }

      const movementDateInput = this.dateInput.nth(index)
      await movementDateInput.fill(animal.movementDate)
      await expect(movementDateInput).toHaveValue(animal.movementDate)
    })

    // An ear tag not in the lookup only shows "No results found", so stop
    // here and leave it on screen for the next step to check
    if (lookupHasNoResults) return

    await this.continueButton.click()
  }

  // Temporary hack: the page keeps the animals from an earlier scenario, so remove all but
  // the first row and clear it. Remove when the cattle move BFF exists and a hook can clear
  // the draft through it, as for births
  async clearMovementDetails() {
    const rowCount = await this.animalItems.count()
    // Each removal re-renders the page, which must finish before the next click
    await runInOrder(
      Array.from({ length: Math.max(rowCount - 1, 0) }),
      async (_, index) => {
        await this.pressRemove(this.animalItems.last())
        await expect(this.animalItems).toHaveCount(rowCount - index - 1)
      }
    )
    await this.earTagInput.first().clear()
    await this.dateInput.first().clear()
  }

  async removeAnimals(animals: string[]) {
    if (animals.length === 0) {
      throw new Error('At least one animal identifier must be provided')
    }

    if (new Set(animals).size !== animals.length) {
      throw new Error('Animal identifiers to remove must be unique')
    }

    // Removes one at a time, as each removal renumbers the rows
    await runInOrder(animals, async (identifier) => {
      const animalNumber = new RegExp(/^animal\s+(\d+)$/i).exec(identifier)?.[1]
      const items = await this.animalItems.all()

      // Only reads the rows, so all rows are checked at once
      const matches = await Promise.all(
        items.map(async (animalItem) => {
          const earTag = await earTagField(animalItem).inputValue()
          const legend = (await animalItem.locator('legend').innerText()).trim()
          const matchesAnimalNumber =
            animalNumber !== undefined &&
            new RegExp(
              String.raw`^Animal\s+${animalNumber}(?:\s+of\s+\d+)?$`,
              'i'
            ).test(legend)
          return earTag === identifier || matchesAnimalNumber
        })
      )

      const matchingItem = items[matches.indexOf(true)]
      if (!matchingItem) {
        throw new Error(`No animal found matching "${identifier}"`)
      }
      await this.pressRemove(matchingItem)
      await expect(this.animalItems).toHaveCount(items.length - 1)
    })
  }

  // Remove posts the form, so this waits for the post to know it was submitted.
  // It presses Enter rather than clicking: on an off movement, a focused ear tag lookup shows
  // its suggestions inline, which pushes the Remove buttons below it down. A click's mouse down
  // closes the suggestions, the button moves back up before the mouse up, and no click happens
  // (the button only gets focus). Enter works wherever the button ends up
  private async pressRemove(animalItem: Locator) {
    await Promise.all([
      this.page.waitForResponse(
        (response) =>
          response.request().method() === 'POST' &&
          response.url().includes('/movement-details')
      ),
      animalItem.getByRole('button', { name: /^Remove/ }).press('Enter')
    ])
  }
}
