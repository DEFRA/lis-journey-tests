@ui @frontoffice @dev @cattlebirth @cattlebirthpositive @sendsbirths @holding-22-003-0003 @lock:birth-22-003-0003 @localonly
Feature: Cattle - Register a Cattle Birth - Sending the registration

    # The front office confirms every registration straight away, whatever happens to it next. The Cattle
    # API then stores the bundle from its queue a moment later. The front office doesn't show what was
    # stored, so these scenarios check it in the Cattle API.
    # Since lis-api-cattle 0.64.0 a stored bundle stays "submitted": CTS is a black box whose answer
    # changes no status and isn't returned (dev, 22 Dec 2026), so nothing here checks CTS. Only LIS's own
    # checks show: a calf whose ear tag is already taken is "error" (CTWS192), and a bundle where every
    # calf is turned down is "error".
    #
    # Runs on 22/003/0003, one of the multiple holdings user's holdings. It is the only front
    # office feature that sends births, because every stored birth is added to the holding's cattle, which other tests
    # count. A hook deletes the holding's stored births and makes its ear tags new again before each
    # scenario (cattle.birth.sending.steps.ts), so they can be run again.
    # The holding has two cows: UK200000000014 is the dam, and UK200000000021 is the surrogate dam.
    # Each scenario has its own calf ear tags from this feature's block, UK324788100001-099, seeded by
    # bin/seed-local-eartags.sql. Give a new scenario the next unused tag in the block (the highest used
    # is UK324788100014)
    #
    # Local only (@localonly): the bundles are read straight from lis-dev's Cattle API.

    Background: Sign in to the MVP and start Register a cattle birth
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/003/0003" CPH number link
        And I select Register a cattle birth

    # LREG-1027: the confirmation page, and its button back to the holding's Cattle page
    @LREG-789 @LREG-1027
    Scenario: Register a cattle birth - one calf - sent and stored
        And I submit valid calf details with "UK324788100001", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        And I should see the message "You will receive a confirmation email."
        And I should see the heading "What happens next"
        And I should see the message "New registrations may take up to 24 hours to appear in your cattle on holding list. You will receive a notification if your registrations are successful or we need further information."
        And the "Return to the homepage" button goes to "/holdings/22/003/0003/cattle"
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "submitted"
        And animal "UK324788100001" in the bundle has status "submitted" with no errors
        When I click the "Return to the homepage" button
        Then the web address is "/holdings/22/003/0003/cattle"

    # LREG-1027: more than one calf is worded "cattle births"
    @LREG-789 @LREG-1027
    Scenario: Register a cattle birth - two calves - both sent together and stored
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
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "submitted"
        And animal "UK324788100002" in the bundle has status "submitted" with no errors
        And animal "UK324788100003" in the bundle has status "submitted" with no errors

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
        When the Cattle API has stored the bundle for holding "22/003/0003"
        And I open "/holdings/22/003/0003" on the front office, which responds with status 200
        And I select Register a cattle birth
        And I search for "32478810000" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field suggests "UK324788100005"
        And the "Animal ear tag number" field does not suggest "UK324788100004"

    # UK200000000013 is in the holding's ear tag stock, but a live animal on 22/002/0002 already has it.
    # It is the only calf, so the whole bundle is turned down
    @LREG-781 @LREG-789
    Scenario: Register a cattle birth - a calf given an ear tag a live animal already has - sent, then rejected
        And I submit valid calf details with "UK200000000013", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "error"
        And animal "UK200000000013" in the bundle has status "error" with error code "CTWS192"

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
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "submitted"
        When I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "error"
        And animal "UK324788100005" in the bundle has status "error" with error code "CTWS192"

    # One bad calf doesn't stop the others being registered: the bundle stays "submitted"
    @LREG-781 @LREG-789
    Scenario: Register a cattle birth - two calves, one with an ear tag a live animal already has - only that one is rejected
        And I submit valid calf details with "UK324788100006", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "Yes" for add more animals for births
        And I submit valid calf details with "UK200000000013", "27 days ago", "Male", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "2 cattle births registered"
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "submitted"
        And animal "UK324788100006" in the bundle has status "submitted" with no errors
        And animal "UK200000000013" in the bundle has status "error" with error code "CTWS192"

    # UK200000000001 is a bull on 22/001/0001. The sire doesn't have to be on the same holding
    @LREG-784 @LREG-789
    Scenario: Register a cattle birth - a bull on another holding given as the sire - sent and stored
        And I submit valid calf details with "UK324788100008", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000014"
        And I submit the sire ear tag number as "UK200000000001"
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the birth registration is sent, with the confirmation "1 calf birth registered"
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "submitted"
        And animal "UK324788100008" in the bundle has status "submitted" with no errors

    @LREG-783 @LREG-789
    Scenario: Register a cattle birth - a calf born to a surrogate dam - sent and stored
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
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "submitted"
        And animal "UK324788100012" in the bundle has status "submitted" with no errors

    @LREG-783 @LREG-789
    Scenario: Register a cattle birth - one calf from a genetic dam and one from a surrogate dam - both stored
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
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "submitted"
        And animal "UK324788100013" in the bundle has status "submitted" with no errors
        And animal "UK324788100014" in the bundle has status "submitted" with no errors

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
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "submitted"
        And ear tag "UK324788100009" has been sent once for holding "22/003/0003"

    # LREG-1027: Back goes to the Accept and send page, which shows the confirmation again for a
    # registration already sent
    @LREG-789 @LREG-1027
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
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "submitted"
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
        When the Cattle API has stored the bundle for holding "22/003/0003"
        Then the bundle status is "submitted"
        And ear tag "UK324788100011" has been sent once for holding "22/003/0003"

    # LREG-1027: the confirmation page only confirms a registration that has been sent. For any other
    # it goes to the holding's Cattle on holding list instead.
    # Bug (23 Dec 2026): these fail. The register app redirects to /holdings/{cph}/cattle/animals, which
    # since LREG-1016 is back office only, so the front office shows Page not found. The front office
    # list is at /holdings/{cph}/cattle. Only the page is checked, so the tests pass whichever way it's fixed
    @LREG-1027
    Scenario: Register a cattle birth - the confirmation page opened for a draft not yet sent - goes to Cattle on holding
        When I open the confirmation page of my draft registration
        Then I should see the heading "Cattle on holding"

    @LREG-1027
    Scenario: Register a cattle birth - the confirmation page opened for a registration that doesn't exist - goes to Cattle on holding
        When I open "/holdings/22/003/0003/cattle/register/ZZZ-ZZZ-ZZZ/confirmation" on the front office, which responds with status 200
        Then I should see the heading "Cattle on holding"
