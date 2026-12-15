@ui @frontoffice @dev @cattlebirth @cattlebirthpositive @sendsbirths @holding-22-003-0003 @localonly
Feature: Cattle - Register a Cattle Birth - Sending the registration

    # The front office confirms every registration straight away, whatever happens to it next. The Cattle
    # API then sends it to CTS, which accepts or rejects each calf a few seconds later. The front office
    # doesn't show that result yet, so these scenarios check it in the Cattle API.
    #
    # Runs on 22/003/0003, one of the multiple holdings user's holdings. It is the only front
    # office feature that sends births, because a birth that CTS rejects is added to the holding's cattle, which other tests
    # count. A hook deletes the holding's stored births and makes its ear tags new again before each
    # scenario (cattle.birth.sending.steps.ts), so they can be run again.
    # The holding has two cows: UK200000000014 is the dam, and UK200000000021 is there for births from a
    # surrogate dam, which need both (lis-fake-service 0.38.0 or later).
    # Each scenario has its own calf ear tags from this feature's block, UK324788100001-099, seeded by
    # bin/seed-local-eartags.sql. Give a new scenario the next unused tag in the block (the highest used
    # is UK324788100014)
    #
    # Local only (@localonly): CTS is lis-dev's fake one, which accepts a fixed list of ear tags.

    Background: Sign in to the MVP and start Register a cattle birth
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/003/0003" CPH number link
        And I select Register a cattle birth

    @LREG-789
    Scenario: Register a cattle birth - one calf - sent, and accepted by CTS
        And I submit valid calf details with "UK324788100001", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        And I should see the message "You will receive a confirmation email."
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete"
        And animal "UK324788100001" in the bundle has status "complete" with no errors

    @LREG-789
    Scenario: Register a cattle birth - two calves - both sent together, and accepted by CTS
        And I submit valid calf details with "UK324788100002", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "Yes" for add more animals for births
        And I submit valid calf details with "UK324788100003", "27 days ago", "Male", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "2 cattle births registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete"
        And animal "UK324788100002" in the bundle has status "complete" with no errors
        And animal "UK324788100003" in the bundle has status "complete" with no errors

    # Once sent, the registration is closed and its ear tag is used up
    @LREG-781 @LREG-789
    Scenario: Register a cattle birth - after sending - a new registration starts, without the ear tag just used
        And I submit valid calf details with "UK324788100004", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        And I open "/holdings/22/003/0003" on the front office, which responds with status 200
        And I select Register a cattle birth
        And I search for "32478810000" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field suggests "UK324788100005"
        And the "Animal ear tag number" field does not suggest "UK324788100004"

    # UK324788190001 is in the holding's ear tag stock but not on the fake CTS's list, and a live animal
    # on 22/002/0002 already has UK200000000013
    @LREG-781 @LREG-789
    Scenario Outline: Register a cattle birth - a calf given an ear tag that <case> - sent, then rejected by CTS
        And I submit valid calf details with "<earTag>", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete_with_errors"
        And animal "<earTag>" in the bundle has status "error" with error code "<errorCode>"

        Examples:
            | case                    | earTag         | errorCode |
            | CTS never issued        | UK324788190001 | CTWS111   |
            | a live animal has       | UK200000000013 | CTWS192   |

    # The calf keeps its ear tag in the draft, and the list still shows it Ready to send, so the clash is
    # only found after sending
    @LREG-781 @LREG-789
    Scenario: Register a cattle birth - a calf whose ear tag is registered elsewhere before sending - sent, then rejected
        And I submit valid calf details with "UK324788100005", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I verify birth tag number "UK 324788 100005" is "Ready to send"
        When I send a registration bundle to the Cattle API with:
            """
            {
              "clientReference": "{clientReference}",
              "holding": { "cph": "22/003/0003" },
              "submittedBy": "lis-journey-tests",
              "animals": [
                {
                  "earTag": "UK324788100005",
                  "dateOfBirth": "2026-11-01",
                  "sex": "Female",
                  "breed": "CH",
                  "dam": { "type": "genetic", "geneticDamEarTag": "UK200000000014", "surrogateDamEarTag": "" }
                }
              ]
            }
            """
        Then the Cattle API accepts the registration bundle
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete"
        When I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete_with_errors"
        And animal "UK324788100005" in the bundle has status "error" with error code "CTWS192"

    # One bad calf doesn't stop the others being registered
    @LREG-781 @LREG-789
    Scenario: Register a cattle birth - two calves, one with an ear tag CTS never issued - only that one is rejected
        And I submit valid calf details with "UK324788100006", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "Yes" for add more animals for births
        And I submit valid calf details with "UK324788190001", "27 days ago", "Male", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "2 cattle births registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete_with_errors"
        And animal "UK324788100006" in the bundle has status "complete" with no errors
        And animal "UK324788190001" in the bundle has status "error" with error code "CTWS111"

    # UK200000000008 is a cow on 22/001/0001. The sire details page doesn't check the sire's sex
    @LREG-784 @LREG-789
    Scenario: Register a cattle birth - a cow's ear tag given as the sire - sent, then rejected by CTS
        And I submit valid calf details with "UK324788100007", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I submit the sire ear tag number as "UK200000000008"
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete_with_errors"
        And animal "UK324788100007" in the bundle has status "error" with error code "CTWS196"

    # UK200000000001 is a bull on 22/001/0001. The sire doesn't have to be on the same holding
    @LREG-784 @LREG-789
    Scenario: Register a cattle birth - a bull on another holding given as the sire - sent, and accepted by CTS
        And I submit valid calf details with "UK324788100008", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I submit the sire ear tag number as "UK200000000001"
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete"
        And animal "UK324788100008" in the bundle has status "complete" with no errors

    # The fake CTS needs the genetic dam to be on the holding too, so this uses both of the holding's cows
    @LREG-783 @LREG-789
    Scenario: Register a cattle birth - a calf born to a surrogate dam - sent, and accepted by CTS
        And I submit valid calf details with "UK324788100012", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via surrogate dam"
        And I add a genetic dam ear tag number as "UK200000000014" and a surrogate dam ear tag number as "UK200000000021"
        And I add no sire details
        Then I verify the Check calf details summary page has:
            | Field                        | Expected value   |
            | Dam type                     | Surrogate        |
            | Genetic dam ear tag number   | UK 200000 000014 |
            | Surrogate dam ear tag number | UK 200000 000021 |
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete"
        And animal "UK324788100012" in the bundle has status "complete" with no errors

    @LREG-783 @LREG-789
    Scenario: Register a cattle birth - one calf from a genetic dam and one from a surrogate dam - both accepted by CTS
        And I submit valid calf details with "UK324788100013", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "Yes" for add more animals for births
        And I submit valid calf details with "UK324788100014", "27 days ago", "Male", and "Charolais (CH)"
        And I submit the dam details as "Calf born via surrogate dam"
        And I add a genetic dam ear tag number as "UK200000000014" and a surrogate dam ear tag number as "UK200000000021"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "2 cattle births registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete"
        And animal "UK324788100013" in the bundle has status "complete" with no errors
        And animal "UK324788100014" in the bundle has status "complete" with no errors

    # However a keeper tries to send the same registration twice, the birth is only registered once
    @LREG-789
    Scenario: Register a cattle birth - Accept and send double-clicked - the birth is only sent once
        And I submit valid calf details with "UK324788100009", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I double-click Accept and send on my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete"
        And ear tag "UK324788100009" has been sent once for holding "22/003/0003"

    @LREG-789
    Scenario: Register a cattle birth - Back after sending - still on the confirmation, and the birth is only sent once
        And I submit valid calf details with "UK324788100010", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When I go back in the browser
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete"
        And ear tag "UK324788100010" has been sent once for holding "22/003/0003"

    @LREG-789
    Scenario: Register a cattle birth - the same registration sent from two tabs - the birth is only sent once
        And I submit valid calf details with "UK324788100011", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send the same cattle birth report from a second tab
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has finished processing the bundle for holding "22/003/0003"
        Then the bundle status is "complete"
        And ear tag "UK324788100011" has been sent once for holding "22/003/0003"
