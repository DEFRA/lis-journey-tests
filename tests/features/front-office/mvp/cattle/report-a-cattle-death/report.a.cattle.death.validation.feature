@ui @frontoffice @dev @cattledeath @cattledeathnegative @holding-22-002-0002 @lock:death-22-002-0002
Feature: Cattle - Report a Cattle Death - Validation

    # Runs on 22/002/0002, one of the multiple holdings user's holdings, so it has its own death
    # report draft and runs alongside the positive feature (22/001/0001). The @holding tag tells the
    # hook which draft to clear: keep it the same as the holding opened in the Background.
    # The holding's only animal is UK200000000013 (registered). Its unregistered ear tags are
    # UK324787100001-010, from the death BFF's UnallocatedEarTag__Data setting in lis-dev.
    # It shares the holding with the other death feature on it, so both have the same @lock tag, which
    # stops their scenarios running at the same time

    Background: Sign in to the MVP and start Register a cattle birth
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/002/0002" CPH number link
        When I select Report a cattle death

    Scenario: Is the animal registered on your holding - Error shown when no option is selected
        And I continue from the "Is the animal registered on your holding?" page
        Then I should see the error "Select if the animal is already registered to your holding"

    Scenario: Registered Animal details - Errors shown when the ear tag and date of death are empty
        When I select "Yes" to is the animal registered
        And I continue from the "Animal details" page
        Then I should see the errors:
            | Enter all or part of the animal ear tag number you are reporting |
            | Enter the date the animal died                                   |
        And the error summary has focus

    Scenario Outline: Registered Animal details - <field> - <case> - no results found
        When I select "Yes" to is the animal registered
        When I search for "<value>" in the "<field>" field
        Then the "<field>" field shows No results found

        Examples:
            | field                 | case                          | value          |
            | Animal ear tag number | invalid format                | £$%^&&         |
            | Animal ear tag number | valid format but doesnt exist | UK000000000000 |
            | Animal ear tag number | an unregistered ear tag       | UK324787100001 |

    Scenario Outline: Registered Animal details - Date Of Death errors - <case>
        When I select "Yes" to is the animal registered
        When I submit tag "<earTag>" and date of death "<dod>"
        Then I should see the error "<error>"

        Examples:
            | case                      | earTag         | dod        | error                                                     |
            | date of death in future   | UK200000000013 | 1/1/2099   | Date of death needs to be in the past                     |
            | date of death is tomorrow | UK200000000013 | tomorrow   | Date of death needs to be in the past                     |
            | US style date of death    | UK200000000013 | 12/20/2025 | Date of death must be a real date, for example 01/05/2026 |
            | Non leap year             | UK200000000013 | 29/02/2023 | Date of death must be a real date, for example 01/05/2026 |
            | invalid date of death     | UK200000000013 | ABCDEFG    | Date of death must be a real date, for example 01/05/2026 |
            | dashes, not slashes       | UK200000000013 | 1-1-2026   | Date of death must be a real date, for example 01/05/2026 |
            | two digit year            | UK200000000013 | 01/01/26   | Date of death must be a real date, for example 01/05/2026 |

    # UK123456301551 is not registered to this holding in the MVP test data.
    # On hold (@fixme): AC6 is struck out until the BA and PO agree how to signpost keepers for a
    # dead animal whose tag isn't in LIS. Remove @fixme and update the error if AC6 comes back
    @fixme
    Scenario: Registered Animal details - Animal ear tag number - animal not registered to your holding
        When I select "Yes" to is the animal registered
        When I submit tag "UK123456301551" and date of death "01/01/2026"
        Then I should see the error "This animal does not appear to be registered to your holding. If you believe this is incorrect, contact BCMS"
        And the "Animal ear tag number" field shows the error "This animal does not appear to be registered to your holding. If you believe this is incorrect, contact BCMS"

    Scenario: Registered Animal details page - Max length validation
        When I select "Yes" to is the animal registered
        When I enter 255 characters into the "Animal ear tag number" field
        When I enter 255 characters into the "Date of death" field
        And I continue from the "Animal details" page
        Then the "Animal ear tag number" field shows the error "Animal ear tag number must be 15 characters or fewer"
        Then the "Date of death" field shows the error "Date of death must be a real date, for example 01/05/2026"

    Scenario: Unregistered Animal details - Errors shown when all fields are empty
        When I select "No" to is the animal registered
        And I continue from the "Animal details" page
        Then I should see the errors:
            | Enter the animal ear tag number you are reporting                                                            |
            | Enter the date the animal was born                                                                           |
            | Enter the date the animal died                                                                               |
            | Select if the animal is male or female                                                                       |
            | Enter the animal breed or breed code into the text box and select the correct one from the suggested options |
        And the error summary has focus

    Scenario Outline: Unregistered Animal details - <field> - <case> - no results found
        When I select "No" to is the animal registered
        When I search for "<value>" in the "<field>" field
        Then the "<field>" field shows No results found

        Examples:
            | field                 | case                          | value          |
            | Animal ear tag number | invalid format                | £$%^&&         |
            | Animal ear tag number | valid format but doesnt exist | UK000000000000 |
            | Animal ear tag number | a registered animal           | UK200000000013 |

    Scenario Outline: Unregistered Animal details - Date Of Death errors - <case>
        When I select "No" to is the animal registered
        And I submit valid animal details with "<earTag>", "<dob>","<dod>", "<sex>", and "<breed>"
        Then I should see the error "<error>"

        Examples:
            | case                      | earTag         | dob        | dod        | sex    | breed          | error                                                     |
            | date of death in future   | UK324787100001 | 01/01/2025 | 1/1/2099   | Female | Limousin (LIM) | Date of death needs to be in the past                     |
            | date of death is tomorrow | UK324787100001 | 01/01/2025 | tomorrow   | Female | Limousin (LIM) | Date of death needs to be in the past                     |
            | US style date of death    | UK324787100001 | 01/01/2025 | 12/20/2025 | Female | Limousin (LIM) | Date of death must be a real date, for example 01/05/2026 |
            | Non leap year             | UK324787100001 | 01/01/2025 | 29/02/2026 | Female | Limousin (LIM) | Date of death must be a real date, for example 01/05/2026 |
            | Death before birth date   | UK324787100001 | 01/01/2025 | 22/02/2023 | Female | Limousin (LIM) | Date of death cannot be before the date of birth          |
            | invalid date of death     | UK324787100001 | 01/01/2025 | ABCDEFG    | Male   | Limousin (LIM) | Date of death must be a real date, for example 01/05/2026 |

    # Checks only the Date of birth error, as a future birth date may also trigger the date of death error
    Scenario Outline: Unregistered Animal details - Date Of Birth errors - <case>
        When I select "No" to is the animal registered
        And I submit valid animal details with "<earTag>", "<dob>","<dod>", "<sex>", and "<breed>"
        Then the "Date of birth" field shows the error "<error>"

        Examples:
            | case                      | earTag         | dob        | dod   | sex    | breed          | error                                                     |
            | date of birth in future   | UK324787100001 | 1/1/2099   | today | Female | Limousin (LIM) | Date of birth must be in the past                         |
            | date of birth is tomorrow | UK324787100001 | tomorrow   | today | Female | Limousin (LIM) | Date of birth must be in the past                         |
            | US style date of birth    | UK324787100001 | 12/20/2025 | today | Female | Limousin (LIM) | Date of birth must be a real date, for example 01/05/2026 |
            | Non leap year             | UK324787100001 | 29/02/2023 | today | Female | Limousin (LIM) | Date of birth must be a real date, for example 01/05/2026 |
            | invalid date of birth     | UK324787100001 | ABCDEFG    | today | Female | Limousin (LIM) | Date of birth must be a real date, for example 01/05/2026 |

    Scenario Outline: Unregistered Animal details - Breed - <case> - no results found
        When I select "No" to is the animal registered
        When I search for "<value>" in the "Breed" field
        Then the "Breed" field shows No results found

        Examples:
            | case                          | value       |
            | invalid format                | £$%^&&      |
            | valid format but doesnt exist | Test (TEST) |

    Scenario: Unregistered Animal details page - Max length validation
        When I select "No" to is the animal registered
        When I enter 255 characters into the "Animal ear tag number" field
        When I enter 255 characters into the "Date of birth" field
        When I enter 255 characters into the "Date of death" field
        When I select "male" as the sex of the animal
        When I enter 255 characters into the "Breed" field
        And I select Continue from the "Animal details" page
        Then I should see the errors:
            | Animal ear tag number must be 15 characters or fewer      |
            | Date of birth must be a real date, for example 01/05/2026 |
            | Date of death must be a real date, for example 01/05/2026 |
            | Breed must be 50 characters or fewer                      |

    # Needs a dev way to make the death report service return a 5xx, so remove @fixme when there is one
    # and fill in the "the cattle death report service is failing" step.
    # The AC says the draft is kept so the keeper can retry: add a check for that once
    # we know which page the error is shown on
    @fixme
    Scenario: Now send your cattle death report - Error shown when the death report service fails
        Given the cattle death report service is failing
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000013" and date of death "01/01/2026"
        And I continue from the "Check animal details" page
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
        Then I should see the message "Sorry, there is a problem with this service. Try again later."

    Scenario: Report cattle deaths - Error shown when add more deaths is not answered
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000013" and date of death "01/01/2026"
        And I continue from the "Check animal details" page
        And I continue from the "Report cattle deaths" page
        Then I should see the errors:
            | Select yes to report more deaths, or no to continue |
        And the error summary has focus

    # There's no known way to reach an empty Report cattle deaths page (waiting on the BA),
    # so remove @fixme and fill in the "I am on an empty Report cattle deaths page" step when there is
    @fixme
    Scenario: Report cattle deaths - Answering No with no deaths recorded shows the add at least one animal error
        Given I am on an empty Report cattle deaths page
        When I submit "No" for add more animals for deaths
        Then I should see the error "Add at least one animal report before continuing"

    # Ear tag formats from the BA. The validation is in the next release, so remove @fixme then.
    # The ear tags are the BA's examples: replace them with the test data given with the release.
    # - EU imports keep their original ear tag (non-EU imports are given new UK ear tags)
    # - Pre-June 2000 UK ear tags were alphanumeric, e.g. UK AB1234 00123. They aren't issued any
    #   more, but legacy ear tags are still in the systems and must be accepted
    # Registered animals need animals with these ear tags on the holding in the test data
    @fixme
    Scenario Outline: Registered Animal details - Animal ear tag number - <type> ear tag '<earTag>' is accepted
        When I select "Yes" to is the animal registered
        When I submit tag "<earTag>" and date of death "today"
        Then I should see the heading "Check animal details"

        Examples:
            | type        | earTag          |
            | EU import   | IE123456789012  |
            | EU import   | FR123456789012  |
            | EU import   | DE123456789012  |
            | Pre-2000 UK | UK AB1234 00123 |

    @fixme
    Scenario Outline: Unregistered Animal details - Animal ear tag number - <type> ear tag '<earTag>' is accepted
        When I select "No" to is the animal registered
        And I submit valid animal details with "<earTag>", "01/01/2025","today", "Female", and "Limousin (LIM)"
        Then I should see the heading "Check animal details"

        Examples:
            | type        | earTag          |
            | EU import   | IE123456789012  |
            | EU import   | FR123456789012  |
            | EU import   | DE123456789012  |
            | Pre-2000 UK | UK AB1234 00123 |

    # Ear tag lookups are mandatory: typing part of an ear tag without picking a suggestion is rejected.
    # The error wording isn't confirmed yet. Registered assumes the not on your holding error, and
    # unregistered assumes the same error as the birth calf lookup: update them from the page if they fail.
    # Registered is on hold (@fixme) with AC6, as it uses the AC6 error: remove @fixme when AC6 comes back
    @fixme
    Scenario: Registered Animal details - Animal ear tag number - typed but no suggestion picked - error
        When I select "Yes" to is the animal registered
        And I search for "001" in the "Animal ear tag number" field
        And I continue from the "Animal details" page
        Then the "Animal ear tag number" field shows the error "This animal does not appear to be registered to your holding. If you believe this is incorrect, contact BCMS"

    Scenario: Unregistered Animal details - Animal ear tag number - typed but no suggestion picked - error
        When I select "No" to is the animal registered
        And I search for "001" in the "Animal ear tag number" field
        And I continue from the "Animal details" page
        Then I should see the errors:
            | Enter the animal ear tag number you are reporting                                                            |
            | Enter the date the animal was born                                                                           |
            | Enter the date the animal died                                                                               |
            | Select if the animal is male or female                                                                       |
            | Enter the animal breed or breed code into the text box and select the correct one from the suggested options |

    # A typed breed is matched on submit. One that matches no breed gets this error
    Scenario: Unregistered Animal details - Breed - typed breed that doesn't match any breed - error
        When I select "No" to is the animal registered
        And I search for "Test (TEST)" in the "Breed" field
        And I continue from the "Animal details" page
        Then the "Breed" field shows the error "Enter the animal breed or breed code into the text box and select the correct one from the suggested options"
