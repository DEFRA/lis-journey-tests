@ui @frontoffice @dev @cattledeath @cattledeathpositive @holding-22-001-0001 @lock:death-22-001-0001
Feature: Cattle - Report a Cattle Death - Positive scenarios

    # Runs on 22/001/0001, the single holding user's holding, as its scenarios need a herd with
    # several animals. The @holding tag tells the hook which draft to clear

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

    Scenario Outline: Registered animal - change the <row> from the summary page - the <field> field has focus
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        And I change the "<row>" of the animal
        Then the "<field>" field has focus

        Examples:
            | row                   | field                 |
            | Animal ear tag number | Animal ear tag number |
            | Date of death         | Date of death         |

    # Sex assumes the GOV.UK pattern of focusing the first radio: check against the page if it fails
    Scenario Outline: Unregistered animal - change the <row> from the summary page - the <field> field has focus
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100002", "11/2/2025","01/1/2026", "Female", and "Limousin (LIM)"
        And I change the "<row>" of the animal
        Then the "<field>" field has focus

        Examples:
            | row                   | field                 |
            | Animal ear tag number | Animal ear tag number |
            | Date of birth         | Date of birth         |
            | Date of death         | Date of death         |
            | Sex                   | Male                  |
            | Breed                 | Breed                 |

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

    Scenario Outline: Go back from the <registered> Animal details page and verify the registration answer remains
        When I select "<answer>" to is the animal registered
        And I select Back from the Animal details page
        Then the animal registered answer "<answer>" is still selected

        Examples:
            | registered   | answer |
            | Registered   | Yes    |
            | Unregistered | No     |

    Scenario: Now send your cattle death report - the declaration is shown
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        And I continue from the "Check animal details" page
        And I submit "No" for add more animals for deaths
        Then I should see the heading "Now send your cattle death report"
        And I should see the message "By sending this cattle death report you are confirming that, to the best of your knowledge, the details you are providing are correct."

    # There's no known way to reach an empty Report cattle deaths page (waiting on the BA),
    # so remove @fixme and fill in the "I am on an empty Report cattle deaths page" step when there is
    @fixme
    Scenario: Report cattle deaths - the empty page shows no deaths recorded
        Given I am on an empty Report cattle deaths page
        Then I should see the message "No deaths have been recorded."
        And the Report cattle deaths page shows the add more animals options

    # Assumes Back goes to Check animal details for the last animal added (waiting on the BA)
    Scenario: Go back from the Report cattle deaths page and verify the entered details remain
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        And I continue from the "Check animal details" page
        And I select Back from the Report cattle deaths page
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | Yes              |
            | Animal ear tag number        | UK 200000 000001 |
            | Date of death                | 1 January 2026   |

    # Duplicate submission protection isn't on the MVP yet, so remove @fixme when it is.
    # The button may only be disabled briefly before the next page loads, so this may need adjusting.
    # Checking that duplicates aren't sent to LIS is a backend check, so it isn't covered here
    @fixme
    Scenario: Now send your cattle death report - Accept and send is disabled once clicked
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        And I continue from the "Check animal details" page
        And I submit "No" for add more animals for deaths
        And I send my cattle death report
        Then the Accept and send button is disabled

    # Back returns to Report cattle deaths, where the death entered is still listed as ready to send
    Scenario: Go back from the Now send your cattle death report page and verify the death is still ready to send
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        And I continue from the "Check animal details" page
        And I submit "No" for add more animals for deaths
        And I select Back from the Now send your cattle death report page
        Then I verify death tag number "UK 200000 000001" is "Ready to send"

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

    # The ear tag lookups ignore spaces and letter case, like the cattle on holding search
    Scenario Outline: <registered> Animal details - Animal ear tag number - search ignores spaces and letter case - '<searchTerm>'
        When I select "<answer>" to is the animal registered
        When I search for "<searchTerm>" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field suggests "<suggestion>"
        And every suggestion in the "Animal ear tag number" field contains "<searchTerm>"

        Examples:
            | registered   | answer | searchTerm       | suggestion     |
            | Registered   | Yes    | UK200000 000004  | UK200000000004 |
            | Registered   | Yes    | UK 200000000004  | UK200000000004 |
            | Registered   | Yes    | uk 200000 000004 | UK200000000004 |
            | Registered   | Yes    | uk200000000004   | UK200000000004 |
            | Unregistered | No     | UK324537 100006  | UK324537100006 |
            | Unregistered | No     | UK 324537100006  | UK324537100006 |
            | Unregistered | No     | uk 324537 100006 | UK324537100006 |
            | Unregistered | No     | uk324537100006   | UK324537100006 |

    # The lookup has no cap on its suggestions: every living animal on the holding that matches is
    # listed. In lis-fake-service, 22/001/0001 has UK300000000001-026, less UK300000000001 (dead) and
    # UK300000000025 and UK300000000026 (moved off): 23 animals. The hook clears the draft first,
    # so none of them is already in the report
    Scenario: Registered Animal details - Animal ear tag number - every matching animal is suggested, with no cap on the list
        When I select "Yes" to is the animal registered
        When I search for "UK3000000000" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows 23 suggestions
        And the "Animal ear tag number" field suggests "UK300000000024"

    Scenario Outline: Unregistered Animal details - Breed - search using <case> '<searchTerm>' - matching breeds are suggested
        When I select "No" to is the animal registered
        When I search for "<searchTerm>" in the "Breed" field
        Then the "Breed" field suggests "<suggestion>"
        And every suggestion in the "Breed" field contains "<searchTerm>"

        Examples: Partial breed names and breed codes
            | case            | searchTerm | suggestion     |
            | breed code      | LIM        | Limousin (LIM) |
            | first 3 letters | Lim        | Limousin (LIM) |

    # Only living animals still on the holding are offered, so a death can't be reported for an animal
    # already recorded as dead or one that has left. In lis-fake-service, 22/001/0001 has UK300000000001
    # (died 1 Jan 2026) and UK300000000025 and UK300000000026 (moved off 1 Jun 2026)
    Scenario Outline: Registered Animal details - Animal ear tag number - an animal <case> is not suggested - '<earTag>'
        When I select "Yes" to is the animal registered
        When I search for "<earTag>" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows No results found

        Examples:
            | case                     | earTag         |
            | already recorded as dead | UK300000000001 |
            | moved off the holding    | UK300000000025 |
            | moved off the holding    | UK300000000026 |

    # An animal already in the death report is removed from the lookup, so its death can't be reported twice
    Scenario: Registered Animal details - Add another animal - an animal already added is not suggested
        When I select "Yes" to is the animal registered
        When I submit tag "UK200000000001" and date of death "01/01/2026"
        And I continue from the "Check animal details" page
        And I submit "Yes" for add more animals for deaths
        And I select "Yes" to is the animal registered
        When I search for "2000000000" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field does not suggest "UK200000000001"

    Scenario: Unregistered Animal details - Add another animal - an ear tag already added is not suggested
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100001", "11/2/2025","01/1/2026", "Male", and "Limousin (LIM)"
        And I continue from the "Check animal details" page
        And I submit "Yes" for add more animals for deaths
        And I select "No" to is the animal registered
        When I search for "3245371" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field does not suggest "UK324537100001"

    # A breed typed without picking a suggestion is matched when the form is submitted.
    # The other fields are left empty so the page stays on Animal details, where the breed can be checked.
    # Assumes the matched breed is shown in the field, as it is for births: update this if it isn't
    Scenario Outline: Unregistered Animal details - Breed - typed '<typed>' but no suggestion picked - <breed> is selected
        When I select "No" to is the animal registered
        And I search for "<typed>" in the "Breed" field
        And I continue from the "Animal details" page
        Then the "Breed" field has the value "<breed>"

        Examples:
            | typed    | breed          |
            | Limousin | Limousin (LIM) |
            | lim      | Limousin (LIM) |

    Scenario: Report cattle deaths - Selecting an unregistered animal's ear tag opens its details
        When I select "No" to is the animal registered
        And I submit valid animal details with "UK324537100001", "11/2/2025","01/1/2026", "Male", and "Limousin (LIM)"
        And I continue from the "Check animal details" page
        And I verify death tag number "UK 324537 100001" is "Ready to send"
        And I click on the "UK 324537 100001" ear tag link
        Then I verify the Check animal details summary page has:
            | Field                        | Expected value   |
            | Animal registered on holding | No               |
            | Animal ear tag number        | UK 324537 100001 |
            | Date of birth                | 11 February 2025 |
            | Date of death                | 1 January 2026   |
            | Sex                          | Male             |
            | Breed                        | Limousin (LIM)   |

    # "00001" is in animals from two herds on the holding: they're listed one herd after the other
    Scenario: Registered Animal details - Animal ear tag number - suggestions are listed in ear tag order
        When I select "Yes" to is the animal registered
        When I search for "00001" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field suggests, in this order:
            | UK200000000001 |
            | UK200000000010 |
            | UK200000000011 |
            | UK200000000012 |
            | UK300000000010 |
            | UK300000000011 |
            | UK300000000012 |
            | UK300000000013 |
            | UK300000000014 |
            | UK300000000015 |
            | UK300000000016 |
            | UK300000000017 |
            | UK300000000018 |
            | UK300000000019 |

    Scenario: Unregistered Animal details - Animal ear tag number - suggestions are listed in ear tag order
        When I select "No" to is the animal registered
        When I search for "32453710" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field suggests, in this order:
            | UK324537100001 |
            | UK324537100002 |
            | UK324537100003 |
            | UK324537100004 |
            | UK324537100005 |
            | UK324537100006 |
            | UK324537100007 |
            | UK324537100008 |
            | UK324537100009 |
            | UK324537100010 |

    # In lis-fake-service, UK300000000004 was born on 1 June 2026
    Scenario Outline: Registered Animal details - Date of death - <case> is accepted
        When I select "Yes" to is the animal registered
        When I submit tag "<earTag>" and date of death "<dod>"
        Then I verify the Check animal details summary page has:
            | Field         | Expected value |
            | Date of death | <shown>        |

        Examples:
            | case                      | earTag         | dod        | shown            |
            | 29 February               | UK200000000002 | 29/02/2024 | 29 February 2024 |
            | the day the calf was born | UK300000000004 | 01/06/2026 | 1 June 2026      |
