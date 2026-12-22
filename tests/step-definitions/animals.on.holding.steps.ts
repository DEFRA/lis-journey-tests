import { Then, When } from '../fixtures/test.fixture'
import { expect } from '@playwright/test'
import { DataTable } from 'playwright-bdd'
import { LisFrontOfficeAnimalsOnHoldingPage } from '../page-objects/front-office/animals.on.holding.page'

Then(
  'the Animals on Holding caption should display {string}',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }, expectedCaption: string) => {
    await expect(lisFrontOfficeAnimalsOnHoldingPage.headingCaption).toHaveText(
      expectedCaption
    )
  }
)

Then(
  'the heading should display {string}',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }, expectedHeading: string) => {
    await expect(lisFrontOfficeAnimalsOnHoldingPage.heading).toHaveText(
      expectedHeading
    )
  }
)

Then(
  'I should be able to search for an animal using ear tag, sex or breed',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }) => {
    await lisFrontOfficeAnimalsOnHoldingPage.verifySearchCapabilities()
  }
)

Then(
  'I should see the following Animals on Holding:',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }, dataTable: DataTable) => {
    const expectedDAnimalsOnHolding = dataTable.hashes()
    await lisFrontOfficeAnimalsOnHoldingPage.verifyAnimalsOnHolding(
      expectedDAnimalsOnHolding
    )
  }
)

When(
  'I search using search term {string}',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }, searchTerm: string) => {
    await lisFrontOfficeAnimalsOnHoldingPage.searchUsing(searchTerm)
  }
)

Then(
  'I should see the following search results for {string}:',
  async (
    { lisFrontOfficeAnimalsOnHoldingPage },
    searchTerm: string,
    dataTable: DataTable
  ) => {
    const expectedDAnimalsOnHoldingSearchResult = dataTable.hashes()
    await lisFrontOfficeAnimalsOnHoldingPage.verifyAnimalsOnHoldingSearchResult(
      searchTerm,
      expectedDAnimalsOnHoldingSearchResult
    )
  }
)

Then(
  'I should see no results returned for search term {string}',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }, searchTerm: string) => {
    await lisFrontOfficeAnimalsOnHoldingPage.verifyNoResultsForSearchTerm(
      searchTerm
    )
  }
)

// The steps below check rules rather than exact animals, so they keep working when the
// data changes, e.g. on dev, where developers add and remove animals all the time

Then(
  'the Animals on Holding table has the columns:',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }, dataTable: DataTable) => {
    const [expectedHeaders] = dataTable.raw()
    expect(await lisFrontOfficeAnimalsOnHoldingPage.tableHeaders()).toEqual(
      expectedHeaders
    )
  }
)

Then(
  "every animal's Age matches its Date of birth",
  async ({ lisFrontOfficeAnimalsOnHoldingPage }) => {
    const animals = await lisFrontOfficeAnimalsOnHoldingPage.allAnimalsListed()
    expect(animals.length, 'need at least 1 animal to check').toBeGreaterThan(0)
    for (const animal of animals) {
      expect(
        animal['Age'],
        `Age of ${animal['Ear tag number']}, born ${animal['Date of birth']}`
      ).toBe(
        lisFrontOfficeAnimalsOnHoldingPage.formatDateYearMonth(
          animal['Date of birth']
        )
      )
    }
  }
)

const withoutSpaces = (text: string) => text.replaceAll(' ', '')

async function firstListedAnimal(
  animalsOnHoldingPage: LisFrontOfficeAnimalsOnHoldingPage
) {
  // The pagination text shows once the list has loaded, e.g. just after the link was clicked
  await expect(animalsOnHoldingPage.paginationInfo).toBeVisible()
  const [animal] = await animalsOnHoldingPage.animalsOnThisPage()
  if (!animal) {
    throw new Error('No animals listed')
  }
  return animal
}

// Snapshot of the whole list, taken in the scenario just before the search, so the expected
// search results can be worked out from the data dev has right now
When(
  'I note every animal on the holding',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }) => {
    await lisFrontOfficeAnimalsOnHoldingPage.noteAllAnimals()
  }
)

