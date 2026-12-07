# Scheduled maintenance: while the front office hub is in maintenance, every page except the health
# check answers "Sorry, the service is unavailable" with a 503, before sign-in, so no user is needed.
# There are no ACs yet, so the checks follow the story and the page as built.
#
# Skipped unless RUN_MANUAL_TESTS=true (@manual, see skipped.tests.hooks.ts), so the tests
# still show in the runner as skipped. Maintenance is a hub setting read at start-up, so it needs a
# temporary lis-dev change, and every other front office test fails while it is on. Nothing in lis-dev is
# committed: local.env is git-ignored, and is deleted again straight after the hub restarts.
#
# With a return time (@maintenancewithtime, 4 tests):
# 1. In lis-dev, create .tools/compose/local.env (only the front office hub and the cattle front ends
#    read it, and the front ends ignore these settings, so the back office is unaffected) with:
#      MAINTENANCE_ENABLED=true
#      MAINTENANCE_AVAILABLE_FROM=2026-11-19T09:00
# 2. In lis-dev, run: docker compose up -d lis-hubs-front-office
#    Then delete local.env: the running hub keeps the settings until it is recreated.
# 3. Check https://front-office.lis.defra/ shows "Sorry, the service is unavailable" with
#    "You will be able to use the service from 9am on Thursday 19 November 2026."
# 4. Run:
#      PowerShell: $env:RUN_MANUAL_TESTS="true"; npx playwright test --grep "@maintenancewithtime" --project chromium
#      Git Bash:   RUN_MANUAL_TESTS=true npx playwright test --grep "@maintenancewithtime" --project chromium
#
# Without a return time (@maintenancenotime, 1 test):
# 5. Repeat steps 1 and 2 with only MAINTENANCE_ENABLED=true in local.env.
# 6. Check the page now says "You will be able to use the service later.", then run:
#      PowerShell: $env:RUN_MANUAL_TESTS="true"; npx playwright test --grep "@maintenancenotime" --project chromium
#      Git Bash:   RUN_MANUAL_TESTS=true npx playwright test --grep "@maintenancenotime" --project chromium
#
# Afterwards:
# 7. In lis-dev, with no local.env, run docker compose up -d lis-hubs-front-office to end maintenance.
#
# In the VS Code Playwright runner, add "RUN_MANUAL_TESTS": "true" to playwright.env in your
# settings.json instead, and take it out again afterwards. In PowerShell, $env: lasts for the whole
# terminal session, so run Remove-Item Env:RUN_MANUAL_TESTS afterwards.
#
# The story also says users can "clear local data or sign out". The page has neither (its template
# has no buttons, and it shows before sign-in), so that isn't tested: check with the BA.
@manual @ui @frontoffice @dev @errorpages
Feature: Error pages - Scheduled maintenance

    @maintenancewithtime
    Scenario Outline: Scheduled maintenance - <page> - "Sorry, the service is unavailable" page with the return time
        When I open "<path>" on the front office, which responds with status 503
        Then the page title is "Sorry, the service is unavailable - Livestock Information"
        And I should see the heading "Sorry, the service is unavailable"
        And I should see the message "You will be able to use the service from 9am on Thursday 19 November 2026."
        And I should see the message "Contact the British Cattle Movement Service (BCMS) if you need to speak to someone about your account."
        And the "British Cattle Movement Service (BCMS)" link goes to "https://www.gov.uk/government/organisations/british-cattle-movement-service"
        And the "Livestock Information" link goes to "/"
        And the page has no unfilled placeholders
        And the page has no prototype controls

        Examples:
            | page               | path                         |
            | home page          | /                            |
            | a holding's cattle | /cattle/holdings/22/001/0001 |

    # The health check stays up so the platform doesn't restart the hub
    @maintenancewithtime
    Scenario: Scheduled maintenance - the health check still responds
        Given the LIS Front Office application is running
        When I check the health endpoint
        Then I should receive a healthy response

    @maintenancewithtime @accessibility
    Scenario: Scheduled maintenance - the "Sorry, the service is unavailable" page is accessible
        When I open "/" on the front office, which responds with status 503
        Then the LIS Front Office maintenance page should be accessible

    @maintenancenotime
    Scenario: Scheduled maintenance - no return time set - the page says the service will be back later
        When I open "/" on the front office, which responds with status 503
        Then I should see the heading "Sorry, the service is unavailable"
        And I should see the message "You will be able to use the service later."
