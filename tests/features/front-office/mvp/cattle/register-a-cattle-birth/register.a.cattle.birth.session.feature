@ui @frontoffice @dev @cattlebirth @cattlebirthnegative @holding-22-002-0002 @lock:birth-22-002-0002 @localonly @frontoffice-port-3115 @timeout:180000
Feature: Cattle - Register a Cattle Birth - The session ends

    # A keeper's session ends 4 hours after they sign in, however busy they are. These run against another
    # front office in lis-dev, http://localhost:3115 (the @frontoffice-port tag), whose sessions last one
    # minute. It is in lis-dev's journey-tests compose profile, so start lis-dev with:
    # docker compose --profile journey-tests up -d
    #
    # Runs on 22/002/0002, one of the multiple holdings user's holdings. Its only cow, UK200000000013, is the
    # dam. The calf takes its ear tag from UK324787100001-099, seeded by bin/seed-local-eartags.sql.
    # Nothing is sent, as other tests count this holding's cattle.

    Background: Sign in to the front office whose sessions last a minute
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/002/0002" CPH number link

    # The fake login signs the keeper straight back in, so they aren't asked for anything
    Scenario: Register a cattle birth - the session ends before a link is selected - signed back in on the page asked for
        When my one minute session has ended
        And I select Register a cattle birth
        Then I should see the heading "Calf details"

    Scenario: Register a cattle birth - the session ends with a calf saved - the calf is still there after refreshing
        And I select Register a cattle birth
        And I submit valid calf details with "UK324787100001", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000013"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I verify birth tag number "UK 324787 100001" is "Ready to send"
        When my one minute session has ended
        And I refresh the page
        Then I verify birth tag number "UK 324787 100001" is "Ready to send"

    # Bug, to be raised with the devs: Continue does nothing once the session has ended, with no message. The
    # form is redirected to the login site, which the page's content security policy blocks (form-action
    # 'self'). Remove @fixme when it's fixed. This assumes the keeper is signed back in and carries on, so
    # update the last step if the fix does something else
    @fixme
    Scenario: Register a cattle birth - the session ends before Continue is selected - the keeper can carry on
        And I select Register a cattle birth
        And I submit valid calf details with "UK324787100002", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000013"
        And I add no sire details
        And I continue from the "Check calf details" page
        When my one minute session has ended
        And I submit "No" for add more animals for births
        Then I should see the heading "Now send your cattle birth registration"
