@ui @frontoffice @dev @cattledeath @cattledeathnegative @holding-22-001-0001 @lock:death-22-001-0001 @localonly
Feature: Cattle - Report a Cattle Death - Most animals in one report

    # Runs on 22/001/0001, like the positive death feature, so both have the same @lock tag, which stops
    # their scenarios running at the same time. The @holding tag tells the hook which draft to clear.
    #
    # A report needs 50 animals, and 22/001/0001 has only 45 without the 50 unused ear tags lis-dev adds for
    # this: UK324537120001-050, in UnallocatedEarTag__Data in its .tools/compose/cattle-death.yml.
    # Local only (@localonly), as other environments don't have them.

    Background: Sign in to the MVP and start Report a cattle death
        Given I am authenticated as a front office user with a single CPH holding
        When I select Report a cattle death

    # A report holds up to 50 animals. Adding the 50th animal shows Yes still works at 49,
    # and Yes at 50 is refused. Slow: it adds 50 animals through the pages, a few minutes
    Scenario: Report cattle deaths - Yes with 50 animals added - error
        And I add 50 unregistered animal deaths, with ear tags from "UK324537120001"
        And I verify death tag number "UK 324537 120001" is "Ready to send"
        And I verify death tag number "UK 324537 120050" is "Ready to send"
        When I submit "Yes" for add more animals for deaths
        Then I should see the error "You can add up to 50 animals to one report. Select no to continue"
