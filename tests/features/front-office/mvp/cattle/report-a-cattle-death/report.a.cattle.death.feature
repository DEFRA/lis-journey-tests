@ui @frontoffice @dev @cattledeath @cattledeathpositive
Feature: Cattle - Report a Cattle Death - Positive scenarios

    Background: Sign in to the MVP and start Register a cattle birth
        Given I am authenticated as a front office user with a single CPH holding
        When I select Report a cattle death

    Scenario: Report a cattle death for a registered animal
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000001 |
            | Date of death                | 1 January 2026   |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 200000 000001" is "Ready to send"
        And I click on the "UK 200000 000001" ear tag link
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000001 |
            | Date of death                | 1 January 2026   |
        And I continue from the "Check animal details" page
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for an unregistered animal
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100001", "11/2/2025","01/1/2026", "Male", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100001 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Male             |
            | Breed                        | Limousin (LIM)   |
        And I continue from the "Check animal details" page
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for a registered animal then change the Registration status from the summary page
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000001 |
            | Date of death                | 1 January 2026   |
        And I change the "Animal registered on holding" of the animal
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100009", "11/2/2025","01/1/2026", "Male", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100009 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Male             |
            | Breed                        | Limousin (LIM)   |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 324537 100009" is "Ready to send"
        And I continue from the "Report cattle deaths" page
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for a registered animal then change the Ear tag from the summary page
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000001 |
            | Date of death                | 1 January 2026   |
        And I change the "Animal ear tag number" of the animal
        When I submit tag "UK300000000024" and date of death "02/02/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 300000 000024 |
            | Date of death                | 2 February 2026  |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 300000 000024" is "Ready to send"
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for a registered animal then change the Date of death from the summary page
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000001 |
            | Date of death                | 1 January 2026   |
        And I change the "Date of death" of the animal
        When I submit tag "UK200000000001" and date of death "02/02/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000001 |
            | Date of death                | 2 February 2026  |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 200000 000001" is "Ready to send"
        And I continue from the "Report cattle deaths" page
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for an unregistered animal then change the Registration status from the summary page
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100002", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100002 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |
        And I change the "Animal registered on holding" of the animal
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000001 |
            | Date of death                | 1 January 2026   |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 200000 000001" is "Ready to send"
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for an unregistered animal then change the Ear tag from the summary page
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100002", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100002 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |
        And I change the "Animal ear tag number" of the animal
        And I submit valid animal details with "UK324537100007", "11/2/2025","01/1/2026", "Female", and "Montbeliarde (MO)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value    |
            | Animal registered on holding | No                |
            | Animal ear tag number        | UK 324537 100007  |
            | Date of birth                | 11 February 2025  |
            | Date of death                | 1 January 2026    |
            | Sex                          | Female            |
            | Breed                        | Montbeliarde (MO) |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 324537 100007" is "Ready to send"
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for an unregistered animal then change the Date of birth and Breed from the summary page
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100002", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100002 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |
        And I change the "Date of birth" of the animal
        And I submit valid animal details with "UK324537100002", "22/3/2025","01/1/2026", "Female", and "Montbeliarde (MO)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value    |
            | Animal registered on holding | No                |
            | Animal ear tag number        | UK 324537 100002  |
            | Date of birth                | 22 March 2025     |
            | Date of death                | 1 January 2026    |
            | Sex                          | Female            |
            | Breed                        | Montbeliarde (MO) |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 324537 100002" is "Ready to send"
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for an unregistered animal then change the Date of death from the summary page
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100002", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100002 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |
        And I change the "Date of death" of the animal
        And I submit valid animal details with "UK324537100002", "11/2/2025","09/5/2026", "Female", and "Montbeliarde (MO)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value    |
            | Animal registered on holding | No                |
            | Animal ear tag number        | UK 324537 100002  |
            | Date of birth                | 11 February 2025  |
            | Date of death                | 9 May 2026        |
            | Sex                          | Female            |
            | Breed                        | Montbeliarde (MO) |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 324537 100002" is "Ready to send"
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for an unregistered animal then change the Sex from the summary page
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100002", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100002 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |
        And I change the "Sex" of the animal
        And I submit valid animal details with "UK324537100002", "11/2/2025","01/1/2026", "Male", and "Montbeliarde (MO)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value    |
            | Animal registered on holding | No                |
            | Animal ear tag number        | UK 324537 100002  |
            | Date of birth                | 11 February 2025  |
            | Date of death                | 1 January 2026    |
            | Sex                          | Male              |
            | Breed                        | Montbeliarde (MO) |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 324537 100002" is "Ready to send"
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for an unregistered animal then change the Breed from the summary page
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100002", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100002 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |
        And I change the "Breed" of the animal
        And I submit valid animal details with "UK324537100002", "11/2/2025","01/1/2026", "Female", and "Montbeliarde (MO)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value    |
            | Animal registered on holding | No                |
            | Animal ear tag number        | UK 324537 100002  |
            | Date of birth                | 11 February 2025  |
            | Date of death                | 1 January 2026    |
            | Sex                          | Female            |
            | Breed                        | Montbeliarde (MO) |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 324537 100002" is "Ready to send"
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for a registered animal and add another registered animal
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000001 |
            | Date of death                | 1 January 2026   |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 200000 000001" is "Ready to send"
        And I submit "Yes" for add more animals for deaths
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000005" and date of death "01/01/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000005 |
            | Date of death                | 1 January 2026   |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 200000 000001" is "Ready to send"
        And I verify death tag number "UK 200000 000005" is "Ready to send"
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "2 cattle deaths reported"

    Scenario: Report a cattle death for a registered animal and add another unregistered animal
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000001 |
            | Date of death                | 1 January 2026   |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 200000 000001" is "Ready to send"
        And I submit "Yes" for add more animals for deaths
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100002", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100002 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 200000 000001" is "Ready to send"
        And I verify death tag number "UK 324537 100002" is "Ready to send"
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "2 cattle deaths reported"

    Scenario: Report a cattle death for an unregistered animal and add another unregistered animal
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100003", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100003 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 324537 100003" is "Ready to send"
        And I submit "Yes" for add more animals for deaths
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100002", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100002 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 324537 100003" is "Ready to send"
        And I verify death tag number "UK 324537 100002" is "Ready to send"
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "2 cattle deaths reported"

    Scenario: Report a cattle death for an unregistered animal and add another registered animal
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100003", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100003 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 324537 100003" is "Ready to send"
        And I submit "Yes" for add more animals for deaths
        When I select "Yes" to is the animal registered
        When I submit tag "UK 200000 000004" and date of death "01/01/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000004 |
            | Date of death                | 1 January 2026   |
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 324537 100003" is "Ready to send"
        And I verify death tag number "UK 200000 000004" is "Ready to send"
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "2 cattle deaths reported"

    Scenario: Go back from the registered animal details summary and verify entered details remain
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000005" and date of death "01/01/2026"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000005 |
            | Date of death                | 1 January 2026   |
        When I select Back from the Check animal details page
        And the previously entered registered animal details are still populated:
            | Animal ear tag number | UK200000000005 |
            | Date of death         | 1/1/2026       |
        And I continue from the "Animal details" page
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000005 |
            | Date of death                | 1 January 2026   |

    Scenario: Go back from the unregistered animal details summary and verify entered details remain
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100006", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100006 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |
        When I select Back from the Check animal details page
        And the previously entered unregistered animal details are still populated:
            | Animal registered on holding | No             |
            | Animal ear tag number        | UK324537100006 |
            | Date of birth                | 11/2/2025      |
            | Date of death                | 1/1/2026       |
            | Sex                          | Female         |
            | Breed                        | Limousin (LIM) |
        And I continue from the "Animal details" page
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100006 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Female           |
            | Breed                        | Limousin (LIM)   |

    Scenario: Report a cattle death for a registered animal with todays date as date of death
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "today"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000001 |
            | Date of death                | today            |
        And I continue from the "Check animal details" page
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario: Report a cattle death for an unregistered animal with todays date as date of birth and date of death
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100004", "today","today", "Male", and "Limousin (LIM)"
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100004 |
            | Date of birth                | today            |
            | Date of death                | today            |
            | Sex                          | Male             |
            | Breed                        | Limousin (LIM)   |
        And I continue from the "Check animal details" page
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle death reported"

    Scenario Outline: <registered> Animal details - Animal ear tag number - search using <case> '<searchTerm>' - matching tags are suggested
        When I select "<answer>" to is the animal registered
        When I search for "<searchTerm>" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field suggests "<suggestion>"
        And every suggestion in the "Animal ear tag number" field contains "<searchTerm>"

        Examples: Partial and full ear tags
            | registered   | answer | case          | searchTerm     | suggestion     |
            | Registered   | Yes    | last 3 digits | 004            | UK200000000004 |
            | Registered   | Yes    | herd mark     | 000004         | UK200000000004 |
            | Registered   | Yes    | full ear tag  | UK200000000004 | UK200000000004 |
            | Unregistered | No     | last 3 digits | 006            | UK324537100006 |
            | Unregistered | No     | herd mark     | 324537100006   | UK324537100006 |
            | Unregistered | No     | full ear tag  | UK324537100006 | UK324537100006 |

    Scenario Outline: Unregistered Animal details - Breed - search using <case> '<searchTerm>' - matching breeds are suggested
        When I select "No" to is the animal registered
        When I search for "<searchTerm>" in the "Breed" field
        Then the "Breed" field suggests "<suggestion>"
        And every suggestion in the "Breed" field contains "<searchTerm>"

        Examples: Partial breed names and breed codes
            | case            | searchTerm | suggestion     |
            | breed code      | LIM        | Limousin (LIM) |
            | first 3 letters | Lim        | Limousin (LIM) |
