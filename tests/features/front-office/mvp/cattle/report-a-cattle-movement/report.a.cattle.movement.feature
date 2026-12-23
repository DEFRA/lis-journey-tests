# On hold (@fixme) since 22 Dec 2026: lis-apps-cattle-move 0.58.0 calls the movement BFF (lis-be4fe-cattle-move) on
# every page, and that BFF is still being built, so every page shows "Cattle movements are currently unavailable".
# Remove @fixme when the devs say the BFF is ready, and clear drafts through it instead of in the browser
@fixme @ui @frontoffice @dev @cattlemovement @cattlemovementpositive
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
        When I send my movement report
        Then I confirm the Movement has been reported with "1 movement reported"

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
        When I send my movement report
        Then I confirm the Movement has been reported with "1 movement reported"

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
        When I send my movement report
        Then I confirm the Movement has been reported with "2 movements reported"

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
        When I send my movement report
        Then I confirm the Movement has been reported with "2 movements reported"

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
        When I send my movement report
        Then I confirm the Movement has been reported with "1 movement reported"

    # The scenarios below run for both movement types. The <herd> column picks the animals:
    # an on movement brings in animals from another holding (herd UK 400000, on 02/202/0021 in
    # the movement app's fixtures), an off movement moves the holding's own (herd UK 200000)
    Scenario Outline: Change Animal Ear Tag from Check Movement details page - <movementType>
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000001   | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | 1 January 2025    |
        When I select change for "Animal 1"
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000002   | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000002  |
            | Animal 1 movement date  | 1 January 2025    |
        When I continue from the "Check movement details" page
        When I send my movement report
        Then I confirm the Movement has been reported with "1 movement reported"

        Examples:
            | movementType | herd   |
            | On movement  | 400000 |
            | Off movement | 200000 |

    Scenario Outline: Change Movement date from Check Movement details page - <movementType>
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000001   | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | 1 January 2025    |
        When I select change for "Animal 1"
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000001   | 11/11/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | 11 November 2025  |
        When I continue from the "Check movement details" page
        When I send my movement report
        Then I confirm the Movement has been reported with "1 movement reported"

        Examples:
            | movementType | herd   |
            | On movement  | 400000 |
            | Off movement | 200000 |

    Scenario Outline: Change the ear tag of Animal 2 from Check Movement details page - <movementType>
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000001   | 01/01/2025    |
            | UK<herd>000002   | 21/10/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | 1 January 2025    |
            | Animal 2 ear tag number | UK <herd> 000002  |
            | Animal 2 movement date  | 21 October 2025   |
        When I select change for "Animal 2"
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000001   | 01/01/2025    |
            | UK<herd>000003   | 21/10/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | 1 January 2025    |
            | Animal 2 ear tag number | UK <herd> 000003  |
            | Animal 2 movement date  | 21 October 2025   |
        When I continue from the "Check movement details" page
        When I send my movement report
        Then I confirm the Movement has been reported with "2 movements reported"

        Examples:
            | movementType | herd   |
            | On movement  | 400000 |
            | Off movement | 200000 |

    Scenario Outline: Add an extra animal from Check Movement details page - <movementType>
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000001   | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | 1 January 2025    |
        When I select change for "Animal 1"
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000001   | 11/11/2025    |
            | UK<herd>000002   | 10/10/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | 11 November 2025  |
            | Animal 2 ear tag number | UK <herd> 000002  |
            | Animal 2 movement date  | 10 October 2025   |
        When I continue from the "Check movement details" page
        When I send my movement report
        Then I confirm the Movement has been reported with "2 movements reported"

        Examples:
            | movementType | herd   |
            | On movement  | 400000 |
            | Off movement | 200000 |

    Scenario Outline: Remove an extra animal from Check Movement details page - <movementType>
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000001   | 01/01/2025    |
            | UK<herd>000002   | 21/10/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | 1 January 2025    |
            | Animal 2 ear tag number | UK <herd> 000002  |
            | Animal 2 movement date  | 21 October 2025   |
        When I select change for "Animal 1"
        When I remove "Animal 2"
        When I continue from the "Movement details" page
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | 1 January 2025    |
        When I continue from the "Check movement details" page
        When I send my movement report
        Then I confirm the Movement has been reported with "1 movement reported"

        Examples:
            | movementType | herd   |
            | On movement  | 400000 |
            | Off movement | 200000 |

    Scenario Outline: Go back from Check Movement details page and verify the entered movement details remain - <movementType>
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000001   | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | 1 January 2025    |
        When I select Back from the Check movement details page
        And the previously entered movement animal details are still populated:
            | Ear tag number | UK<herd>000001 |
            | Movement date  | 01/01/2025     |
        When I continue from the "Movement details" page
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | 1 January 2025    |
        When I continue from the "Check movement details" page
        When I send my movement report
        Then I confirm the Movement has been reported with "1 movement reported"

        Examples:
            | movementType | herd   |
            | On movement  | 400000 |
            | Off movement | 200000 |

    Scenario Outline: Report a single cattle <movementType> with todays date as movement date
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000001   | today         |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value    |
            | Movement type           | <movementType>    |
            | Animal 1 ear tag number | UK <herd> 000001  |
            | Animal 1 movement date  | today             |
        When I continue from the "Check movement details" page
        When I send my movement report
        Then I confirm the Movement has been reported with "1 movement reported"

        Examples:
            | movementType | herd   |
            | On movement  | 400000 |
            | Off movement | 200000 |

    # An on movement's ear tag is typed in, and is matched ignoring spaces and letter case.
    # The Check movement details page shows it in capitals, spaced as usual
    Scenario: On movement - Ear tag number - an ear tag typed with spaces and in lower case is accepted
        When I select "On movement" and continue
        When I submit movement details
            | Ear tag number   | Movement date |
            | uk 400000 000001 | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                   | Expected value   |
            | Movement type           | On movement      |
            | Animal 1 ear tag number | UK 400000 000001 |
            | Animal 1 movement date  | 1 January 2025   |
        When I continue from the "Check movement details" page
        When I send my movement report
        Then I confirm the Movement has been reported with "1 movement reported"

    # Only an off movement looks up the ear tag, from the animals on the holding. An on movement
    # has a plain text box with no suggestions, as the animals aren't on the holding yet: its ear
    # tag is checked against the national register when the page is continued (see the validation feature)
    Scenario Outline: Off movement - Ear tag number - search using <case> '<searchTerm>' - matching tags are suggested
        When I select "Off movement" and continue
        When I search for "<searchTerm>" in the "Ear tag number" field
        Then the "Ear tag number" field suggests "<suggestion>"
        And every suggestion in the "Ear tag number" field contains "<searchTerm>"

        Examples: Partial and full ear tags
            | case          | searchTerm     | suggestion     |
            | last 3 digits | 001            | UK200000000001 |
            | herd mark     | 200000         | UK200000000001 |
            | full ear tag  | UK200000000001 | UK200000000001 |

    # The holding has 20 cattle in the movement app's fixtures, as does the other holding
    Scenario Outline: Movement details - Verify 20 animals can be added - <movementType>
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK<herd>000001   | 01/01/2025    |
            | UK<herd>000002   | 01/01/2025    |
            | UK<herd>000003   | 01/01/2025    |
            | UK<herd>000004   | 01/01/2025    |
            | UK<herd>000005   | 01/01/2025    |
            | UK<herd>000006   | 01/01/2025    |
            | UK<herd>000007   | 01/01/2025    |
            | UK<herd>000008   | 01/01/2025    |
            | UK<herd>000009   | 01/01/2025    |
            | UK<herd>000010   | 01/01/2025    |
            | UK<herd>000011   | 01/01/2025    |
            | UK<herd>000012   | 01/01/2025    |
            | UK<herd>000013   | 01/01/2025    |
            | UK<herd>000014   | 01/01/2025    |
            | UK<herd>000015   | 01/01/2025    |
            | UK<herd>000016   | 01/01/2025    |
            | UK<herd>000017   | 01/01/2025    |
            | UK<herd>000018   | 01/01/2025    |
            | UK<herd>000019   | 01/01/2025    |
            | UK<herd>000020   | 01/01/2025    |
        When I verify the Check movement details page displays the following details
            | Field                    | Expected value    |
            | Movement type            | <movementType>    |
            | Animal 1 ear tag number  | UK <herd> 000001  |
            | Animal 1 movement date   | 1 January 2025    |
            | Animal 20 ear tag number | UK <herd> 000020  |
            | Animal 20 movement date  | 1 January 2025    |
        When I continue from the "Check movement details" page
        When I send my movement report
        Then I confirm the Movement has been reported with "20 movements reported"

        Examples:
            | movementType | herd   |
            | On movement  | 400000 |
            | Off movement | 200000 |

    Scenario Outline: Go back from Movement details - <movementType> - the movement type is still selected
        When I select "<movementType>" and continue
        And I select Back from the Movement details page
        Then I am returned to the Select movement type page with "<movementType>" selected

        Examples:
            | movementType |
            | On movement  |
            | Off movement |

    Scenario: Go back from Select movement type - returned to the holding overview
        When I select Back from the Select movement type page
        Then I am returned to the holding overview page

    Scenario Outline: Remove an animal on the Movement details page - <movementType>
        When I select "<movementType>" and continue
        And I add another animal
        Then the Movement details page shows 2 animals
        When I remove "Animal 2"
        Then the Movement details page shows 1 animal

        Examples:
            | movementType |
            | On movement  |
            | Off movement |

    # Assumes a single animal can't be removed, so it has no Remove button: update this if it can
    Scenario Outline: A single animal on the Movement details page has no Remove button - <movementType>
        When I select "<movementType>" and continue
        Then the Movement details page shows 1 animal
        And there is no Remove button for "Animal 1"

        Examples:
            | movementType |
            | On movement  |
            | Off movement |

    Scenario: Off movement - Add another animal - an animal already added is not suggested
        When I select "Off movement" and continue
        And I search for "UK200000000001" in the "Ear tag number" field
        And I select "UK200000000001" from the "Ear tag number" field suggestions
        And I add another animal
        And I search for "UK2000000000" in the Ear tag number field for "Animal 2"
        Then the Ear tag number field for "Animal 2" does not suggest "UK200000000001"

    Scenario Outline: Off movement - Ear tag number - search ignores spaces and letter case - '<searchTerm>'
        When I select "Off movement" and continue
        When I search for "<searchTerm>" in the "Ear tag number" field
        Then the "Ear tag number" field suggests "UK200000000001"
        And every suggestion in the "Ear tag number" field contains "<searchTerm>"

        Examples:
            | searchTerm       |
            | UK200000 000001  |
            | UK 200000000001  |
            | uk 200000 000001 |
            | uk200000000001   |

    # The lookup has no cap on its suggestions: every animal on the holding that matches is listed.
    # The movement app's fixtures give 22/001/0001 20 cattle, UK200000000001-020
    Scenario: Off movement - Ear tag number - every matching animal is suggested, with no cap on the list
        When I select "Off movement" and continue
        When I search for "UK2000000000" in the "Ear tag number" field
        Then the "Ear tag number" field shows 20 suggestions
        And the "Ear tag number" field suggests "UK200000000020"

    Scenario: Off movement - Ear tag number - suggestions are listed in ear tag order
        When I select "Off movement" and continue
        When I search for "UK20000000001" in the "Ear tag number" field
        Then the "Ear tag number" field suggests, in this order:
            | UK200000000010 |
            | UK200000000011 |
            | UK200000000012 |
            | UK200000000013 |
            | UK200000000014 |
            | UK200000000015 |
            | UK200000000016 |
            | UK200000000017 |
            | UK200000000018 |
            | UK200000000019 |

    Scenario: Off movement - Remove an animal - its ear tag is suggested again
        When I select "Off movement" and continue
        And I search for "UK200000000001" in the "Ear tag number" field
        And I select "UK200000000001" from the "Ear tag number" field suggestions
        And I add another animal
        And I remove "Animal 1"
        Then the Movement details page shows 1 animal
        When I search for "UK2000000000" in the "Ear tag number" field
        Then the "Ear tag number" field suggests "UK200000000001"
