@ui @frontoffice @dev @cattlemovement @cattlemovementpositive
Feature: Cattle - Report a Cattle Movement - Positive scenarios

    Background: Sign in to the prototype and start Report a cattle movement
        Given I am authenticated as a front office user with a single CPH holding
        When I select Report a cattle movement

    Scenario: Report a single cattle On movement
        When I select "On movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK400000000001 | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | On movement      |
            | Animal 1 ear tag number | UK 400000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "1 movement reported"

    Scenario: Report a single cattle Off movement
        When I select "Off movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "1 movement reported"

    Scenario: Report multiple cattle On Movements
        When I select "On movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK400000000001 | 01/01/2025    |
            | UK400000000002 | 21/10/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | On movement      |
            | Animal 1 ear tag number | UK 400000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
            | Animal 2 ear tag number | UK 400000 000002 |
            | Animal 2 movement date  | 21 October 2025  |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "2 movements reported"

    Scenario: Report multiple cattle Off movements
        When I select "Off movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 01/01/2025    |
            | UK200000000002 | 21/10/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
            | Animal 2 ear tag number | UK 200000 000002 |
            | Animal 2 movement date  | 21 October 2025  |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "2 movements reported"

    Scenario: Change Movement type from Check Movement details page
        When I select "Off movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
        When I select change for "Movement type"
        When I select "On movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK400000000001 | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | On movement      |
            | Animal 1 ear tag number | UK 400000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "1 movement reported"

    Scenario: Change Animal Ear Tag from Check Movement details page
        When I select "Off movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
        When I select change for "Animal 1"
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000002 | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000002 |
            | Animal 1 movement date  | 1 January 2025   |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "1 movement reported"

    Scenario: Change Movement date from Check Movement details page
        When I select "Off movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
        When I select change for "Animal 1"
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 11/11/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 11 November 2025 |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "1 movement reported"

    Scenario: Change the ear tag of Animal 2 from Check Movement details page
        When I select "Off movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 01/01/2025    |
            | UK200000000002 | 21/10/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
            | Animal 2 ear tag number | UK 200000 000002 |
            | Animal 2 movement date  | 21 October 2025  |
        When I select change for "Animal 2"
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 01/01/2025    |
            | UK200000000003 | 21/10/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
            | Animal 2 ear tag number | UK 200000 000003 |
            | Animal 2 movement date  | 21 October 2025  |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "2 movements reported"

    Scenario: Add an extra animal from Check Movement details page
        When I select "Off movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
        When I select change for "Animal 1"
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 11/11/2025    |
            | UK200000000002 | 10/10/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 11 November 2025 |
            | Animal 2 ear tag number | UK 200000 000002 |
            | Animal 2 movement date  | 10 October 2025  |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "2 movements reported"

    Scenario: Remove an extra animal from Check Movement details page
        When I select "On movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK400000000001 | 01/01/2025    |
            | UK400000000002 | 21/10/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | On movement      |
            | Animal 1 ear tag number | UK 400000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
            | Animal 2 ear tag number | UK 400000 000002 |
            | Animal 2 movement date  | 21 October 2025  |
        When I select change for "Animal 1"
        When I remove "Animal 2"
        When I continue from the "Movement details" page
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | On movement      |
            | Animal 1 ear tag number | UK 400000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "1 movement reported"

    Scenario: Go back from Check Movement details page and verify the entered movement details remain
        When I select "Off movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
        When I select Back from the Check movement details page
        And the previously entered movement animal details are still populated:
            | Ear tag number | UK200000000001 |
            | Movement date  | 01/01/2025     |
        When I continue from the "Movement details" page
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | Off movement     |
            | Animal 1 ear tag number | UK 200000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "1 movement reported"

    Scenario: Report a single cattle On movement with todays date as movement date
        When I select "On movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK400000000001 | today         |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | On movement      |
            | Animal 1 ear tag number | UK 400000 000001 |
            | Animal 1 movement date  | today            |
        When I continue from the "Check movement details" page
    # When I send my movement report
    # Then I confirm the Movement has been reported with "1 movement reported"

    Scenario Outline: <movementType> - Ear tag number - search using <case> '<searchTerm>' - matching tags are suggested
        When I select "<movementType>" and continue
        When I search for "<searchTerm>" in the "Ear tag number" field
        Then the "Ear tag number" field suggests "<suggestion>"
        And every suggestion in the "Ear tag number" field contains "<searchTerm>"

        Examples: Partial and full ear tags
            | movementType | case          | searchTerm     | suggestion     |
            | On movement  | last 3 digits | 001            | UK400000000001 |
            | On movement  | herd mark     | 400000         | UK400000000001 |
            | On movement  | full ear tag  | UK400000000001 | UK400000000001 |
            | Off movement | last 3 digits | 001            | UK200000000001 |
            | Off movement | herd mark     | 200000         | UK200000000001 |
            | Off movement | full ear tag  | UK200000000001 | UK200000000001 |

    Scenario: Movement details - Verify 20 animals can be added
        When I select "On movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK400000000001 | 01/01/2025    |
            | UK400000000002 | 01/01/2025    |
            | UK400000000003 | 01/01/2025    |
            | UK400000000004 | 01/01/2025    |
            | UK400000000005 | 01/01/2025    |
            | UK400000000006 | 01/01/2025    |
            | UK400000000007 | 01/01/2025    |
            | UK400000000008 | 01/01/2025    |
            | UK400000000009 | 01/01/2025    |
            | UK400000000010 | 01/01/2025    |
            | UK400000000011 | 01/01/2025    |
            | UK400000000012 | 01/01/2025    |
            | UK400000000013 | 01/01/2025    |
            | UK400000000014 | 01/01/2025    |
            | UK400000000015 | 01/01/2025    |
            | UK400000000016 | 01/01/2025    |
            | UK400000000017 | 01/01/2025    |
            | UK400000000018 | 01/01/2025    |
            | UK400000000019 | 01/01/2025    |
            | UK400000000020 | 01/01/2025    |