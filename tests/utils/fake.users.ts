export const fakeUsers = {
  standard: {
    email: 'joe.helpdesk@defra.gov.uk',
    name: 'Joe Helpdesk',
    hint: 'Standard back-office user'
  },
  noRole: {
    email: 'no.role@defra.gov.uk',
    name: 'No Role',
    hint: 'Corporate user with no assigned back-office role'
  },
  internal: {
    email: 'norman.o.robertson@defra.gov.uk',
    name: 'Norman O Robertson',
    hint: 'Internal test role'
  },
  singleCph: {
    email: 'defralivestock+oakfield@gmail.com',
    // The user's ID at lis-dev's fake Defra ID (fake/idp/data/fixtures/defra-ci.json)
    sub: '3a6f0e9b-fc47-4537-b904-8b98a88a67fe',
    name: 'Oakfield Farmer',
    hint: 'User with a single holding'
  },
  multipleCph: {
    email: 'defralivestock+fairfield@gmail.com',
    sub: 'ca73c5f5-2b5e-4944-ac6a-dcc979e6ed10',
    name: 'Fairfield Farmer',
    hint: 'User with multiple holdings'
  },
  noCph: {
    email: 'defralivestock+noholdings@gmail.com',
    name: 'Test Farmer',
    hint: 'User with no linked holdings'
  },
  // Not on the front office hub's allow-list, so signing in shows the access denied page
  unapprovedCph: {
    email: 'defralivestock+unapproved@gmail.com',
    name: 'Unapproved Farmer',
    hint: 'User not on the approved list'
  }
}
