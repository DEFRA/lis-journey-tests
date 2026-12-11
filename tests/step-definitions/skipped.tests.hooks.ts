import { Before } from '../fixtures/test.fixture'

// Tests skipped here rather than with a skip tag on the whole feature, so they still show in
// the test list and the Playwright runner as skipped, with the reason, instead of disappearing
// from them (playwright-bdd doesn't generate a feature when every scenario in it is skipped).

// @manual: only run by hand, usually after a temporary lis-dev change (the notes at the top of each
// feature say what to set up and how to run them), so skipped unless RUN_MANUAL_TESTS=true
Before({ tags: '@manual' }, ({ $testInfo }) => {
  $testInfo.skip(
    process.env.RUN_MANUAL_TESTS !== 'true',
    'Run by hand only: see the notes at the top of the feature, then run with RUN_MANUAL_TESTS=true'
  )
})

// @localonly: needs the test data that only local runs seed (bin/seed-local-eartags.sql, run by
// Playwright's global setup when ENVIRONMENT=local), so skipped in CI and on CDP
Before({ tags: '@localonly' }, ({ $testInfo }) => {
  $testInfo.skip(
    process.env.isLocal !== 'true',
    'Local only: needs the ear tags that local runs seed (bin/seed-local-eartags.sql)'
  )
})

// @nomvpdata: the MVP has no data for these yet. Remove the tag once the data is there
Before({ tags: '@nomvpdata' }, ({ $testInfo }) => {
  $testInfo.skip(
    true,
    'No data in the MVP yet: remove @nomvpdata once there is (see the note at the top of the feature)'
  )
})
