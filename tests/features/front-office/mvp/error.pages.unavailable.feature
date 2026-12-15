# A cattle page whose own backend is down: "Sorry, there is a problem with the service", with a message
# saying which part is unavailable. The rest of the front office still works, so the keeper can sign in.
#
# Local only (@localonly): runs against a second front office in lis-dev, on http://localhost:3114, whose
# cattle on holding, births and deaths can't reach their backends (the @frontoffice-port tag). It is in
# lis-dev's journey-tests compose profile, so start lis-dev with: docker compose --profile journey-tests up -d
# The movement pages have no backend yet, so they aren't here.
@ui @frontoffice @dev @errorpages @localonly @frontoffice-port-3114
Feature: Error pages - A cattle page's backend is down

    Background: Sign in to the front office whose backends are down
        Given I am authenticated as a front office user with a single CPH holding

    Scenario Outline: Backend down - <page> - the page says what is unavailable
        When I open "<path>" on the front office while its backend is down
        Then the page title is "Sorry, there is a problem with the service - <section> - Livestock Information"
        And I should see the heading "Sorry, there is a problem with the service"
        And I should see the message "<message>"
        And I should see the message "Refresh the page in your browser or try again later."
        And the page has no unfilled placeholders

        Examples:
            | page                    | path                                  | section             | message                                           |
            | Cattle on holding       | /holdings/22/001/0001/cattle          | Cattle              | Cattle on this holding are currently unavailable. |
            | Cattle details          | /animals/cattle/UK200000000001        | Cattle              | Cattle details are currently unavailable.         |
            | Register a cattle birth | /holdings/22/001/0001/cattle/register | Register for Cattle | Birth registrations are currently unavailable.    |
            | Report a cattle death   | /holdings/22/001/0001/cattle/death    | Death for Cattle    | Death reports are currently unavailable.          |

    @accessibility
    Scenario: Backend down - the page is accessible
        When I open "/holdings/22/001/0001/cattle/register" on the front office while its backend is down
        Then the LIS Front Office unavailable page should be accessible
