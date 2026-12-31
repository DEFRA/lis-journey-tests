@ui @frontoffice @dev @cattledeath @cattledeathpositive @holding-22-002-0002 @lock:death-22-002-0002
Feature: Cattle - Report a Cattle Death - Date pickers

    # Runs on 22/002/0002, one of the multiple holdings user's holdings, so it has its own death
    # report draft and runs alongside the positive feature (22/001/0001). The @holding tag tells the
    # hook which draft to clear: keep it the same as the holding opened in the Background.
    # The holding's only animal is UK200000000013 (registered). Its unregistered ear tags are
    # UK324787100001-010, from the death BFF's UnallocatedEarTag__Data setting in lis-dev.
    # It shares the holding with the other death feature on it, so both have the same @lock tag, which
    # stops their scenarios running at the same time

    # Registered animals (Yes) only have a Date of death field.
    # Unregistered animals (No) have both Date of birth and Date of death fields.
     Background: Sign in to the MVP and start Register a cattle birth
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/002/0002" CPH number link
        When I select Report a cattle death

    Scenario Outline: Select todays date from the <field> date picker - animal registered: <registered>
        When I select "<registered>" to is the animal registered
        And I select "today" from the "<field>" date picker
        Then the "<field>" field shows "today"

        Examples:
            | registered | field         |
            | Yes        | Date of death |
            | No         | Date of birth |
            | No         | Date of death |

    Scenario Outline: Select a date from a previous month in the <field> date picker - animal registered: <registered>
        When I select "<registered>" to is the animal registered
        And I select "40 days ago" from the "<field>" date picker
        Then the "<field>" field shows "40 days ago"

        Examples:
            | registered | field         |
            | Yes        | Date of death |
            | No         | Date of birth |
            | No         | Date of death |

    Scenario Outline: Todays date is highlighted in the <field> date picker - animal registered: <registered>
        When I select "<registered>" to is the animal registered
        And I open the "<field>" date picker
        Then "today" is shown as today in the "<field>" date picker

        Examples:
            | registered | field         |
            | Yes        | Date of death |
            | No         | Date of birth |
            | No         | Date of death |

    Scenario Outline: Future dates cannot be selected in the <field> date picker - animal registered: <registered>
        When I select "<registered>" to is the animal registered
        And I open the "<field>" date picker
        Then "tomorrow" is unavailable in the "<field>" date picker

        Examples:
            | registered | field         |
            | Yes        | Date of death |
            | No         | Date of birth |
            | No         | Date of death |

    Scenario Outline: Closing the <field> date picker keeps the date already entered - animal registered: <registered>
        When I select "<registered>" to is the animal registered
        And I type "11/2/2025" into the "<field>" field
        And I open the "<field>" date picker
        And I close the "<field>" date picker
        Then the "<field>" field shows "11/2/2025"

        Examples:
            | registered | field         |
            | Yes        | Date of death |
            | No         | Date of birth |
            | No         | Date of death |

    Scenario Outline: The <field> date picker opens on the date already entered - animal registered: <registered>
        When I select "<registered>" to is the animal registered
        And I type "11/2/2025" into the "<field>" field
        And I open the "<field>" date picker
        Then "11/2/2025" is selected in the "<field>" date picker

        Examples:
            | registered | field         |
            | Yes        | Date of death |
            | No         | Date of birth |
            | No         | Date of death |

    Scenario: Registered animal - date of death picked from the date picker - continues to Check animal details
        When I select "Yes" to is the animal registered
        And I search for "UK200000000013" in the "Animal ear tag number" field
        And I select "UK200000000013" from the "Animal ear tag number" field suggestions
        And I select "today" from the "Date of death" date picker
        And I continue from the "Animal details" page
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000013 |
            | Date of death                | today            |

    Scenario: Unregistered animal - dates picked from the date pickers - continues to Check animal details
        When I select "No" to is the animal registered
        And I search for "UK324787100001" in the "Animal ear tag number" field
        And I select "UK324787100001" from the "Animal ear tag number" field suggestions
        And I select "40 days ago" from the "Date of birth" date picker
        And I select "today" from the "Date of death" date picker
        And I select the "Female" radio
        And I search for "LIM" in the "Breed" field
        And I select "Limousin (LIM)" from the "Breed" field suggestions
        And I continue from the "Animal details" page
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324787 100001 |
            | Date of birth                | 40 days ago      |
            | Date of death                | today            |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |

    Scenario: Each date picker only fills its own field - animal registered: No
        When I select "No" to is the animal registered
        And I select "today" from the "Date of death" date picker
        Then the "Date of death" field shows "today"
        And the "Date of birth" field shows ""
    Scenario Outline: The <field> date picker opens on the current month - animal registered: <registered>
        When I select "<registered>" to is the animal registered
        And I open the "<field>" date picker
        Then the "<field>" date picker shows the month of "today"

        Examples:
            | registered | field         |
            | Yes        | Date of death |
            | No         | Date of birth |
            | No         | Date of death |

    Scenario Outline: Opening the <field> date picker with the <key> key moves focus into the calendar - animal registered: <registered>
        When I select "<registered>" to is the animal registered
        And I tab to the "<field>" date picker button
        And I press "<key>"
        Then "today" has focus in the "<field>" date picker

        Examples:
            | registered | field         | key   |
            | Yes        | Date of death | Enter |
            | Yes        | Date of death | Space |
            | No         | Date of birth | Enter |
            | No         | Date of death | Space |

    Scenario Outline: Selecting a date in the <field> date picker using only the keyboard - <key> - animal registered: <registered>
        When I select "<registered>" to is the animal registered
        And I tab to the "<field>" date picker button
        And I press "Enter"
        And I press "<key>"
        Then "<date>" has focus in the "<field>" date picker
        When I press "Enter"
        Then the "<field>" date picker is closed
        And the "<field>" field shows "<date>"

        Examples:
            | registered | field         | key       | date       |
            | Yes        | Date of death | ArrowLeft | yesterday  |
            | Yes        | Date of death | ArrowUp   | 7 days ago |
            | No         | Date of birth | ArrowLeft | yesterday  |
            | No         | Date of death | ArrowUp   | 7 days ago |

    Scenario Outline: Closing the <field> date picker with the Escape key - animal registered: <registered>
        When I select "<registered>" to is the animal registered
        And I tab to the "<field>" date picker button
        And I press "Enter"
        And I press "Escape"
        Then the "<field>" date picker is closed
        And the "<field>" date picker button has focus
        And the "<field>" field shows ""

        Examples:
            | registered | field         |
            | Yes        | Date of death |
            | No         | Date of birth |
            | No         | Date of death |

    Scenario: Registered Animal details fields are in keyboard tab order
        When I select "Yes" to is the animal registered
        And I focus the "Animal ear tag number" field
        Then pressing Tab moves focus through:
            | Role       | Name          |
            | textbox    | Date of death |
            | datepicker | Date of death |
            | button     | Continue      |

    # Tab lands on the selected radio and the next Tab leaves the group, so Female is selected first
    Scenario: Unregistered Animal details fields are in keyboard tab order
        When I select "No" to is the animal registered
        And I select the "Female" radio
        And I focus the "Animal ear tag number" field
        Then pressing Tab moves focus through:
            | Role       | Name          |
            | textbox    | Date of birth |
            | datepicker | Date of birth |
            | textbox    | Date of death |
            | datepicker | Date of death |
            | radio      | Female        |
            | combobox   | Breed         |
            | button     | Continue      |
