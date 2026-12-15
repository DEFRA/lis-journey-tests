import { Before } from '../fixtures/test.fixture'

// Tests skipped here rather than with a skip tag on the whole feature, so they still show in
// the test list and the Playwright runner as skipped, with the reason, instead of disappearing
// from them (playwright-bdd doesn't generate a feature when every scenario in it is skipped).

// @localonly: needs something only a local lis-dev run has, so skipped in CI and on CDP: the ear tags
// local runs seed (bin/seed-local-eartags.sql, run by Playwright's global setup when
// ENVIRONMENT=local), lis-fake-service's unusual holdings and cattle, or lis-dev's broken services
// (its journey-tests compose profile)
Before({ tags: '@localonly' }, ({ $testInfo }) => {
  $testInfo.skip(
    process.env.isLocal !== 'true',
    'Local only: needs test data or services that only a local lis-dev run has (see skipped.tests.hooks.ts)'
  )
})

// @nomvpdata: the MVP has no data for these yet. Remove the tag once the data is there
Before({ tags: '@nomvpdata' }, ({ $testInfo }) => {
  $testInfo.skip(
    true,
    'No data in the MVP yet: remove @nomvpdata once there is (see the note at the top of the feature)'
  )
})
