# The error pages the MVP front ends share. There are no ACs yet, so the checks follow the story
# (plain content, no unfilled placeholders, no prototype controls, accessible) and the page as built.
# The generic page shows for any error that isn't a not found (404) or not authorised (401/403)
# and has no "currently unavailable" message of its own.
# Every MVP page sets one of those messages, so a back-end failure shows "<context> are currently
# unavailable" instead. A malformed address is the one way to reach the generic page without
# changing the stack. The proxy in front of the front office answers that itself, so the
# scenarios open each front end on its own lis-dev port: they only run against a local lis-dev stack.
@ui @frontoffice @dev @errorpages
Feature: Error pages

    Scenario Outline: Generic error - <frontEnd> front end - "Sorry, there is a problem with the service" page
        When I open an address the cattle <frontEnd> front end cannot read
        Then the page title is "Sorry, there is a problem with the service - <section> - Livestock Information"
        And I should see the heading "Sorry, there is a problem with the service"
        And I should see the message "Try again later."
        And I should see the message "Contact the British Cattle Movement Service (BCMS) if you need to speak to someone about your account."
        And the "British Cattle Movement Service (BCMS)" link goes to "https://www.gov.uk/government/organisations/british-cattle-movement-service"
        And the page has no unfilled placeholders
        And the page has no prototype controls

        Examples:
            | frontEnd | section             |
            | home     | Cattle              |
            | death    | Death for Cattle    |
            | register | Register for Cattle |

    @accessibility
    Scenario: Generic error - the "Sorry, there is a problem with the service" page is accessible
        When I open an address the cattle home front end cannot read
        Then the LIS Front Office generic error page should be accessible

    # Page not found: the hub answers any address nothing else matches with a 404, signed in or out.
    # "Home page" and "Get started" both go to the home page, and "contact our support team" goes to
    # the BCMS page on GOV.UK, as built
    Scenario: Page not found - signed out - "Page not found" page
        When I open "/this-page-does-not-exist" on the front office, which responds with status 404
        Then the page title is "Page not found - Livestock Information"
        And I should see the heading "Page not found"
        And I should see the message "Sorry, we could not find the page you were looking for."
        And I should see the message "You might find what you're looking for by visiting:"
        And the "Home page" link goes to "/"
        And the "Get started" link goes to "/"
        And the "GOV.UK" link goes to "https://www.gov.uk/"
        And I should see the message "If you cannot find the information you need, contact our support team."
        And the "contact our support team" link goes to "https://www.gov.uk/government/organisations/british-cattle-movement-service"
        And the "Livestock Information" link goes to "/"
        And the "Privacy" link goes to "https://www.gov.uk/help/privacy-notice"
        And the "Cookies" link goes to "/cookies"
        And the "Accessibility statement" link goes to "https://www.gov.uk/help/accessibility-statement"
        And I should not see the "Sign out" link
        And the page has no unfilled placeholders
        And the page has no prototype controls

    # Signed in, an unknown address or a holding that doesn't exist gets the same page. Another keeper's
    # holding is a 403 instead (see Not authorised below).
    # The title isn't checked here, as a page from a cattle front end adds its section, e.g. "- Cattle -"
    Scenario Outline: Page not found - signed in - <case>
        Given I am authenticated as a front office user with a single CPH holding
        When I open "<path>" on the front office, which responds with status 404
        Then I should see the heading "Page not found"
        And I should see the message "Sorry, we could not find the page you were looking for."
        And the "Home page" link goes to "/"
        And the "Get started" link goes to "/"
        And the "GOV.UK" link goes to "https://www.gov.uk/"
        And the "contact our support team" link goes to "https://www.gov.uk/government/organisations/british-cattle-movement-service"
        And the "Sign out" link goes to "/signout"
        And the page has no unfilled placeholders

        Examples:
            | case                         | path                             |
            | unknown address              | /this-page-does-not-exist        |
            | unknown cattle address       | /cattle/this-page-does-not-exist |
            | a holding that doesn't exist | /cattle/holdings/99/999/9999     |

    @accessibility
    Scenario: Page not found - the "Page not found" page is accessible
        When I open "/this-page-does-not-exist" on the front office, which responds with status 404
        Then the LIS Front Office page not found page should be accessible

    # Not authorised: a user who signs in but isn't on the front office allow-list stays signed in
    # and gets this page (a 403), with a Sign out button as well as the header's Sign out link.
    # lis-dev's Unapproved Farmer is that user.
    # The story says the page shouldn't fall back to CTS Online, but it has a "You can still use
    # Cattle Tracing Service (CTS) Online" link: it's checked as built, so check that with the BA
    Scenario: Not authorised - signed in user not on the approved list - "You do not have permission" page
        When I sign in as a front office user who is not on the approved list
        Then I should see the heading "You do not have permission to use this service yet"
        And the page title is "You do not have permission to use this service yet - Livestock Information"
        And I should see the message "We're currently testing a new livestock service for a small group of invited users. Your account does not yet have access."
        And I should see the message "You can still use Cattle Tracing Service (CTS) Online."
        And the "Cattle Tracing Service (CTS) Online" link goes to "https://www.gov.uk/cattle-tracing-online"
        And I should see the message "If you think you should have access, contact the British Cattle Movement Service (BCMS)."
        And the "British Cattle Movement Service (BCMS)" link goes to "https://www.gov.uk/government/organisations/british-cattle-movement-service"
        And the "Sign out" button goes to "/signout"
        And the "Sign out" link goes to "/signout"
        And the "Livestock Information" link goes to "/"
        And the page has no unfilled placeholders
        And the page has no prototype controls

    # Opened without signing in, the page has no Sign out button or link
    Scenario: Not authorised - signed out - the page has no Sign out button or link
        When I open "/auth/access-denied" on the front office, which responds with status 403
        Then I should see the heading "You do not have permission to use this service yet"
        And I should not see the "Sign out" button
        And I should not see the "Sign out" link

    @accessibility
    Scenario: Not authorised - the "You do not have permission" page is accessible
        When I sign in as a front office user who is not on the approved list
        Then I should see the heading "You do not have permission to use this service yet"
        And the LIS Front Office not authorised page should be accessible

    # Not authorised (403): a signed-in keeper opening another keeper's holding. Oakfield Farmer only has
    # 22/001/0001, and 22/002/0002 exists, so the hub refuses it rather than answering not found.
    # The page doesn't say which permission is missing. Signed in, every page (error pages included) has
    # a Sign out link in the header
    Scenario: Not authorised - another keeper's holding - "Sorry, you are not authorised to view this page" page
        Given I am authenticated as a front office user with a single CPH holding
        When I open "/holdings/22/002/0002" on the front office, which responds with status 403
        Then the page title is "Sorry, you are not authorised to view this page - Livestock Information"
        And I should see the heading "Sorry, you are not authorised to view this page"
        And I should see the message "Check your details are correct and try again."
        And I should see the message "If you think this is incorrect contact our support team."
        And the "contact our support team" link goes to "https://www.gov.uk/government/organisations/british-cattle-movement-service"
        And the "Sign out" link goes to "/signout"
        And the "Livestock Information" link goes to "/"
        And the page has no unfilled placeholders
        And the page has no prototype controls

    @accessibility
    Scenario: Not authorised - the "Sorry, you are not authorised to view this page" page is accessible
        Given I am authenticated as a front office user with a single CPH holding
        When I open "/holdings/22/002/0002" on the front office, which responds with status 403
        Then the LIS Front Office not authorised to view page should be accessible
