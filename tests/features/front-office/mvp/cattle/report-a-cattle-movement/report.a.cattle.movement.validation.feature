# On hold (@fixme) since 22 Dec 2026: lis-apps-cattle-move 0.58.0 calls the movement BFF (lis-be4fe-cattle-move) on
# every page, and that BFF is still being built, so every page shows "Cattle movements are currently unavailable".
# Remove @fixme when the devs say the BFF is ready, and clear drafts through it instead of in the browser
@fixme @ui @frontoffice @dev @cattlemovement @cattlemovementnegative
Feature: Cattle - Report a Cattle Movement - Negative scenarios

    Background: Sign in to the prototype and start Report a cattle movement
        Given I am authenticated as a front office user with a single CPH holding
        When I select Report a cattle movement

    Scenario: Select movement type - Error shown when no movement type is selected
        When I continue from the "Select movement type" page
        Then I should see the errors:
            | Select if this is an on or off movement |

    Scenario: Movement details - On movement - Error shown when no ear tag is entered
        When I select "On movement" and continue
        When I continue from the "Movement details" page
        Then I should see the errors:
            | Enter at least one ear tag number |

    Scenario: Movement details - Off movement - Error shown when no ear tag is entered
        When I select "Off movement" and continue
        When I continue from the "Movement details" page
        Then I should see the errors:
            | Enter at least one ear tag number |

    Scenario Outline: Movement details - <movementType> - Ear tag number - <case> - no results found
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number | Movement date   |
            | <value>        | <movement date> |
        Then the "Ear tag number" field shows No results found

        Examples:
            | movementType | case                          | movement date | value          |
            | Off movement | invalid format                | 01/01/2025    | £$%^&&         |
            | Off movement | valid format but doesnt exist | 01/01/2025    | UK000000000000 |

    # An on movement's ear tag is a plain text box with no suggestions, so it is only checked
    # against the national register when the page is continued
    Scenario Outline: Movement details - <movementType> - Ear tag number - <case> - not registered error
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number | Movement date   |
            | <value>        | <movement date> |
        Then I should see the errors:
            | The animal ear tag number you have entered for animal 1 is not registered |

        Examples:
            | movementType | case                          | movement date | value          |
            | On movement  | invalid format                | 01/01/2025    | £$%^&&         |
            | On movement  | valid format but doesnt exist | 01/01/2025    | UK000000000000 |

    # Continuing with an ear tag typed in, not picked from the suggestions, checks it against the national register
    Scenario: Movement details - Off movement - Ear tag number - Error shown when the ear tag is not registered
        When I select "Off movement" and continue
        And I search for "UK000000000000" in the "Ear tag number" field
        And I type "01/01/2025" into the "Movement date" field
        And I continue from the "Movement details" page
        Then I should see the error "The animal ear tag number you have entered for animal 1 is not registered on your holding"

    # Typing part of an ear tag isn't enough, even when it matches animals on the holding
    Scenario: Movement details - Off movement - Ear tag number - typed but no suggestion picked - error
        When I select "Off movement" and continue
        And I search for "001" in the "Ear tag number" field
        And I type "01/01/2025" into the "Movement date" field
        And I continue from the "Movement details" page
        Then I should see the error "The animal ear tag number you have entered for animal 1 is not registered on your holding"

    Scenario Outline: Movement details - <movementType> - Movement date errors - <case>
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number | Movement date   |
            | <value>        | <movement date> |
        Then I should see the error "<error>"

        Examples:
            | movementType | case                      | value          | movement date | error                                                                 |
            | On movement  | movement date in future   | UK400000000001 | 1/1/2099      | Movement date for animal 1 must be today or in the past               |
            | On movement  | movement date is tomorrow | UK400000000001 | tomorrow      | Movement date for animal 1 must be today or in the past               |
            | On movement  | US style movement date    | UK400000000001 | 12/20/2025    | Movement date for animal 1 must be a real date, for example 27/3/2026 |
            | On movement  | Non leap year             | UK400000000001 | 29/02/2023    | Movement date for animal 1 must be a real date, for example 27/3/2026 |
            | On movement  | Invalid format            | UK400000000001 | ABCDEFG       | Movement date for animal 1 must be a real date, for example 27/3/2026 |
            | On movement  | dashes, not slashes       | UK400000000001 | 1-1-2025      | Movement date for animal 1 must be a real date, for example 27/3/2026 |
            | On movement  | two digit year            | UK400000000001 | 01/01/25      | Movement date for animal 1 must be a real date, for example 27/3/2026 |
            | On movement  | day before the earliest   | UK400000000001 | 31/12/2024    | Movement date for animal 1 must be on or after 1 January 2025         |
            | Off movement | movement date in future   | UK200000000001 | 1/1/2099      | Movement date for animal 1 must be today or in the past               |
            | Off movement | movement date is tomorrow | UK200000000001 | tomorrow      | Movement date for animal 1 must be today or in the past               |
            | Off movement | US style movement date    | UK200000000001 | 12/20/2025    | Movement date for animal 1 must be a real date, for example 27/3/2026 |
            | Off movement | Non leap year             | UK200000000001 | 29/02/2023    | Movement date for animal 1 must be a real date, for example 27/3/2026 |
            | Off movement | Invalid format            | UK200000000001 | ABCDEFG       | Movement date for animal 1 must be a real date, for example 27/3/2026 |
            | Off movement | day before the earliest   | UK200000000001 | 31/12/2024    | Movement date for animal 1 must be on or after 1 January 2025         |

    Scenario Outline: Movement details - <movementType> - Incomplete animal - <case>
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number | Movement date   |
            | <value>        | <movement date> |
        Then I should see the error "<error>"

        Examples:
            | movementType | case                | value          | movement date | error                                 |
            | On movement  | ear tag but no date | UK400000000001 |               | Enter the movement date for animal 1  |
            | On movement  | date but no ear tag |                | 01/01/2025    | Enter the ear tag number for animal 1 |
            | Off movement | ear tag but no date | UK200000000002 |               | Enter the movement date for animal 1  |
            | Off movement | date but no ear tag |                | 01/01/2025    | Enter the ear tag number for animal 1 |

    # The <herd> column picks the animals: an on movement brings in animals from another holding
    # (herd UK 400000, on 02/202/0021 in the movement app's fixtures), an off movement moves the
    # holding's own (herd UK 200000)
    Scenario Outline: Movement details - <movementType> - Future movement date on the second animal shows an error for animal 2
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK<herd>000001 | 01/01/2025    |
            | UK<herd>000002 | 1/1/2099      |
        Then I should see the error "Movement date for animal 2 must be today or in the past"

        Examples:
            | movementType | herd   |
            | On movement  | 400000 |
            | Off movement | 200000 |

    Scenario Outline: Movement details - <movementType> - Error shown when the same ear tag is entered for two animals
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK<herd>000001 | 01/01/2025    |
            | UK<herd>000001 | 01/01/2025    |
        Then I should see the error "The ear tag number for animal 2 has already been added to this movement"

        Examples:
            | movementType | herd   |
            | On movement  | 400000 |
            | Off movement | 200000 |

    # Ear tags are compared ignoring spaces and letter case, so these are the same animal.
    # Only an on movement can be typed in like this: an off movement's tags are picked from the lookup
    Scenario: Movement details - On movement - The same ear tag written differently for two animals shows an error
        When I select "On movement" and continue
        When I submit movement details
            | Ear tag number   | Movement date |
            | UK400000000001   | 01/01/2025    |
            | uk 400000 000001 | 01/01/2025    |
        Then I should see the error "The ear tag number for animal 2 has already been added to this movement"

    # Reporting deadline not present in prototype, number of days and error message to be confirmed against the story

    Scenario Outline: Movement details - <movementType> - Error shown when the movement date is too far in the past
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK<herd>000001 | 1/1/1891      |
        Then I should see the error "Movement date for animal 1 must be on or after 1 January 2025"

        Examples:
            | movementType | herd   |
            | On movement  | 400000 |
            | Off movement | 200000 |

    Scenario Outline: Movement details - <movementType> - Ear tag number - Max length validation
        When I select "<movementType>" and continue
        When I enter 255 characters into the "Ear tag number" field
        When I enter "01/01/2025" into the "Movement date" field
        And I continue from the "Movement details" page
        Then the "Ear tag number" field shows the error "Ear tag number for animal 1 must be 15 characters or fewer"

        Examples:
            | movementType |
            | On movement  |
            | Off movement |

    # An on movement brings an animal onto the holding, so one already on it is rejected.
    # The message is new copy (Q45), still to be confirmed by content
    Scenario: Movement details - On movement - Ear tag number - Error shown when the animal is already on the holding
        When I select "On movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 01/01/2025    |
        Then I should see the error "The animal ear tag number you have entered for animal 1 is already registered on your holding"

    # Animal 1 is valid; every other animal has its own ear tag or date error
    Scenario: Movement details - On movement - Verify error messages for multiple animal entries
        When I select "On movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK400000000001 | 01/01/2025    |
            | UK000000000000 | 01/01/2025    |
            | UK400000000001 | 01/01/2025    |
            | UK400000000004 |               |
            |                | 01/01/2025    |
            | UK400000000006 | 1/1/2099      |
            | UK400000000007 | 29/02/2023    |
            | UK400000000008 | 1/1/1891      |
        Then I should see the errors:
            | The animal ear tag number you have entered for animal 2 is not registered |
            | The ear tag number for animal 3 has already been added to this movement   |
            | Enter the movement date for animal 4                                      |
            | Enter the ear tag number for animal 5                                     |
            | Movement date for animal 6 must be today or in the past                   |
            | Movement date for animal 7 must be a real date, for example 27/3/2026     |
            | Movement date for animal 8 must be on or after 1 January 2025             |

    # Animal 1 is valid; every other animal has its own ear tag or date error.
    # Unlike the on movement version, there's no ear tag that isn't on the holding: the lookup only
    # shows "No results found" for one, so the page can't be continued with it (see the scenario
    # "Error shown when the ear tag is not registered" for that error)
    Scenario: Movement details - Off movement - Verify error messages for multiple animal entries
        When I select "Off movement" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | UK200000000001 | 01/01/2025    |
            | UK200000000001 | 01/01/2025    |
            | UK200000000003 |               |
            |                | 01/01/2025    |
            | UK200000000005 | 1/1/2099      |
            | UK200000000006 | 29/02/2023    |
            | UK200000000007 | 1/1/1891      |
        Then I should see the errors:
            | The ear tag number for animal 2 has already been added to this movement |
            | Enter the movement date for animal 3                                    |
            | Enter the ear tag number for animal 4                                   |
            | Movement date for animal 5 must be today or in the past                 |
            | Movement date for animal 6 must be a real date, for example 27/3/2026   |
            | Movement date for animal 7 must be on or after 1 January 2025           |

    # Ear tag formats from the BA. The validation is in the next release, so remove @fixme then.
    # The ear tags are the BA's examples: replace them with the test data given with the release.
    # - EU imports keep their original ear tag (non-EU imports are given new UK ear tags)
    # - Pre-June 2000 UK ear tags were alphanumeric, e.g. UK AB1234 00123. They aren't issued any
    #   more, but legacy ear tags are still in the systems and must be accepted
    # Off movements need animals with these ear tags on the holding in the test data
    @fixme
    Scenario Outline: Movement details - <movementType> - Ear tag number - <type> ear tag '<earTag>' is accepted
        When I select "<movementType>" and continue
        When I submit movement details
            | Ear tag number | Movement date |
            | <earTag>       | 01/01/2025    |
        Then I should see the heading "Check movement details"

        Examples:
            | movementType | type        | earTag          |
            | On movement  | EU import   | IE123456789012  |
            | On movement  | EU import   | FR123456789012  |
            | On movement  | EU import   | DE123456789012  |
            | On movement  | Pre-2000 UK | UK AB1234 00123 |
            | Off movement | EU import   | IE123456789012  |
            | Off movement | EU import   | FR123456789012  |
            | Off movement | EU import   | DE123456789012  |
            | Off movement | Pre-2000 UK | UK AB1234 00123 |
