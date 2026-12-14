@ui @frontoffice @dev @cattledeath @cattledeathnegative @holding-22-001-0001 @manual
Feature: Cattle - Report a Cattle Death - Most animals in one report

    # Runs on 22/001/0001, after the positive death feature on the same holding (the
    # chromium-cattle-death project). The @holding tag tells the hook which draft to clear.
    #
    # Skipped unless RUN_MANUAL_TESTS=true (@manual), as it needs a temporary lis-dev change.
    # 22/001/0001 has only 45 animals to report (35 living registered animals and 10 unused ear
    # tags), so a report can't reach 50. The change adds 50 unused ear tags, UK324537120001-050,
    # to the death BFF's list (UnallocatedEarTag__Data in lis-dev's .tools/compose/cattle-death.yml).
    # Assumes lis-dev is checked out next to this repo. From this repo's folder, in PowerShell:
    #   1. Add the ear tags (it saves the original as cattle-death.yml.bak):
    #        node bin/add-death-limit-ear-tags.js ..\lis-dev\.tools\compose\cattle-death.yml
    #   2. Recreate the death BFF so it picks them up (docker restart keeps the old settings):
    #        cd ..\lis-dev; docker compose up -d --no-deps lis-be4fe-cattle-death; cd ..\lis-journey-tests
    #   3. Run it:
    #        $env:ENVIRONMENT="local"; $env:RUN_MANUAL_TESTS="true"; npx bddgen; npx playwright test --project=chromium-cattle-death --grep "50 animals added"
    #   4. Undo the change, which mustn't be committed to lis-dev:
    #        Move-Item -Force ..\lis-dev\.tools\compose\cattle-death.yml.bak ..\lis-dev\.tools\compose\cattle-death.yml
    #        cd ..\lis-dev; docker compose up -d --no-deps lis-be4fe-cattle-death; cd ..\lis-journey-tests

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
