# Server error (5xx): "Sorry, there is a problem with the service". error.pages.feature checks the same
# page with a 400; this checks it for a real server error. There are no ACs yet, so the checks follow
# the story and the page as built.
#
# Every MVP page sets its own "<context> are currently unavailable" message for a back-end failure.
# Signing in doesn't: the front office hub creates the user through the cattle home BFF when they sign
# in, so with that BFF down, signing in fails with a server error and shows this page.
#
# Skipped unless RUN_MANUAL_TESTS=true (@manual, see skipped.tests.hooks.ts), so the tests
# still show in the runner as skipped. It needs a temporary lis-dev change, and every signed-in test
# fails while the BFF is down. Nothing in lis-dev changes on disk. To run it:
# 1. In lis-dev, run: docker compose stop lis-be4fe-cattle-home
# 2. Run:
#      PowerShell: $env:RUN_MANUAL_TESTS="true"; npx playwright test --grep "@servererror" --project chromium
#      Git Bash:   RUN_MANUAL_TESTS=true npx playwright test --grep "@servererror" --project chromium
# 3. Afterwards, in lis-dev, run: docker compose start lis-be4fe-cattle-home
# In the VS Code Playwright runner, add "RUN_MANUAL_TESTS": "true" to playwright.env in your
# settings.json instead, and take it out again afterwards. In PowerShell, $env: lasts for the whole
# terminal session, so run Remove-Item Env:RUN_MANUAL_TESTS afterwards.
@manual @ui @frontoffice @dev @errorpages @servererror
Feature: Error pages - Server error

    Scenario: Server error - signing in while the cattle home BFF is down - "Sorry, there is a problem with the service" page
        When I sign in as a front office user with a single CPH holding
        Then I should see the heading "Sorry, there is a problem with the service"
        And the page title is "Sorry, there is a problem with the service - Livestock Information"
        And I should see the message "Try again later."
        And I should see the message "Contact the British Cattle Movement Service (BCMS) if you need to speak to someone about your account."
        And the "British Cattle Movement Service (BCMS)" link goes to "https://www.gov.uk/government/organisations/british-cattle-movement-service"
        And the "Livestock Information" link goes to "/"
        And the "Privacy" link goes to "https://www.gov.uk/help/privacy-notice"
        And the "Cookies" link goes to "/cookies"
        And the "Accessibility statement" link goes to "https://www.gov.uk/help/accessibility-statement"
        And the page has no unfilled placeholders
        And the page has no prototype controls

    @accessibility
    Scenario: Server error - the "Sorry, there is a problem with the service" page is accessible
        When I sign in as a front office user with a single CPH holding
        Then I should see the heading "Sorry, there is a problem with the service"
        And the LIS Front Office server error page should be accessible
