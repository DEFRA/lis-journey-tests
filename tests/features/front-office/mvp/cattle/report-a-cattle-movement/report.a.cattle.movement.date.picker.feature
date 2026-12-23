# On hold (@fixme) since 22 Dec 2026: lis-apps-cattle-move 0.58.0 calls the movement BFF (lis-be4fe-cattle-move) on
# every page, and that BFF is still being built, so every page shows "Cattle movements are currently unavailable".
# Remove @fixme when the devs say the BFF is ready, and clear drafts through it instead of in the browser
@fixme @ui @frontoffice @dev @cattlemovement @cattlemovementpositive
Feature: Cattle - Report a Cattle Movement - Movement date date picker

    Background: Sign in to the prototype and start Report a cattle movement
        Given I am authenticated as a front office user with a single CPH holding
        When I select Report a cattle movement

    Scenario Outline: Select todays date from the date picker - <movementType>
        When I select "<movementType>" and continue
        And I select "today" from the "Movement date" date picker
        Then the "Movement date" field shows "today"

        Examples:
            | movementType |
            | On movement  |
            | Off movement |

    Scenario Outline: Select a date from a previous month in the date picker - <movementType>
        When I select "<movementType>" and continue
        And I select "40 days ago" from the "Movement date" date picker
        Then the "Movement date" field shows "40 days ago"

        Examples:
            | movementType |
            | On movement  |
            | Off movement |

    Scenario Outline: Todays date is highlighted in the date picker - <movementType>
        When I select "<movementType>" and continue
        And I open the "Movement date" date picker
        Then "today" is shown as today in the "Movement date" date picker

        Examples:
            | movementType |
            | On movement  |
            | Off movement |

    Scenario Outline: Closing the date picker keeps the date already entered - <movementType>
        When I select "<movementType>" and continue
        And I type "11/2/2025" into the "Movement date" field
        And I open the "Movement date" date picker
        And I close the "Movement date" date picker
        Then the "Movement date" field shows "11/2/2025"

        Examples:
            | movementType |
            | On movement  |
            | Off movement |

    Scenario Outline: The date picker opens on the date already entered - <movementType>
        When I select "<movementType>" and continue
        And I type "11/2/2025" into the "Movement date" field
        And I open the "Movement date" date picker
        Then "11/2/2025" is selected in the "Movement date" date picker

        Examples:
            | movementType |
            | On movement  |
            | Off movement |
    Scenario Outline: Future dates cannot be selected in the date picker - <movementType>
        When I select "<movementType>" and continue
        And I open the "Movement date" date picker
        Then "tomorrow" is unavailable in the "Movement date" date picker

        Examples:
            | movementType |
            | On movement  |
            | Off movement |

    Scenario Outline: Opening the date picker with the <key> key moves focus into the calendar - <movementType>
        When I select "<movementType>" and continue
        And I tab to the "Movement date" date picker button
        And I press "<key>"
        Then "today" has focus in the "Movement date" date picker

        Examples:
            | movementType | key   |
            | On movement  | Enter |
            | On movement  | Space |
            | Off movement | Enter |
            | Off movement | Space |

    Scenario Outline: Selecting a date using only the keyboard - <movementType> - <key>
        When I select "<movementType>" and continue
        And I tab to the "Movement date" date picker button
        And I press "Enter"
        And I press "<key>"
        Then "<date>" has focus in the "Movement date" date picker
        When I press "Enter"
        Then the "Movement date" date picker is closed
        And the "Movement date" field shows "<date>"

        Examples:
            | movementType | key       | date       |
            | On movement  | ArrowLeft | yesterday  |
            | On movement  | ArrowUp   | 7 days ago |
            | Off movement | ArrowLeft | yesterday  |
            | Off movement | ArrowUp   | 7 days ago |

    Scenario Outline: Closing the date picker with the Escape key - <movementType>
        When I select "<movementType>" and continue
        And I tab to the "Movement date" date picker button
        And I press "Enter"
        And I press "Escape"
        Then the "Movement date" date picker is closed
        And the "Movement date" date picker button has focus
        And the "Movement date" field shows ""

        Examples:
            | movementType |
            | On movement  |
            | Off movement |
