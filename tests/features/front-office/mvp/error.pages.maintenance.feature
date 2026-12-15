# Scheduled maintenance: while the front office hub is in maintenance, every page except the health
# check answers "Sorry, the service is unavailable" with a 503, before sign-in, so no user is needed.
# There are no ACs yet, so the checks follow the story and the page as built.
#
# Local only (@localonly): runs against two more front offices in lis-dev that are always in maintenance,
# one with a return time (http://localhost:3111) and one without (3112). The @frontoffice-port tags say
# which. They are in lis-dev's journey-tests compose profile, so start lis-dev with:
# docker compose --profile journey-tests up -d
#
# The story also says users can "clear local data or sign out". The page has neither (its template
# has no buttons, and it shows before sign-in), so that isn't tested: check with the BA.
@localonly @ui @frontoffice @dev @errorpages
Feature: Error pages - Scheduled maintenance

    @frontoffice-port-3111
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
    @frontoffice-port-3111
    Scenario: Scheduled maintenance - the health check still responds
        Given the LIS Front Office application is running
        When I check the health endpoint
        Then I should receive a healthy response

    @frontoffice-port-3111 @accessibility
    Scenario: Scheduled maintenance - the "Sorry, the service is unavailable" page is accessible
        When I open "/" on the front office, which responds with status 503
        Then the LIS Front Office maintenance page should be accessible

    @frontoffice-port-3112
    Scenario: Scheduled maintenance - no return time set - the page says the service will be back later
        When I open "/" on the front office, which responds with status 503
        Then I should see the heading "Sorry, the service is unavailable"
        And I should see the message "You will be able to use the service later."
