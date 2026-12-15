@ui @frontoffice @dev
Feature: Cattle on holding - View Holding Details

    @LREG-531
    Scenario: Cattle on holding - View Holding Details - No CPH holdings - User is told no holdings are linked to their account
        Given I am authenticated as a front office user with no CPH holding
        Then I should be informed I have no holdings associated to my account

    @LREG-531
    Scenario: Cattle on holding - View Holding Details - Multiple CPH holdings - All holdings linked to the user are listed
        Given I am authenticated as a front office user with multiple CPH holdings
        Then I should see the following CPH holdings:
            | CPH         | Holding name                                                                                       | Postcode     | Role          |
            | 22/002/0002 | Fairfield Farm                                                                                     | Not supplied | Owner, keeper |
            | 22/003/0003 | Not supplied                                                                                       | Not supplied | Owner, keeper |
            | 22/004/0004 | Hilltop Farm                                                                                       | Not supplied | Owner, keeper |
            | 22/005/0005 | Riverside Farm                                                                                     | Not supplied | Owner, keeper |
            | 22/006/0006 | Long Acre Farm                                                                                     | Not supplied | Owner, keeper |
            | 22/007/0007 | Orchard Farm                                                                                       | Not supplied | Owner, keeper |
            | 22/050/0050 | Edgecase Farm                                                                                      | Not supplied | Owner, keeper |
            | 22/051/0051 | Not supplied                                                                                       | Not supplied | Keeper        |
            | 22/052/0052 | Hilltop Farm                                                                                       | Not supplied | Owner, keeper |
            | 22/053/0053 | The Old Rectory Farm incorporating Lower Brookfield, Willow Bank, Mill End and Great Ashby Meadows | Not supplied | Owner, keeper |
            | 22/054/0054 | Owner Only Farm                                                                                    | Not supplied | Owner         |
            | 22/055/0055 | Closed Farm                                                                                        | Not supplied | Owner, keeper |
            | 22/056/0056 | Dormant Farm                                                                                       | Not supplied | Owner, keeper |

    @LREG-531
    Scenario: Cattle on holding - View Holding Details - Single CPH holding - Holding details tab shows the CPH number, holding name, address and herd mark
        Given I am authenticated as a front office user with a single CPH holding
        Then I should see the Cattle overview page with the following details:
            | CPH         | Holding name  | Cattle on holding | In Progress | Cattle Errors |
            | 22/001/0001 | Oakfield Farm | 35                | 0           | 0             |
        When I select the "Holding details" tab
        Then the "Holding details" tab should be active
        And the holding details caption should display "22/001/0001"
        Then I should see the heading "Oakfield Farm"
        And the holding details heading should display "Holding details"
        And I should see the following holding details for the CPH:
            | CPH number  | Holding name  | Address                                                    | Herd mark |
            | 22/001/0001 | Oakfield Farm | Oakfield FarmChurch LaneShrewsburyShropshireSY4 1ABEngland | UK 324537 |
        And I should see the following correspondence details for the CPH:
            | Address                                                                  |
            | Oakfield Livestock Office2 Market YardShrewsburyShropshireSY1 9ZYEngland |

    @LREG-531
    Scenario: Cattle on holding - View Holding Details - Multiple CPH holdings - Holding details tab shows the details of the selected CPH
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/004/0004" CPH number link
        Then I should see the Cattle overview page with the following details:
            | CPH         | Holding name | Cattle on holding | In Progress | Cattle Errors |
            | 22/004/0004 | Hilltop Farm | 1                 | 0           | 0             |
        When I select the "Holding details" tab
        Then the "Holding details" tab should be active
        And I should see the following holding details for the CPH:
            | CPH number  | Holding name | Address                                                     | Herd mark |
            | 22/004/0004 | Hilltop Farm | Hilltop FarmRidge RoadLavendonBuckinghamshireMK1 1ACEngland | UK 324789 |
        And I should see the following correspondence details for the CPH:
            | Address      |
            | Not supplied |

    @LREG-531
    Scenario: Cattle on holding - View Holding Details - Multiple CPH holdings - CPH number is shown as the caption when the holding name is missing
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/003/0003" CPH number link
        When I select the "Holding details" tab
        Then the "Holding details" tab should be active
        Then I should see the heading "22/003/0003"

    @LREG-531
    Scenario: Cattle on holding - View Holding Details - Single CPH holding - User cannot view a holding that is not linked to their account
        Given I am authenticated as a front office user with a single CPH holding
        When I navigate to the "cattle" holdings detail page for the CPH "22/003/0003"
        Then I should not be able to view the CPH holding

    # The holdings below are lis-fake-service's unusual ones (@localonly, as only lis-dev is sure to have
    # them). 22/052/0052 has the same name as 22/004/0004, so the CPH number has to tell them apart
    @LREG-531 @localonly
    Scenario Outline: Cattle on holding - View Holding Details - Unusual holdings - <case> - its own details are shown
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "<cph>" CPH number link
        Then I should see the Cattle overview page with the following details:
            | CPH   | Holding name | Cattle on holding | In Progress | Cattle Errors |
            | <cph> | <name>       | 0                 | 0           | 0             |
        When I select the "Holding details" tab
        Then I should see the following holding details for the CPH:
            | CPH number | Holding name | Address   | Herd mark  |
            | <cph>      | <name>       | <address> | <herdMark> |

        Examples:
            | case                         | cph         | name                                                                                               | address                                                      | herdMark     |
            | same name as another holding | 22/052/0052 | Hilltop Farm                                                                                       | Hilltop FarmStation RoadOlneyBuckinghamshireMK1 2ACEngland   | UK 600052    |
            | a very long name             | 22/053/0053 | The Old Rectory Farm incorporating Lower Brookfield, Willow Bank, Mill End and Great Ashby Meadows | Brookfield HouseBrook LaneOlneyBuckinghamshireMK1 2ADEngland | UK 600053    |
            | owner but not keeper         | 22/054/0054 | Owner Only Farm                                                                                    | Owner Only FarmWeston RoadOlneyBuckinghamshireMK1 2AEEngland | UK 600054    |
            | closed                       | 22/055/0055 | Closed Farm                                                                                        | Closed FarmWarrington RoadOlneyBuckinghamshireMK1 2AFEngland | Not recorded |
            | dormant                      | 22/056/0056 | Dormant Farm                                                                                       | Dormant FarmYardley RoadOlneyBuckinghamshireMK1 2AGEngland   | UK 600056    |

    @LREG-531 @localonly
    Scenario: Cattle on holding - View Holding Details - Unusual holdings - only a CPH number - everything else is shown as not supplied
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/051/0051" CPH number link
        When I select the "Holding details" tab
        Then I should see the heading "22/051/0051"
        And I should see the following holding details for the CPH:
            | CPH number  | Holding name | Address      | Herd mark    |
            | 22/051/0051 | Not supplied | Not supplied | Not recorded |
        And I should see the following correspondence details for the CPH:
            | Address      |
            | Not supplied |