// The herd number is the 6 digits after the country code, e.g. 220001 in "UK 220001 100003".
// It is usually shared by several animals, so it makes a good partial search
When(
  'I search for the herd number of the first noted animal',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }) => {
    const [animal] = lisFrontOfficeAnimalsOnHoldingPage.notedAnimalsOrFail()
    await lisFrontOfficeAnimalsOnHoldingPage.searchUsing(
      withoutSpaces(animal['Ear tag number']).slice(2, 8)
    )
  }
)

// Compares the search results, on every page, with the noted animals that should match.
// Sorted by ear tag first, so the order the results come back in does not matter
async function verifySearchReturnsExactly(
  animalsOnHoldingPage: LisFrontOfficeAnimalsOnHoldingPage,
  shouldMatch: (animal: Record<string, string>) => boolean
) {
  const searchTerm = animalsOnHoldingPage.lastSearchTerm ?? ''
  const expected = animalsOnHoldingPage.notedAnimalsOrFail().filter(shouldMatch)
  await animalsOnHoldingPage.verifySearchResultCount(
    expected.length,
    searchTerm
  )
  if (expected.length === 0) {
    return
  }

  const byEarTag = (a: Record<string, string>, b: Record<string, string>) =>
    a['Ear tag number'].localeCompare(b['Ear tag number'])
  const actual = await animalsOnHoldingPage.allAnimalsListed()
  expect([...actual].sort(byEarTag)).toEqual([...expected].sort(byEarTag))
}

// Ignores letter case, as dev has both "Male" and "male"
Then(
  'the search returns exactly the noted animals whose Sex is {string}',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }, sex: string) => {
    await verifySearchReturnsExactly(
      lisFrontOfficeAnimalsOnHoldingPage,
      (animal) => animal['Sex'].toLowerCase() === sex.toLowerCase()
    )
  }
)

// Ignores spaces and letter case, as the search does
Then(
  'the search returns exactly the noted animals whose ear tag contains the search term',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }) => {
    const normalise = (text: string) => withoutSpaces(text).toLowerCase()
    const searchTerm = normalise(
      lisFrontOfficeAnimalsOnHoldingPage.lastSearchTerm ?? ''
    )
    await verifySearchReturnsExactly(
      lisFrontOfficeAnimalsOnHoldingPage,
      (animal) => normalise(animal['Ear tag number']).includes(searchTerm)
    )
  }
)

// Works from any ear tag, with or without spaces, e.g. "UK 200000 000001" or "UK32453700001"
const earTagWritings: Record<string, (earTag: string) => string> = {
  'without spaces': (earTag) => withoutSpaces(earTag),
  'with a space after the country code': (earTag) =>
    `${withoutSpaces(earTag).slice(0, 2)} ${withoutSpaces(earTag).slice(2)}`,
  'in lower case': (earTag) => earTag.toLowerCase(),
  'without spaces in lower case': (earTag) =>
    withoutSpaces(earTag).toLowerCase()
}

When(
  'I search for an ear tag from the list written {string}',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }, writing: string) => {
    const write = earTagWritings[writing]
    if (!write) {
      throw new Error(
        `Unknown way of writing an ear tag: "${writing}". Use one of: ${Object.keys(earTagWritings).join(', ')}`
      )
    }

    const animal = await firstListedAnimal(lisFrontOfficeAnimalsOnHoldingPage)
    lisFrontOfficeAnimalsOnHoldingPage.selectedAnimal = animal
    await lisFrontOfficeAnimalsOnHoldingPage.searchUsing(
      write(animal['Ear tag number'])
    )
  }
)

Then(
  'the search finds only that animal',
  async ({ lisFrontOfficeAnimalsOnHoldingPage }) => {
    const { selectedAnimal, lastSearchTerm } =
      lisFrontOfficeAnimalsOnHoldingPage
    await lisFrontOfficeAnimalsOnHoldingPage.verifySearchResultCount(
      1,
      lastSearchTerm ?? ''
    )
    expect(
      await lisFrontOfficeAnimalsOnHoldingPage.animalsOnThisPage()
    ).toEqual([selectedAnimal])
  }
)

When(
  "I click the first animal's ear tag link",
  async ({ page, lisFrontOfficeAnimalsOnHoldingPage }) => {
    const animal = await firstListedAnimal(lisFrontOfficeAnimalsOnHoldingPage)
    lisFrontOfficeAnimalsOnHoldingPage.selectedAnimal = animal
    await page
      .getByRole('link', { name: animal['Ear tag number'], exact: true })
      .click()
  }
)
