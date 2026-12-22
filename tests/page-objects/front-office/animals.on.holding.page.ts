import { expect, Locator, Page } from '@playwright/test'
import { BasePage } from '../base.page'
import { parseExpectedAnimalValue } from '../../utils/expected-animal-value'

type PaginationState = {
  itemCounter: number
  pageNumber: number
  paginationStart: number
  offset: number
}

export class LisFrontOfficeAnimalsOnHoldingPage extends BasePage {
  readonly heading: Locator
  readonly searchLabel: Locator
  readonly searchHint: Locator
  readonly searchInput: Locator
  readonly searchInsetInfo: Locator
  readonly nextPaginationLink: Locator
  readonly previousPaginationLink: Locator
  readonly searchButton: Locator
  // e.g. "Showing 1 to 25 of 43 results"
  readonly paginationInfo: Locator
  // The animal picked from the list at runtime, so later steps can check it
  selectedAnimal?: Record<string, string>
  lastSearchTerm?: string
  // Snapshot of every animal listed, taken during the scenario
  notedAnimals?: Record<string, string>[]

  constructor(page: Page) {
    super(page)
    this.heading = page.getByRole('heading', {
      name: 'Cattle on holding',
      exact: true
    })
    this.searchLabel = page.getByText('Search cattle on your holding', {
      exact: true
    })
    this.searchHint = page.getByText(
      'Use all or part of the animal ear tag number, for example the last 3 digits, or search by sex or breed.',
      { exact: true }
    )
    this.searchInput = page.getByRole('searchbox', {
      name: 'Search cattle on your holding'
    })
    this.searchInsetInfo = page.getByText(
      'Changes may take up to 24 hours to move from ‘In progress’ to ‘Cattle on holding’ and to flag any cattle with errors.',
      { exact: true }
    )
    this.nextPaginationLink = page.getByRole('link', { name: 'Next page' })
    this.previousPaginationLink = page.getByRole('link', {
      name: 'Previous page'
    })
    this.searchButton = page.getByRole('button', {
      name: 'Search',
      exact: true
    })
    this.paginationInfo = page.getByText(/^Showing \d+ to \d+ of \d+ results?$/)
  }

  // The total from the pagination text, which covers every page
  async totalListed() {
    const text = (await this.paginationInfo.textContent()) ?? ''
    const match = /of (\d+) result/.exec(text)
    if (!match) {
      throw new Error(`Unexpected pagination text: "${text}"`)
    }
    return Number(match[1])
  }

  async tableHeaders() {
    const headers = await this.page.locator('table thead th').allInnerTexts()
    return headers.map((header) => header.trim())
  }

  // Reads the rows on the current page, keyed by column heading
  async animalsOnThisPage() {
    const headers = await this.tableHeaders()
    const rows = await this.page.locator('table tbody tr').all()
    return Promise.all(
      rows.map(async (row) => {
        const cells = await row.locator('td').allInnerTexts()
        return Object.fromEntries(
          headers.map((header, index) => [header, cells[index]?.trim() ?? ''])
        )
      })
    )
  }

  // Reads the rows on every page, following Next page until there is none.
  // Leaves the browser on the last page
  async allAnimalsListed(): Promise<Record<string, string>[]> {
    await expect(this.paginationInfo).toBeVisible()
    const animals = await this.animalsOnThisPage()
    if (!(await this.nextPaginationLink.isVisible())) {
      return animals
    }

    const previousPage = (await this.paginationInfo.textContent()) ?? ''
    await this.nextPaginationLink.click()
    await expect(this.paginationInfo).not.toHaveText(previousPage)
    return [...animals, ...(await this.allAnimalsListed())]
  }

  // Reads every page, then goes back to the page it started on
  async noteAllAnimals() {
    const startUrl = this.page.url()
    this.notedAnimals = await this.allAnimalsListed()
    if (this.page.url() !== startUrl) {
      await this.page.goto(startUrl)
    }
  }

  notedAnimalsOrFail() {
    if (!this.notedAnimals?.length) {
      throw new Error(
        'No animals noted: use "I note every animal on the holding" first, on a holding with animals'
      )
    }
    return this.notedAnimals
  }

  async verifySearchResultCount(count: number, searchTerm: string) {
    await expect(
      this.page.getByText(this.searchResultCount(count, searchTerm))
    ).toBeVisible()
  }

  async verifySearchCapabilities() {
    await expect(this.searchLabel).toHaveText('Search cattle on your holding')
    await expect(this.searchHint).toHaveText(
      'Use all or part of the animal ear tag number, for example the last 3 digits, or search by sex or breed.'
    )
    await expect(this.searchInput).toBeVisible()
    await expect(this.searchInsetInfo).toHaveText(
      'Changes may take up to 24 hours to move from ‘In progress’ to ‘Cattle on holding’ and to flag any cattle with errors.'
    )
  }

  async verifyAnimalsOnHolding(
    expectedAnimalsOnHolding: Record<string, string>[]
  ) {
    if (expectedAnimalsOnHolding.length === 0) {
      throw new Error('Expected animals on holding list cannot be empty')
    }

    await this.verifyAnimalsOnHoldingHeaders(
      Object.keys(expectedAnimalsOnHolding[0])
    )

    const paginationState = {
      itemCounter: 0,
      pageNumber: 1,
      paginationStart: 1,
      offset: Math.min(25, expectedAnimalsOnHolding.length)
    }
    const totalNumberOfItems = expectedAnimalsOnHolding.length

    await this.verifyPaginationInformation(
      paginationState.paginationStart,
      paginationState.offset,
      totalNumberOfItems
    )

    await expectedAnimalsOnHolding.reduce(
      (verification, expectedAnimal, animalIndex) =>
        verification.then(async () => {
          await this.moveToNextPageIfNeeded(
            animalIndex,
            paginationState,
            totalNumberOfItems
          )
          await this.verifyAnimalRow(
            expectedAnimal,
            paginationState,
            totalNumberOfItems
          )
        }),
      Promise.resolve()
    )
  }

