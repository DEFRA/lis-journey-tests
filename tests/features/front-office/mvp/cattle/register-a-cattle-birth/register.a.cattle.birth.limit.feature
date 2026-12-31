@ui @frontoffice @dev @cattlebirth @cattlebirthnegative @holding-22-007-0007 @lock:birth-22-007-0007
Feature: Cattle - Register a Cattle Birth - Most calves in one registration

    # Runs on 22/007/0007, one of the multiple holdings user's holdings, so it has its own draft
    # and runs alongside the other birth features. The @holding tag tells the hook which draft
    # to clear: keep it the same as the holding opened in the Background.
    # The holding's only cow, UK200000000018, is the dam of every calf.
    # The calves take ear tags from this feature's block, UK324792100001-099, seeded on
    # 22/007/0007 by bin/seed-local-eartags.sql. The highest used is UK324792100050

    Background: Sign in to the MVP and start Register a cattle birth
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/007/0007" CPH number link
        And I select Register a cattle birth

    # A registration holds up to 50 calves. Adding the 50th calf shows Yes still works at 49,
    # and Yes at 50 is refused. Slow: it adds 50 calves through the pages, a few minutes
    @LREG-787
    Scenario: Register new cattle births - Yes with 50 calves added - error
        And I add 50 calves born to genetic dam "UK200000000018", with ear tags from "UK324792100001"
        And I verify birth tag number "UK 324792 100001" is "Ready to send"
        And I verify birth tag number "UK 324792 100050" is "Ready to send"
        When I submit "Yes" for add more animals for births
        Then I should see the error "You can add up to 50 animals to one registration. Select no to continue"
