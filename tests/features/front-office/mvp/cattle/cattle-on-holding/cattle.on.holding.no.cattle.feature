@ui @frontoffice @dev @localonly @mode:default
Feature: Cattle on holding - Reporting from a holding with no cattle

    # Runs on 22/051/0051 in lis-fake-service, which has no cattle and no ear tags (@localonly, as only
    # lis-dev is sure to have it). The journeys still open, so a keeper finds out from the ear tag lookups.
    # Nothing is saved. @mode:default so the scenarios run one at a time, as they share the holding's drafts

    Background: Sign in to the MVP and open the holding
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/051/0051" CPH number link

    Scenario: Register a cattle birth - a holding with no ear tags - no results found
        When I select Register a cattle birth
        And I search for "UK" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows No results found

    Scenario Outline: Report a cattle death - a holding with no cattle - animal registered: <registered> - no results found
        When I select Report a cattle death
        And I select "<registered>" to is the animal registered
        And I search for "UK" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows No results found

        Examples:
            | registered |
            | Yes        |
            | No         |

    # On hold until the movement BFF is ready: see report-a-cattle-movement/report.a.cattle.movement.feature
    @fixme
    Scenario: Report an off movement - a holding with no cattle - told there are none
        When I select Report a cattle movement
        And I select "Off movement" and continue
        Then I should see the message "There are no cattle currently registered on your holding."
        When I search for "UK" in the "Ear tag number" field
        Then the "Ear tag number" field shows No results found