  private async moveToNextPageIfNeeded(
    animalIndex: number,
    paginationState: PaginationState,
    totalNumberOfItems: number
  ) {
    if (paginationState.itemCounter !== 25) {
      return
    }

    await this.nextPaginationLink.scrollIntoViewIfNeeded()
    await this.nextPaginationLink.click()

    paginationState.itemCounter = 0
    paginationState.pageNumber += 1
    await this.page.waitForURL(
      `**sort=ear_tag&direction=asc&page=${paginationState.pageNumber}`
    )
    paginationState.paginationStart = animalIndex + 1
    paginationState.offset = Math.min(
      paginationState.paginationStart + 24,
      totalNumberOfItems
    )
    await this.verifyPaginationInformation(
      paginationState.paginationStart,
      paginationState.offset,
      totalNumberOfItems
    )
  }

  private async verifyAnimalRow(
    expectedAnimal: Record<string, string>,
    paginationState: PaginationState,
    totalNumberOfItems: number
  ) {
    const rows = await this.page.locator('table tbody tr').all()
    await this.verifyNextAndPreviousLinkBehavior(
      paginationState.paginationStart,
      rows.length,
      totalNumberOfItems
    )

    const row = rows[paginationState.itemCounter]
    if (!row) {
      throw new Error(
        `Expected animal row ${paginationState.itemCounter + 1} on the page`
      )
    }

    await row.scrollIntoViewIfNeeded()
    const columns = await row.locator('td').all()
    const values = Object.values(expectedAnimal)
    expect(columns).toHaveLength(values.length)

    await Promise.all(
      columns.map(async (column, columnIndex) => {
        const expectedValue = values[columnIndex]
        if (expectedValue === undefined) {
          throw new Error(
            `Expected value missing for animal column ${columnIndex + 1}`
          )
        }

        await this.verifyAnimalColumnValue(column, expectedValue)
      })
    )

    paginationState.itemCounter += 1
  }

  private async verifyAnimalColumnValue(
    column: Locator,
    expectedValue: string
  ) {
    const actualValue = (await column.textContent())?.trim()
    const parsedExpectedValue = parseExpectedAnimalValue(expectedValue)
    if (parsedExpectedValue.type === 'date') {
      const birthDateYearMonth = this.formatDateYearMonth(
        parsedExpectedValue.value
      )
      expect(actualValue).toEqual(birthDateYearMonth)
      return
    }

    expect(actualValue).toEqual(parsedExpectedValue.value)
  }

  private async verifyAnimalsOnHoldingHeaders(expectedHeaders: string[]) {
    const tableHeaders = await this.page.locator('table thead tr th').all()
    expect(tableHeaders).toHaveLength(expectedHeaders.length)

    const actualHeaders = await Promise.all(
      tableHeaders.map(async (tableHeader) =>
        (await tableHeader.textContent())?.trim()
      )
    )

    for (const [index, expectedHeader] of expectedHeaders.entries()) {
      expect(actualHeaders[index]).toEqual(expectedHeader)
    }
  }

  private async verifyPaginationInformation(
    start: number,
    offSet: number,
    totalNoOfItems: number
  ) {
    // A single page uses the same wording, e.g. "Showing 1 to 16 of 16 results"
    const expectedString = `Showing ${start} to ${offSet} of ${totalNoOfItems} result${totalNoOfItems > 1 ? 's' : ''}`
    const paginationInfo = this.page.getByText(expectedString)
    await paginationInfo.scrollIntoViewIfNeeded()
    await expect(paginationInfo).toBeVisible()
  }

  private async verifyNextAndPreviousLinkBehavior(
    startCounter: number,
    rowCount: number,
    totalNumberOfItems: number
  ) {
    const hasNextPage = startCounter + rowCount - 1 < totalNumberOfItems
    if (hasNextPage) {
      await expect(this.nextPaginationLink).toBeVisible()
    } else {
      await expect(this.nextPaginationLink).not.toBeVisible()
    }

    if (startCounter === 1) {
      await expect(this.previousPaginationLink).not.toBeVisible()
    } else {
      await expect(this.previousPaginationLink).toBeVisible()
    }
  }

  async searchUsing(searchTerm: string) {
    this.lastSearchTerm = searchTerm
    await this.searchInput.fill(searchTerm)
    await this.searchButton.click()
  }

  async verifyAnimalsOnHoldingSearchResult(
    searchTerm: string,
    expectedSearchResults: Record<string, string>[]
  ) {
    await expect(
      this.page.getByText(
        this.searchResultCount(expectedSearchResults.length, searchTerm)
      )
    ).toBeVisible()
    await expect(
      this.page.getByRole('link', { name: 'Clear search' })
    ).toBeVisible()
    await this.verifyAnimalsOnHolding(expectedSearchResults)
  }

  async verifyNoResultsForSearchTerm(searchTerm: string) {
    await expect(
      this.page.getByText(this.searchResultCount(0, searchTerm))
    ).toBeVisible()
  }

  // e.g. "16 registered cattle records match ‘male’". The page uses curly quotes.
  // The singular "1 registered cattle record matches" is assumed: no scenario has shown it yet
  private searchResultCount(count: number, searchTerm: string) {
    const records = count === 1 ? 'record matches' : 'records match'
    return `${count} registered cattle ${records} ‘${searchTerm}’`
  }
}
