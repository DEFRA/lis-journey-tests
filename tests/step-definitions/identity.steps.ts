import { Given, When } from '../fixtures/test.fixture'

Given(
  'I am authenticated as a back office {} user',
  async (
    { lisBackOfficeHomePage, lisBackOfficeIdentityPage },
    userRole: string
  ) => {
    await lisBackOfficeHomePage.navigateToHomePage()
    await lisBackOfficeIdentityPage.authenticate(userRole)
    await lisBackOfficeHomePage.verifySignedIn()
  }
)

Given(
  'I am authenticated as a front office user with {word} CPH holding(s)',
  async (
    { lisFrontOfficeHomePage, lisFrontOfficeIdentityPage },
    userRole: string
  ) => {
    await lisFrontOfficeHomePage.navigateToHomePage()
    await lisFrontOfficeHomePage.clickStartNowLink()
    await lisFrontOfficeIdentityPage.authenticate(userRole)
    await lisFrontOfficeHomePage.verifySignedIn()
  }
)

// Signs in without checking the result, for when sign-in is expected to fail,
// e.g. the error page shown when a back end is down
When(
  'I sign in as a front office user with a {word} CPH holding',
  async (
    { lisFrontOfficeHomePage, lisFrontOfficeIdentityPage },
    userRole: string
  ) => {
    await lisFrontOfficeHomePage.navigateToHomePage()
    await lisFrontOfficeHomePage.clickStartNowLink()
    await lisFrontOfficeIdentityPage.authenticate(userRole)
  }
)

// Unapproved Farmer, who isn't on the front office allow-list (fake users: unapprovedCph)
When(
  'I sign in as a front office user who is not on the approved list',
  async ({ lisFrontOfficeHomePage, lisFrontOfficeIdentityPage }) => {
    await lisFrontOfficeHomePage.navigateToHomePage()
    await lisFrontOfficeHomePage.clickStartNowLink()
    await lisFrontOfficeIdentityPage.authenticate('unapproved')
  }
)

Given(
  'I am authenticated as a front office user with a {word} CPH holding',
  async (
    { lisFrontOfficeHomePage, lisFrontOfficeIdentityPage },
    userRole: string
  ) => {
    await lisFrontOfficeHomePage.navigateToHomePage()
    await lisFrontOfficeHomePage.clickStartNowLink()
    await lisFrontOfficeIdentityPage.authenticate(userRole)
    await lisFrontOfficeHomePage.verifySignedIn()
  }
)
