@ui @frontoffice @dev
Feature: Cattle on holding - View Animals on holding

    # These scenarios check rules (counts agree, search results match the search, details match
    # the list) rather than exact animals, so they keep working when the data changes. The same steps
    # run on dev (mvp/dev). "I note every animal on the holding" takes a snapshot of the list during
    # the scenario, and the expected search results are worked out from it.
    # The @localonly scenarios at the end check lis-fake-service's unusual cattle one by one, as each
    # is there to show one particular case.

    @LREG-530
    Scenario: Cattle on holding - View Animals on holding - Single CPH holding - All animals on the holding are listed
        Given I am authenticated as a front office user with a single CPH holding
        Then I should see the Cattle overview page with the following details:
            | CPH         | Holding name  |
            | 22/001/0001 | Oakfield Farm |
        When I click the Cattle on holding link
        And the heading should display "Cattle on holding"
        And I should be able to search for an animal using ear tag, sex or breed
        Then the number of animals listed matches the Cattle on holding count
        And the Animals on Holding table has the columns:
            | Ear tag number | Date of birth | Age | Date on holding | Sex | Breed |
        And every animal's Age matches its Date of birth

    Scenario Outline: Cattle on holding - View Animals on holding - Single CPH holding - The table sorts by <column>
        Given I am authenticated as a front office user with a single CPH holding
        Then I should see the Cattle overview page with the following details:
            | CPH         | Holding name  |
            | 22/001/0001 | Oakfield Farm |
        When I click the Cattle on holding link
        When I sort the table by "<column>"
        Then the table is sorted by "<column>" in "<firstClick>" order
        When I sort the table by "<column>"
        Then the table is sorted by "<column>" in "<secondClick>" order

        # Ear tag number is already sorted ascending when the page loads, so the first click flips it
        Examples:
            | column          | firstClick | secondClick |
            | Ear tag number  | descending | ascending   |
            | Date of birth   | ascending  | descending  |
            | Age             | ascending  | descending  |
            | Date on holding | ascending  | descending  |
            | Sex             | ascending  | descending  |
            | Breed           | ascending  | descending  |

    @LREG-706
    Scenario: Cattle on holding - View Cattle Details - Single CPH holding - Selecting an ear tag shows that animal's cattle details
        Given I am authenticated as a front office user with a single CPH holding
        Then I should see the Cattle overview page with the following details:
            | CPH         | Holding name  |
            | 22/001/0001 | Oakfield Farm |
        When I click the Cattle on holding link
        And the heading should display "Cattle on holding"
        And I click the first animal's ear tag link
        Then I should be navigated to the Cattle Details page
        And the Cattle Details match the animal I selected

    @LREG-706
    Scenario: Cattle on holding - View Cattle Details - Multiple CPH holdings - Selecting an ear tag shows that animal's cattle details
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/002/0002" CPH number link
        Then I should see the Cattle overview page with the following details:
            | CPH         | Holding name   |
            | 22/002/0002 | Fairfield Farm |
        When I click the Cattle on holding link
        And the heading should display "Cattle on holding"
        And I click the first animal's ear tag link
        Then I should be navigated to the Cattle Details page
        And the Cattle Details match the animal I selected

    @LREG-530
    Scenario: Cattle on holding - Search Animals on Holding - Partial ear tag search returns only matching ear tags, across every page
        Given I am authenticated as a front office user with a single CPH holding
        Then I should see the Cattle overview page with the following details:
            | CPH         | Holding name  |
            | 22/001/0001 | Oakfield Farm |
        When I click the Cattle on holding link
        And I note every animal on the holding
        And I search for the herd number of the first noted animal
        Then the search returns exactly the noted animals whose ear tag contains the search term

    @LREG-530
    Scenario Outline: Cattle on holding - Search Animals on Holding - Ear tag search ignores spaces and letter case - <writing>
        Given I am authenticated as a front office user with a single CPH holding
        Then I should see the Cattle overview page with the following details:
            | CPH         | Holding name  |
            | 22/001/0001 | Oakfield Farm |
        When I click the Cattle on holding link
        And I search for an ear tag from the list written "<writing>"
        Then the search finds only that animal
        Examples: Ways of writing the ear tag of the first animal listed
            | writing                             |
            | without spaces                      |
            | with a space after the country code |
            | in lower case                       |
            | without spaces in lower case        |

    @LREG-530
    Scenario Outline: Cattle on holding - Search Animals on Holding - No results message for a search term with no matches - <searchTerm>
        Given I am authenticated as a front office user with a single CPH holding
        Then I should see the Cattle overview page with the following details:
            | CPH         | Holding name  |
            | 22/001/0001 | Oakfield Farm |
        When I click the Cattle on holding link
        And I search using search term '<searchTerm>'
        Then I should see no results returned for search term '<searchTerm>'
        Examples: Search terms that return no result
            | searchTerm |
            | !@£$%^&*() |
            | 099999     |
            | ABXXYD     |
            | fe male    |
            | ma le      |

    @LREG-530
    Scenario: Cattle on holding - Search Animals on Holding - Searching "male" returns only male animals, not female
        Given I am authenticated as a front office user with a single CPH holding
        Then I should see the Cattle overview page with the following details:
            | CPH         | Holding name  |
            | 22/001/0001 | Oakfield Farm |
        When I click the Cattle on holding link
        And I note every animal on the holding
        And I search using search term 'male'
        Then the search returns exactly the noted animals whose Sex is "Male"

    @LREG-530 @localonly
    Scenario: Cattle on holding - View Animals on holding - A holding with no cattle - told there are none
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/051/0051" CPH number link
        When I click the Cattle on holding link
        Then I should see the heading "Cattle on holding"
        And I should see the message "There are no cattle currently registered on your holding."

    # 22/050/0050 has 12 cattle in lis-fake-service, each normal apart from one thing (@localonly, as only
    # lis-dev is sure to have them). Since lis-api-cattle 0.64.0 lis-dev's seed copies them into the Cattle API's
    # own tables, which can't hold two of the oddities: UK600000000005's breed code ZZZ isn't a breed, so it is
    # stored with no breed, and UK600000000003 gets a registration date (its birth date), as every LIS animal has one
    @LREG-530 @localonly
    Scenario: Cattle on holding - View Animals on holding - Unusual cattle - all listed, with missing details shown as not supplied
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/050/0050" CPH number link
        Then I should see the Cattle overview page with the following details:
            | CPH         | Holding name  | Cattle on holding | In Progress | Cattle Errors |
            | 22/050/0050 | Edgecase Farm | 12                | 0           | 0             |
        When I click the Cattle on holding link
        And the heading should display "Cattle on holding"
        Then I should see the following Animals on Holding:
            | Ear tag number   | Date of birth | Age                             | Date on holding | Sex     | Breed                 |
            | UK 600000 000001 | 1 Mar 2023    | formatDateYearMonth:1 Mar 2023  | 1 Mar 2023      | Female  | Not supplied          |
            | UK 600000 000002 | 1 Mar 2023    | formatDateYearMonth:1 Mar 2023  | 1 Mar 2023      | Unknown | HF, Holstein Friesian |
            | UK 600000 000003 | 1 Mar 2023    | formatDateYearMonth:1 Mar 2023  | 1 Mar 2023      | Female  | HF, Holstein Friesian |
            | UK 600000 000004 | 1 Mar 2023    | formatDateYearMonth:1 Mar 2023  | Not supplied    | Female  | HF, Holstein Friesian |
            | UK 600000 000005 | 1 Mar 2023    | formatDateYearMonth:1 Mar 2023  | 1 Mar 2023      | Female  | Not supplied          |
            | UK 600000 000006 | 1 Mar 2012    | formatDateYearMonth:1 Mar 2012  | 1 Mar 2012      | Female  | HF, Holstein Friesian |
            | UK 600000 000007 | 1 Mar 2023    | formatDateYearMonth:1 Mar 2023  | 1 Mar 2023      | Female  | HF, Holstein Friesian |
            | UK 600000 000008 | 1 Mar 1990    | formatDateYearMonth:1 Mar 1990  | 1 Mar 1990      | Female  | HF, Holstein Friesian |
            | UK 600000 000009 | 29 Feb 2024   | formatDateYearMonth:29 Feb 2024 | 29 Feb 2024     | Female  | HF, Holstein Friesian |
            | UK 600000 000010 | 1 Mar 2023    | formatDateYearMonth:1 Mar 2023  | 1 Mar 2023      | Female  | HF, Holstein Friesian |
            | UK 600000 000011 | 1 Mar 2023    | formatDateYearMonth:1 Mar 2023  | 1 Mar 2023      | Female  | HF, Holstein Friesian |
            | UK 600000 000012 | 1 Mar 2023    | formatDateYearMonth:1 Mar 2023  | 1 Mar 2023      | Female  | HF, Holstein Friesian |

    # No "no registration date" or "a breed code that isn't in use" case since lis-api-cattle 0.64.0: see the
    # note on the scenario above
    @LREG-706 @localonly
    Scenario Outline: Cattle on holding - View Cattle Details - Unusual cattle - <case>
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/050/0050" CPH number link
        When I click the Cattle on holding link
        And I click on the "<earTag>" ear tag link
        Then I should be navigated to the Cattle Details page
        And I should see the following Cattle Details:
            | Ear tag number | Date of birth | Date registered | Date on holding | Age   | Sex   | Breed   | Dam type  | Genetic dam ear tag | Sire details              |
            | <earTag>       | <born>        | <registered>    | <onHolding>     | <age> | <sex> | <breed> | <damType> | <dam>               | No sire details recorded. |

        Examples:
            | case                           | earTag           | born        | registered   | onHolding    | age                | sex     | breed                  | damType      | dam              |
            | no breed                       | UK 600000 000001 | 1 Mar 2023  | 4 Mar 2023   | 1 Mar 2023   | 3 years, 9 months  | Female  | Not supplied           | Genetic      | UK 600000 000101 |
            | sex not known                  | UK 600000 000002 | 1 Mar 2023  | 4 Mar 2023   | 1 Mar 2023   | 3 years, 9 months  | Unknown | Holstein Friesian (HF) | Genetic      | UK 600000 000101 |
            | no date on holding             | UK 600000 000004 | 1 Mar 2023  | 4 Mar 2023   | Not supplied | 3 years, 9 months  | Female  | Holstein Friesian (HF) | Genetic      | UK 600000 000101 |
            | born in 1990                   | UK 600000 000008 | 1 Mar 1990  | 4 Mar 1990   | 1 Mar 1990   | 36 years, 9 months | Female  | Holstein Friesian (HF) | Genetic      | UK 600000 000101 |
            | born on 29 February            | UK 600000 000009 | 29 Feb 2024 | 3 Mar 2024   | 29 Feb 2024  | 2 years, 9 months  | Female  | Holstein Friesian (HF) | Genetic      | UK 600000 000101 |
            | no dam or sire                 | UK 600000 000010 | 1 Mar 2023  | 4 Mar 2023   | 1 Mar 2023   | 3 years, 9 months  | Female  | Holstein Friesian (HF) | Not supplied | Not supplied     |
            | restricted                     | UK 600000 000011 | 1 Mar 2023  | 4 Mar 2023   | 1 Mar 2023   | 3 years, 9 months  | Female  | Holstein Friesian (HF) | Genetic      | UK 600000 000101 |
            | registered before it was born  | UK 600000 000012 | 1 Mar 2023  | 1 Feb 2023   | 1 Mar 2023   | 3 years, 9 months  | Female  | Holstein Friesian (HF) | Genetic      | UK 600000 000101 |

    @LREG-706 @localonly
    Scenario: Cattle on holding - View Cattle Details - Unusual cattle - born to a surrogate dam, with a sire
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/050/0050" CPH number link
        When I click the Cattle on holding link
        And I click on the "UK 600000 000007" ear tag link
        Then I should be navigated to the Cattle Details page
        And I should see the following Cattle Details:
            | Ear tag number   | Date of birth | Date registered | Date on holding | Age               | Sex    | Breed                  | Dam type  | Genetic dam ear tag | Surrogate dam ear tag | Sire ear tag     | Sire name    |
            | UK 600000 000007 | 1 Mar 2023    | 4 Mar 2023      | 1 Mar 2023      | 3 years, 9 months | Female | Holstein Friesian (HF) | Surrogate | UK 600000 000101    | UK 600000 000102      | UK 600000 000103 | Not required |
