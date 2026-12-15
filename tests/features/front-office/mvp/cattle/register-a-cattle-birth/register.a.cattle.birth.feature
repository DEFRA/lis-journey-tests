@ui @frontoffice @dev @cattlebirth @cattlebirthpositive @holding-22-001-0001
Feature: Cattle - Register a Cattle Birth - Positive scenarios

    # Runs on 22/001/0001, the single holding user's holding, as its scenarios need a herd with
    # several cows to choose from. The @holding tag tells the hook which draft to clear.
    # Each scenario, and each Examples row, has its own calf ear tags from this feature's block,
    # UK324537110001-099, seeded on 22/001/0001 by bin/seed-local-eartags.sql.
    # Give a new scenario the next unused tag in the block (the highest used is UK324537110093)

    Background: Sign in to the MVP and start Register a cattle birth
        Given I am authenticated as a front office user with a single CPH holding
        And I select Register a cattle birth

    @LREG-781 @LREG-782 @LREG-783 @LREG-785 @LREG-787
    Scenario: Register a cattle birth via genetic dam with sire details
        And I submit valid calf details with "UK324537110001", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value           |
            | Animal ear tag number      | UK 324537 110001         |
            | Date of birth              | 27 days ago              |
            | Sex                        | Female                   |
            | Breed                      | Baltata Romaneasca (BRO) |
            | Dam type                   | Genetic                  |
            | Genetic dam ear tag number | UK 200000 000007         |
            | Sire ear tag number        | UK 200000 000008         |
            | Sire name                  | Sire Name                |
        And I continue from the "Check calf details" page
        And I verify birth tag number "UK 324537 110001" is "Ready to send"
        And I click on the "UK 324537 110001" ear tag link
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value           |
            | Animal ear tag number      | UK 324537 110001         |
            | Date of birth              | 27 days ago              |
            | Sex                        | Female                   |
            | Breed                      | Baltata Romaneasca (BRO) |
            | Dam type                   | Genetic                  |
            | Genetic dam ear tag number | UK 200000 000007         |
            | Sire ear tag number        | UK 200000 000008         |
            | Sire name                  | Sire Name                |
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    Scenario: Register a cattle birth via genetic dam then change the Animal ear tag number of the calf from the summary page
        And I submit valid calf details with "UK324537110002", "27 days ago", "Male", and "Danish Red (DR)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110002 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Male             |
            | Breed                      | Danish Red (DR)  |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name        |
        And I change the "Animal ear tag number" of the calf
        And I submit valid calf details with "UK324537110003", "27 days ago", "Male", and "Danish Red (DR)"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110003 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Male             |
            | Breed                      | Danish Red (DR)  |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name        |
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    Scenario: Register a cattle birth via genetic dam then change the Date of birth of the calf from the summary page
        And I submit valid calf details with "UK324537110004", "27 days ago", "Male", and "Danish Red (DR)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110004 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Male             |
            | Breed                      | Danish Red (DR)  |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name        |
        And I change the "Date of birth" of the calf
        And I submit valid calf details with "UK324537110005", "20 days ago", "Male", and "Danish Red (DR)"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110005 |
            | Date of birth              | 20 days ago      |
            | Sex                        | Male             |
            | Breed                      | Danish Red (DR)  |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name        |
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    Scenario: Register a cattle birth via genetic dam then change the Sex of the calf from the summary page
        And I submit valid calf details with "UK324537110006", "27 days ago", "Male", and "Danish Red (DR)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110006 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Male             |
            | Breed                      | Danish Red (DR)  |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name        |
        And I change the "Sex" of the calf
        And I submit valid calf details with "UK324537110007", "27 days ago", "Female", and "Danish Red (DR)"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110007 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Female           |
            | Breed                      | Danish Red (DR)  |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name        |
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    Scenario: Register a cattle birth via genetic dam then change the Breed of the calf from the summary page
        And I submit valid calf details with "UK324537110008", "27 days ago", "Male", and "Danish Red (DR)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110008 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Male             |
            | Breed                      | Danish Red (DR)  |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name        |
        And I change the "Breed" of the calf
        And I submit valid calf details with "UK324537110009", "27 days ago", "Male", and "Yak (YK)"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110009 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Male             |
            | Breed                      | Yak (YK)         |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name        |
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-783 @LREG-784 @LREG-785
    Scenario: Register a cattle birth via genetic dam then change the Dam type from the summary page
        And I submit valid calf details with "UK324537110010", "27 days ago", "Male", and "Estonian Red (ER)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value    |
            | Animal ear tag number      | UK 324537 110010  |
            | Date of birth              | 27 days ago       |
            | Sex                        | Male              |
            | Breed                      | Estonian Red (ER) |
            | Dam type                   | Genetic           |
            | Genetic dam ear tag number | UK 200000 000007  |
            | Sire ear tag number        | UK 200000 000008  |
            | Sire name                  | Sire Name         |
        And I change the "Dam type" of the calf
        And I submit the dam details as "Calf born via surrogate dam"
        And I add a genetic dam ear tag number as "UK200000000007" and a surrogate dam ear tag number as "UK300000000023"
        Then I verify the Check calf details summary page has:
            | Field                        | Expected value    |
            | Animal ear tag number        | UK 324537 110010  |
            | Date of birth                | 27 days ago       |
            | Sex                          | Male              |
            | Breed                        | Estonian Red (ER) |
            | Dam type                     | Surrogate         |
            | Genetic dam ear tag number   | UK 200000 000007  |
            | Surrogate dam ear tag number | UK 300000 000023  |
            | Sire ear tag number          | UK 200000 000008  |
            | Sire name                    | Sire Name         |
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    Scenario: Register a cattle birth via genetic dam then change the Genetic dam ear tag number from the summary page
        And I submit valid calf details with "UK324537110011", "27 days ago", "Male", and "Estonian Red (ER)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value    |
            | Animal ear tag number      | UK 324537 110011  |
            | Date of birth              | 27 days ago       |
            | Sex                        | Male              |
            | Breed                      | Estonian Red (ER) |
            | Dam type                   | Genetic           |
            | Genetic dam ear tag number | UK 200000 000007  |
            | Sire ear tag number        | UK 200000 000008  |
            | Sire name                  | Sire Name         |
        And I change the "Genetic dam ear tag number" of the calf
        And I add the ear tag of the dam as "UK200000000007"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value    |
            | Animal ear tag number      | UK 324537 110011  |
            | Date of birth              | 27 days ago       |
            | Sex                        | Male              |
            | Breed                      | Estonian Red (ER) |
            | Dam type                   | Genetic           |
            | Genetic dam ear tag number | UK 200000 000007  |
            | Sire ear tag number        | UK 200000 000008  |
            | Sire name                  | Sire Name         |
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    Scenario: Register a cattle birth via genetic dam then change the Sire Ear tag from the summary page
        And I submit valid calf details with "UK324537110012", "27 days ago", "Female", and "Flekvieh (FKV)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110012 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Female           |
            | Breed                      | Flekvieh (FKV)   |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name        |
        And I change the "Sire ear tag number" of the calf
        And I submit the sire ear tag number as "UK123456501105"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110012 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Female           |
            | Breed                      | Flekvieh (FKV)   |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 123456 501105 |
            | Sire name                  | Sire Name        |
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    Scenario: Register a cattle birth via genetic dam then change the Sire Name from the summary page
        And I submit valid calf details with "UK324537110013", "27 days ago", "Female", and "Flekvieh (FKV)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110013 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Female           |
            | Breed                      | Flekvieh (FKV)   |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name        |
        And I change the "Sire name" of the calf
        And I submit the sire name as "Sire Name 2"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110013 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Female           |
            | Breed                      | Flekvieh (FKV)   |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name 2      |
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    # Also the twins case: both calves have the same dam and date of birth, and a calf born the
    # same day as another of hers isn't counted against the 240-day calving rule
    @LREG-781 @LREG-782 @LREG-783 @LREG-785 @LREG-787
    Scenario: Register a cattle birth via genetic dam with sire details and add another animal
        And I submit valid calf details with "UK324537110014", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value           |
            | Animal ear tag number      | UK 324537 110014         |
            | Date of birth              | 27 days ago              |
            | Sex                        | Female                   |
            | Breed                      | Baltata Romaneasca (BRO) |
            | Dam type                   | Genetic                  |
            | Genetic dam ear tag number | UK 200000 000007         |
            | Sire ear tag number        | UK 200000 000008         |
            | Sire name                  | Sire Name                |
        And I continue from the "Check calf details" page
        And I verify birth tag number "UK 324537 110014" is "Ready to send"
        And I submit "Yes" for add more animals for births
        And I submit valid calf details with "UK324537110015", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name2"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110015 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Female           |
            | Breed                      | Charolais (CH)   |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | UK 200000 000008 |
            | Sire name                  | Sire Name2       |
        And I continue from the "Check calf details" page
        And I verify birth tag number "UK 324537 110015" is "Ready to send"
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "2 cattle births registered"

    # Back on the tracker goes to the last calf added, and the calves already added are kept
    @LREG-787
    Scenario: Register new cattle births - Go back from the progress tracker - the calves added are kept
        And I submit valid calf details with "UK324537110016", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "Yes" for add more animals for births
        And I submit valid calf details with "UK324537110017", "27 days ago", "Male", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add no sire details
        And I continue from the "Check calf details" page
        When I select Back from the Register new cattle births page
        Then I verify the Check calf details summary page has:
            | Field                 | Expected value   |
            | Animal ear tag number | UK 324537 110017 |
        And I continue from the "Check calf details" page
        And I verify birth tag number "UK 324537 110016" is "Ready to send"
        And I verify birth tag number "UK 324537 110017" is "Ready to send"

    # Real registrations mix finished and unfinished calves. Calf 2 stops after Calf details,
    # between two finished calves, so the list shows each calf's own status
    @LREG-787
    Scenario: Register new cattle births - Ready and incomplete calves in one registration - each calf shows its own status
        And I submit valid calf details with "UK324537110089", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "Yes" for add more animals for births
        And I submit valid calf details with "UK324537110090", "27 days ago", "Male", and "Charolais (CH)"
        And I select Back from the Dam type page
        And I select Back from the Calf details page
        And I submit "Yes" for add more animals for births
        And I submit valid calf details with "UK324537110091", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add no sire details
        And I continue from the "Check calf details" page
        Then I verify birth tag number "UK 324537 110089" is "Ready to send"
        And I verify birth tag number "UK 324537 110090" is "Incomplete"
        And I verify birth tag number "UK 324537 110091" is "Ready to send"

    # Selecting an incomplete calf goes on to its first page left to answer (Dam details here).
    # Once it is finished, every calf is ready and the registration can go on to be sent
    @LREG-787
    Scenario: Register new cattle births - Finishing an incomplete calf from the list - it is ready to send
        And I submit valid calf details with "UK324537110092", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "Yes" for add more animals for births
        And I submit valid calf details with "UK324537110093", "27 days ago", "Male", and "Charolais (CH)"
        And I select Back from the Dam type page
        And I select Back from the Calf details page
        And I verify birth tag number "UK 324537 110093" is "Incomplete"
        When I click on the "UK 324537 110093" ear tag link
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add no sire details
        And I continue from the "Check calf details" page
        Then I verify birth tag number "UK 324537 110092" is "Ready to send"
        And I verify birth tag number "UK 324537 110093" is "Ready to send"
        When I submit "No" for add more animals for births
        Then I should see the heading "Now send your cattle birth registration"

    # Cancel draft button not functional
    @fixme
    Scenario: Register a cattle birth - Cancel a draft registration and return to Register new cattle births
        And I select Cancel on Draft registrations
        And I confirm the cancellation
        Then I am returned to Register new cattle births page

    # Cancel draft button not functional
    @fixme
    Scenario: Register a cattle birth - Go back from cancelling a draft registration
        And I select Cancel on Draft registrations
        And I select Go back on the cancellation confirmation page
        Then I am returned to Register cattle births page

    # Draft registrations aren't on the MVP yet: remove @fixme when they are
    @fixme
    Scenario: Register a cattle birth - Continuing a draft registration shows the status of each calf
        And I select Continue on Draft registrations
        Then I verify birth tag number "UK 312545 670001" is in "Ready to send" status
        Then I verify birth tag number "UK 312545 670002" is in "Incomplete" status

    # Opening a registration from the history isn't working on the MVP yet: remove @fixme when it is
    @fixme
    Scenario: Register a cattle birth - Opening a Pending validation registration from history shows its submission details and animals
        And I verify reference number "7KWM-3HTP" is "Pending validation"
        And I click on reference number "7KWM-3HTP" from the history registrations
        Then I verify the submission details page has:
            | Field            | Expected value            |
            | Reference number | 7KWM-3HTP                 |
            | Submission date  | 22 Sep 2026               |
            | Total animals    | 4                         |
            | Type             | Cattle birth registration |
            | Status           | Pending validation        |
        Then I verify the Animals registered table has:
            | Ear tag number   | Date of birth | Date on holding | Sex    | Breed |
            | UK 123456 301550 | 2 Sep 2026    | 2 Sep 2026      | Male   | HER   |
            | UK 324537 110018 | 2 Sep 2026    | 2 Sep 2026      | Female | HER   |
            | UK 123456 301552 | 5 Sep 2026    | 5 Sep 2026      | Male   | HER   |
            | UK 123456 301553 | 5 Sep 2026    | 5 Sep 2026      | Female | HER   |

    # Opening a registration from the history isn't working on the MVP yet: remove @fixme when it is
    @fixme
    Scenario: Register a cattle birth - Opening an Approved registration from history shows its submission details and animal errors
        And I verify reference number "M6QA-2JVE" is "Approved"
        And I click on reference number "M6QA-2JVE" from the history registrations
        Then I verify the submission details page has:
            | Field              | Expected value            |
            | Reference number   | M6QA-2JVE                 |
            | Submission date    | 14 Aug 2026               |
            | Total animals      | 3                         |
            | Type               | Cattle birth registration |
            | Status             | Approved                  |
            | Outstanding errors | 1                         |
        Then I verify the Animals registered table has:
            | Ear tag number   | Date of birth | Date on holding | Sex    | Breed | Errors |
            | UK 123456 301543 | 25 Jul 2026   | 25 Jul 2026     | Male   | LIM   | 0      |
            | UK 123456 301544 | 28 Jul 2026   | 28 Jul 2026     | Female | LIM   | 1      |
            | UK 123456 301545 | 30 Jul 2026   | 30 Jul 2026     | Female | LIM   | 0      |

    # Uses the same history navigation as the scenario above, so it is @fixme until that works
    @fixme
    Scenario Outline: Register a cattle birth - The Animals registered table on an Approved registration sorts by <column>
        And I verify reference number "M6QA-2JVE" is "Approved"
        And I click on reference number "M6QA-2JVE" from the history registrations
        When I sort the table by "<column>"
        Then the table is sorted by "<column>" in "<firstClick>" order
        When I sort the table by "<column>"
        Then the table is sorted by "<column>" in "<secondClick>" order

        # Ear tag number is assumed to load sorted ascending, like the other sortable tables, so the first click flips it
        Examples:
            | column          | firstClick | secondClick |
            | Ear tag number  | descending | ascending   |
            | Date of birth   | ascending  | descending  |
            | Date on holding | ascending  | descending  |
            | Sex             | ascending  | descending  |
            | Breed           | ascending  | descending  |
            | Errors          | ascending  | descending  |

    # Cancelling the only calf is the one way to see the tracker with no calves in it.
    @LREG-781 @LREG-782 @LREG-783 @LREG-785 @LREG-787
    Scenario: Register a cattle birth via genetic dam with sire details and then cancel the registration
        And I submit valid calf details with "UK324537110019", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        And I cancel the cattle birth registration
        And I select "Yes" on the cancellation confirmation page
        Then I am returned to Register new cattle births page
        And I should see the message "No calves have been added."
        And the Add more animals question has the options Yes and No

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    Scenario: Register a cattle birth via genetic dam with sire details, cancel and then abort the cancellation
        And I submit valid calf details with "UK324537110020", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        And I cancel the cattle birth registration
        And I select "No" on the cancellation confirmation page
        Then I am returned to Check calf details summary page

    # The cancel draft scenarios below need the draft functionality, which is not on the MVP yet: remove @fixme then
    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    @fixme
    Scenario: Register a cattle birth via genetic dam with sire details, cancel - the draft is discarded
        And I submit valid calf details with "UK324537110021", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        And I cancel the cattle birth registration
        And I select "Yes" on the cancellation confirmation page
        Then I am returned to Register new cattle births page
        And birth tag number "UK 324537 110021" is not listed

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    @fixme
    Scenario: Register a cattle birth via genetic dam with sire details, abort the cancellation - the draft is kept
        And I submit valid calf details with "UK324537110022", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        And I cancel the cattle birth registration
        And I select "No" on the cancellation confirmation page
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value           |
            | Animal ear tag number      | UK 324537 110022         |
            | Date of birth              | 27 days ago              |
            | Sex                        | Female                   |
            | Breed                      | Baltata Romaneasca (BRO) |
            | Dam type                   | Genetic                  |
            | Genetic dam ear tag number | UK 200000 000007         |
            | Sire ear tag number        | UK 200000 000008         |
            | Sire name                  | Sire Name                |

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    @fixme
    Scenario: Register a cattle birth via genetic dam with sire details, cancel and then go Back - the draft is kept
        And I submit valid calf details with "UK324537110023", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        And I cancel the cattle birth registration
        And I select Back on the cancellation confirmation page
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value           |
            | Animal ear tag number      | UK 324537 110023         |
            | Date of birth              | 27 days ago              |
            | Sex                        | Female                   |
            | Breed                      | Baltata Romaneasca (BRO) |
            | Dam type                   | Genetic                  |
            | Genetic dam ear tag number | UK 200000 000007         |
            | Sire ear tag number        | UK 200000 000008         |
            | Sire name                  | Sire Name                |
        # Clears the test data
        And I cancel the cattle birth registration
        And I select "Yes" on the cancellation confirmation page
        Then I am returned to Register new cattle births page

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    Scenario: Register a cattle birth via genetic dam with no sire details
        And I submit valid calf details with "UK324537110024", "27 days ago", "Male", and "Guernsey (GU)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add no sire details
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value   |
            | Animal ear tag number      | UK 324537 110024 |
            | Date of birth              | 27 days ago      |
            | Sex                        | Male             |
            | Breed                      | Guernsey (GU)    |
            | Dam type                   | Genetic          |
            | Genetic dam ear tag number | UK 200000 000007 |
            | Sire ear tag number        | Not provided     |
            | Sire name                  | Not provided     |
        And I continue from the "Check calf details" page
        And I verify birth tag number "UK 324537 110024" is "Ready to send"
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-784 @LREG-785
    Scenario: Register a cattle birth via surrogate dam with no sire details
        And I submit valid calf details with "UK324537110025", "27 days ago", "Female", and "Heck (HK)"
        And I submit the dam details as "Calf born via surrogate dam"
        And I add a genetic dam ear tag number as "UK200000000007" and a surrogate dam ear tag number as "UK300000000023"
        And I add no sire details
        Then I verify the Check calf details summary page has:
            | Field                        | Expected value   |
            | Animal ear tag number        | UK 324537 110025 |
            | Date of birth                | 27 days ago      |
            | Sex                          | Female           |
            | Breed                        | Heck (HK)        |
            | Dam type                     | Surrogate        |
            | Genetic dam ear tag number   | UK 200000 000007 |
            | Surrogate dam ear tag number | UK 300000 000023 |
            | Sire ear tag number          | Not provided     |
            | Sire name                    | Not provided     |
        And I continue from the "Check calf details" page
        And I verify birth tag number "UK 324537 110025" is "Ready to send"
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-784 @LREG-785
    Scenario: Register a cattle birth via surrogate dam with sire details
        And I submit valid calf details with "UK324537110026", "27 days ago", "Female", and "Irish Moiled (IM)"
        And I submit the dam details as "Calf born via surrogate dam"
        And I add a genetic dam ear tag number as "UK200000000007" and a surrogate dam ear tag number as "UK300000000023"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                        | Expected value    |
            | Animal ear tag number        | UK 324537 110026  |
            | Date of birth                | 27 days ago       |
            | Sex                          | Female            |
            | Breed                        | Irish Moiled (IM) |
            | Dam type                     | Surrogate         |
            | Genetic dam ear tag number   | UK 200000 000007  |
            | Surrogate dam ear tag number | UK 300000 000023  |
            | Sire ear tag number          | UK 200000 000008  |
            | Sire name                    | Sire Name         |
        And I continue from the "Check calf details" page
        And I verify birth tag number "UK 324537 110026" is "Ready to send"
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-784 @LREG-785
    Scenario: Register a cattle birth via surrogate dam then change the surrogate dam ear tag number
        And I submit valid calf details with "UK324537110027", "27 days ago", "Female", and "Irish Moiled (IM)"
        And I submit the dam details as "Calf born via surrogate dam"
        And I add a genetic dam ear tag number as "UK200000000007" and a surrogate dam ear tag number as "UK300000000023"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                        | Expected value    |
            | Animal ear tag number        | UK 324537 110027  |
            | Date of birth                | 27 days ago       |
            | Sex                          | Female            |
            | Breed                        | Irish Moiled (IM) |
            | Dam type                     | Surrogate         |
            | Genetic dam ear tag number   | UK 200000 000007  |
            | Surrogate dam ear tag number | UK 300000 000023  |
            | Sire ear tag number          | UK 200000 000008  |
            | Sire name                    | Sire Name         |
        And I change the "Surrogate dam ear tag number" of the calf
        And I add a genetic dam ear tag number as "UK200000000007" and a surrogate dam ear tag number as "UK300000000021"
        Then I verify the Check calf details summary page has:
            | Field                        | Expected value    |
            | Animal ear tag number        | UK 324537 110027  |
            | Date of birth                | 27 days ago       |
            | Sex                          | Female            |
            | Breed                        | Irish Moiled (IM) |
            | Dam type                     | Surrogate         |
            | Genetic dam ear tag number   | UK 200000 000007  |
            | Surrogate dam ear tag number | UK 300000 000021  |
            | Sire ear tag number          | UK 200000 000008  |
            | Sire name                    | Sire Name         |
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-781 @LREG-782 @LREG-784 @LREG-785
    Scenario: Register a cattle birth via surrogate dam then change the genetic dam ear tag number
        And I submit valid calf details with "UK324537110028", "27 days ago", "Female", and "Irish Moiled (IM)"
        And I submit the dam details as "Calf born via surrogate dam"
        And I add a genetic dam ear tag number as "UK200000000007" and a surrogate dam ear tag number as "UK300000000023"
        And I add sire details with "UK200000000008" and "Sire Name"
        And I change the "Genetic dam ear tag number" of the calf
        And I add a genetic dam ear tag number as "UK200000000009" and a surrogate dam ear tag number as "UK300000000023"
        Then I verify the Check calf details summary page has:
            | Field                        | Expected value    |
            | Animal ear tag number        | UK 324537 110028  |
            | Date of birth                | 27 days ago       |
            | Sex                          | Female            |
            | Breed                        | Irish Moiled (IM) |
            | Dam type                     | Surrogate         |
            | Genetic dam ear tag number   | UK 200000 000009  |
            | Surrogate dam ear tag number | UK 300000 000023  |
            | Sire ear tag number          | UK 200000 000008  |
            | Sire name                    | Sire Name         |

    @LREG-781 @LREG-782 @LREG-783 @LREG-784 @LREG-785
    Scenario: Register a cattle birth via surrogate dam then change the Dam type to genetic from the summary page
        And I submit valid calf details with "UK324537110029", "27 days ago", "Female", and "Irish Moiled (IM)"
        And I submit the dam details as "Calf born via surrogate dam"
        And I add a genetic dam ear tag number as "UK200000000007" and a surrogate dam ear tag number as "UK300000000023"
        And I add sire details with "UK200000000008" and "Sire Name"
        And I change the "Dam type" of the calf
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000009"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value    |
            | Animal ear tag number      | UK 324537 110029  |
            | Date of birth              | 27 days ago       |
            | Sex                        | Female            |
            | Breed                      | Irish Moiled (IM) |
            | Dam type                   | Genetic           |
            | Genetic dam ear tag number | UK 200000 000009  |
            | Sire ear tag number        | UK 200000 000008  |
            | Sire name                  | Sire Name         |
        And the Check calf details summary page does not show "Surrogate dam ear tag number"

    @LREG-781 @LREG-782 @LREG-784 @LREG-785
    # The genetic dam ear tag is optional on the surrogate dam page, and shows "Not provided" when left empty
    Scenario: Register a cattle birth via surrogate dam with no genetic dam ear tag number
        And I submit valid calf details with "UK324537110030", "27 days ago", "Female", and "Irish Moiled (IM)"
        And I submit the dam details as "Calf born via surrogate dam"
        And I add a genetic dam ear tag number as "" and a surrogate dam ear tag number as "UK300000000023"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                        | Expected value    |
            | Animal ear tag number        | UK 324537 110030  |
            | Date of birth                | 27 days ago       |
            | Sex                          | Female            |
            | Breed                        | Irish Moiled (IM) |
            | Dam type                     | Surrogate         |
            | Genetic dam ear tag number   | Not provided      |
            | Surrogate dam ear tag number | UK 300000 000023  |
            | Sire ear tag number          | UK 200000 000008  |
            | Sire name                    | Sire Name         |

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    Scenario: Go back from Register cattle birth via genetic dam page and verify entered details remain
        And I submit valid calf details with "UK324537110031", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value           |
            | Animal ear tag number      | UK 324537 110031         |
            | Date of birth              | 27 days ago              |
            | Sex                        | Female                   |
            | Breed                      | Baltata Romaneasca (BRO) |
            | Dam type                   | Genetic                  |
            | Genetic dam ear tag number | UK 200000 000007         |
            | Sire ear tag number        | UK 200000 000008         |
            | Sire name                  | Sire Name                |
        When I select Back from the Check calf details page
        And the previously entered sire details are still populated:
            | Sire ear tag number | UK200000000008 |
            | Sire name           | Sire Name      |
        When I select Back from the Sire details page
        And the previously entered Genetic Dam details are still populated:
            | Genetic dam ear tag number | UK200000000007 |
        When I select Back from the Dam details page
        And the previously entered Dam type "Calf born via genetic dam" is still checked:
        When I select Back from the Dam type page
        And the previously entered calf details are still populated:
            | Animal ear tag number | UK324537110031           |
            | Date of birth         | 27 days ago              |
            | Sex                   | Female                   |
            | Breed                 | Baltata Romaneasca (BRO) |

    @LREG-781 @LREG-782 @LREG-784 @LREG-785
    Scenario: Go back from Register a cattle birth via surrogate dam and verify entered details remain
        And I submit valid calf details with "UK324537110032", "27 days ago", "Female", and "Irish Moiled (IM)"
        And I submit the dam details as "Calf born via surrogate dam"
        And I add a genetic dam ear tag number as "UK200000000007" and a surrogate dam ear tag number as "UK300000000023"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                        | Expected value    |
            | Animal ear tag number        | UK 324537 110032  |
            | Date of birth                | 27 days ago       |
            | Sex                          | Female            |
            | Breed                        | Irish Moiled (IM) |
            | Dam type                     | Surrogate         |
            | Genetic dam ear tag number   | UK 200000 000007  |
            | Surrogate dam ear tag number | UK 300000 000023  |
            | Sire ear tag number          | UK 200000 000008  |
            | Sire name                    | Sire Name         |
        When I select Back from the Check calf details page
        And the previously entered sire details are still populated:
            | Sire ear tag number | UK200000000008 |
            | Sire name           | Sire Name      |
        When I select Back from the Sire details page
        And the previously entered Surrogate Dam details are still populated:
            | Genetic dam ear tag number   | UK200000000007 |
            | Surrogate dam ear tag number | UK300000000023 |
        When I select Back from the Dam details page
        And the previously entered Dam type "Calf born via surrogate dam" is still checked:
        When I select Back from the Dam type page
        And the previously entered calf details are still populated:
            | Animal ear tag number | UK324537110032    |
            | Date of birth         | 27 days ago       |
            | Sex                   | Female            |
            | Breed                 | Irish Moiled (IM) |

    @LREG-781 @LREG-785 @LREG-1066
    Scenario: Go back from Calf details before submitting it - returned to the holding overview
        When I select Back from the Calf details page
        Then I am returned to the holding overview page

    @LREG-781 @LREG-782 @LREG-785 @LREG-787
    Scenario: Go back from Calf details after submitting it - the calf is shown as Incomplete
        And I submit valid calf details with "UK324537110033", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        When I select Back from the Dam type page
        And I select Back from the Calf details page
        Then I am returned to Register new cattle births page
        And I verify birth tag number "UK 324537 110033" is "Incomplete"

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    Scenario: Register a cattle birth with todays date as date of birth
        And I submit valid calf details with "UK324537110034", "today", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add sire details with "UK200000000008" and "Sire Name"
        Then I verify the Check calf details summary page has:
            | Field                      | Expected value           |
            | Animal ear tag number      | UK 324537 110034         |
            | Date of birth              | today                    |
            | Sex                        | Female                   |
            | Breed                      | Baltata Romaneasca (BRO) |
            | Dam type                   | Genetic                  |
            | Genetic dam ear tag number | UK 200000 000007         |
            | Sire ear tag number        | UK 200000 000008         |
            | Sire name                  | Sire Name                |
        And I continue from the "Check calf details" page
        And I verify birth tag number "UK 324537 110034" is "Ready to send"
        And I submit "No" for add more animals for births
        And I send my cattle birth report
    # Sending the report is not on the MVP until next sprint: uncomment these two steps then
    # Then I verify that "1 cattle birth registered"

    @LREG-782
    Scenario: Register a cattle birth - Dam details caption shows the calf ear tag number
        And I submit valid calf details with "UK324537110035", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        Then the "Dam details" page caption shows "Official animal ear tag number: UK 324537 110035"

    @LREG-783
    Scenario: Register a cattle birth - Genetic dam details caption shows the calf ear tag number
        And I submit valid calf details with "UK324537110036", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        Then the "Genetic dam details" page caption shows "Official animal ear tag number: UK 324537 110036"

    @LREG-784
    Scenario: Register a cattle birth - Genetic and surrogate dam details caption shows the calf ear tag number
        And I submit valid calf details with "UK324537110037", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via surrogate dam"
        Then the "Genetic and surrogate dam details" page caption shows "Official animal ear tag number: UK 324537 110037"

    @LREG-781
    Scenario Outline: Calf Details - <field> - search using <case> '<searchTerm>' - matching tags are suggested
        When I search for "<searchTerm>" in the "<field>" field
        Then the "<field>" field suggests "<suggestion>"
        And every suggestion in the "<field>" field contains "<searchTerm>"
        Examples: Partial and full ear tags
            | field                 | case          | searchTerm     | suggestion     |
            | Animal ear tag number | last 3 digits | 038            | UK324537110038 |
            | Animal ear tag number | herd mark     | 3245371        | UK324537110049 |
            | Animal ear tag number | full ear tag  | UK324537110050 | UK324537110050 |

    @LREG-781
    Scenario Outline: Calf Details - Breed - search using <case> '<searchTerm>' - matching breeds are suggested
        When I search for "<searchTerm>" in the "Breed" field
        Then the "Breed" field suggests "<suggestion>"
        And every suggestion in the "Breed" field contains "<searchTerm>"
        Examples: Partial breed names and breed codes
            | case            | searchTerm | suggestion      |
            | breed code      | DR         | Danish Red (DR) |
            | first 3 letters | Dan        | Danish Red (DR) |

    @LREG-781
    # The breed suggestions ignore case and match on the code alone.
    # They don't accept "x" for "cross": that is only matched on submit (see the typed breed scenario below)
    Scenario Outline: Calf Details - Breed - search using <case> '<searchTerm>' - the breed is suggested
        When I search for "<searchTerm>" in the "Breed" field
        Then the "Breed" field suggests "<suggestion>"
        Examples:
            | case                  | searchTerm   | suggestion         |
            | lower case name       | sussex cross | Sussex Cross (SUX) |
            | lower case breed code | sux          | Sussex Cross (SUX) |

    @LREG-781 @LREG-782 @LREG-783 @LREG-785
    # A calf already in the registration is removed from the lookup, so it can't be added twice
    Scenario: Register a cattle birth - Add another animal - a calf already added is not suggested
        And I submit valid calf details with "UK324537110039", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "Yes" for add more animals for births
        When I search for "3245371" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field does not suggest "UK324537110039"

    @LREG-781
    # A breed typed without picking a suggestion is matched when the form is submitted. This is the
    # fallback for when JavaScript hasn't loaded: it ignores case, matches the code alone, and accepts
    # "x" for "cross". The other fields are cleared so the page stays on Calf details, where the breed
    # can be checked. Assumes the matched breed is shown in the field: update this if it isn't
    Scenario Outline: Calf Details - Breed - typed '<typed>' but no suggestion picked - <breed> is selected
        When I clear the calf details
        And I search for "<typed>" in the "Breed" field
        And I continue from the "Calf details" page
        Then the "Breed" field has the value "<breed>"

        Examples:
            | typed        | breed              |
            | Danish Red   | Danish Red (DR)    |
            | sussex cross | Sussex Cross (SUX) |
            | sussex x     | Sussex Cross (SUX) |
            | sux          | Sussex Cross (SUX) |

    @LREG-783
    Scenario Outline: Genetic Dam Details - <field> - search using <case> '<searchTerm>' - matching dams are suggested
        And I submit valid calf details with "<calfTag>", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        When I search for "<searchTerm>" in the "<field>" field
        Then the "<field>" field suggests "<suggestion>"
        And every suggestion in the "<field>" field contains "<searchTerm>"
        Examples: Partial and full ear tags
            | calfTag        | field                 | case          | searchTerm     | suggestion     |
            | UK324537110040 | Animal ear tag number | last 3 digits | 007            | UK200000000007 |
            | UK324537110051 | Animal ear tag number | herd mark     | 200000         | UK200000000007 |
            | UK324537110052 | Animal ear tag number | full ear tag  | UK200000000007 | UK200000000007 |

    @LREG-783
    Scenario: Genetic Dam Details - Animal ear tag number - typing more of the ear tag narrows the suggestions
        And I submit valid calf details with "UK324537110041", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        Then searching "1" then "UK200000000007" in the "Animal ear tag number" field suggests fewer matches

    @LREG-783
    Scenario: Genetic Dam Details - Select a dam from the suggestions and continue
        And I submit valid calf details with "UK324537110042", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        When I search for "001" in the "Animal ear tag number" field
        And I select "UK300000000011" from the "Animal ear tag number" field suggestions
        And I continue from the "Genetic dam details" page
        Then I should see the heading "Sire details"

    @LREG-784
    Scenario Outline: Surrogate Dam Details - <field> - search using <case> '<searchTerm>' - matching dams are suggested
        And I submit valid calf details with "<calfTag>", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via surrogate dam"
        When I search for "<searchTerm>" in the "<field>" field
        Then the "<field>" field suggests "<suggestion>"
        And every suggestion in the "<field>" field contains "<searchTerm>"
        Examples: Partial and full ear tags
            | calfTag        | field                        | case          | searchTerm     | suggestion     |
            | UK324537110043 | Surrogate dam ear tag number | last 3 digits | 023            | UK300000000023 |
            | UK324537110053 | Surrogate dam ear tag number | herd mark     | 300000         | UK300000000023 |
            | UK324537110054 | Surrogate dam ear tag number | full ear tag  | UK300000000023 | UK300000000023 |

    # The ear tag lookups ignore spaces and letter case, like the cattle on holding search
    @LREG-781
    Scenario Outline: Calf Details - Animal ear tag number - search ignores spaces and letter case - '<searchTerm>'
        When I search for "<searchTerm>" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field suggests "<suggestion>"
        And every suggestion in the "Animal ear tag number" field contains "<searchTerm>"

        Examples:
            | searchTerm       | suggestion     |
            | UK324537 110063  | UK324537110063 |
            | UK 324537110064  | UK324537110064 |
            | uk 324537 110065 | UK324537110065 |
            | uk324537110066   | UK324537110066 |

    # The same for the EU import and pre-2000 ear tags seeded on 22/001/0001, typed the way
    # they are printed on the tag. The pre-2000 tag has letters in the middle, unlike the others
    @LREG-781
    Scenario Outline: Calf Details - Animal ear tag number - <type> ear tag search ignores spaces and letter case - '<searchTerm>'
        When I search for "<searchTerm>" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field suggests "<suggestion>"
        And every suggestion in the "Animal ear tag number" field contains "<searchTerm>"

        Examples:
            | type        | searchTerm      | suggestion     |
            | EU import   | IE 123456789012 | IE123456789012 |
            | EU import   | fr123456789012  | FR123456789012 |
            | Pre-2000 UK | UK AB1234 00123 | UKAB123400123  |
            | Pre-2000 UK | uk ab1234 00123 | UKAB123400123  |

    # The lookup has no cap on its suggestions: every unallocated ear tag that matches is listed.
    # "32453711" matches this feature's whole block, UK324537110001-099, and nothing else on the
    # holding. The hook clears the draft first, so none of them is already in the registration
    @LREG-781
    Scenario: Calf Details - Animal ear tag number - every matching ear tag is suggested, with no cap on the list
        When I search for "32453711" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows 99 suggestions
        And the "Animal ear tag number" field suggests "UK324537110001"
        And the "Animal ear tag number" field suggests "UK324537110099"

    # Real ear tag stock mixes states in one range. UK324537200001-012 on 22/001/0001 has NEW tags
    # between used, cancelled and dead ones (see bin/seed-local-eartags.sql), so a search over the
    # range offers only the 6 NEW ones
    @LREG-781
    Scenario: Calf Details - Animal ear tag number - a range of mixed ear tag states - only the new ear tags are suggested
        When I search for "UK3245372000" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows 6 suggestions
        And the "Animal ear tag number" field suggests "UK324537200001"
        And the "Animal ear tag number" field suggests "UK324537200003"
        And the "Animal ear tag number" field suggests "UK324537200005"
        And the "Animal ear tag number" field suggests "UK324537200007"
        And the "Animal ear tag number" field suggests "UK324537200010"
        And the "Animal ear tag number" field suggests "UK324537200012"
        And the "Animal ear tag number" field does not suggest "UK324537200002"
        And the "Animal ear tag number" field does not suggest "UK324537200004"
        And the "Animal ear tag number" field does not suggest "UK324537200006"

    # The ear tag stock holds more about a tag than its status: herd, order type, order date and
    # so on. UK324537300001-011 on 22/001/0001 are NEW, each with one unusual value in another
    # column (see bin/seed-local-eartags.sql). Only the status decides whether a tag is offered
    @LREG-781
    Scenario: Calf Details - Animal ear tag number - new ear tags with unusual stock details are all suggested
        When I search for "UK3245373000" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows 11 suggestions

    @LREG-781
    Scenario Outline: Calf Details - Animal ear tag number - a new ear tag with <case> can be given to a calf
        When I submit valid calf details with "<earTag>", "27 days ago", "Female", and "Charolais (CH)"
        Then I should see the heading "Dam details"

        Examples:
            | case                        | earTag         |
            | no herd                     | UK324537300001 |
            | another herd mark           | UK324537300002 |
            | a status reason             | UK324537300003 |
            | order type EID              | UK324537300004 |
            | order type Reinstatement    | UK324537300005 |
            | order type Replica          | UK324537300006 |
            | order type Slaughter        | UK324537300007 |
            | no order date               | UK324537300008 |
            | an order date in the future | UK324537300009 |
            | no status changed by        | UK324537300010 |
            | a reprint count             | UK324537300011 |

    # Tags are normally stored with no spaces and in capitals. These three on 22/001/0001 aren't
    # (see bin/seed-local-eartags.sql). Assumes the page tidies them, as it does typed ear tags:
    # update the expected tag if it shows them as stored
    @LREG-781
    Scenario Outline: Calf Details - Animal ear tag number - an ear tag stored <case> is suggested as '<shown>' and can be given to a calf
        When I search for "<shown>" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field suggests "<shown>"
        When I submit valid calf details with "<shown>", "27 days ago", "Female", and "Charolais (CH)"
        Then I should see the heading "Dam details"

        Examples:
            | case                   | shown          |
            | in lower case          | UK324537400001 |
            | with spaces            | UK324537400002 |
            | with spaces either end | UK324537400003 |

    # A holding can have ear tags under more than one herd mark. UK324537500001, UK999999500001 and
    # UK888888500001 share their last 6 digits, which the page asks the keeper to type
    @LREG-781
    Scenario: Calf Details - Animal ear tag number - the same last 6 digits under three herd marks - all are suggested
        When I search for "500001" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows 3 suggestions
        And the "Animal ear tag number" field suggests "UK324537500001"
        And the "Animal ear tag number" field suggests "UK999999500001"
        And the "Animal ear tag number" field suggests "UK888888500001"

    # A big farm can hold thousands of unused ear tags. UK324537600001-2000 on 22/001/0001 are all
    # NEW: the lookup lists every match, and a full ear tag still finds the one tag
    @LREG-781
    Scenario: Calf Details - Animal ear tag number - a stock of 2000 new ear tags - every match is suggested and one can be given to a calf
        When I search for "UK3245376" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows 2000 suggestions
        When I search for "UK324537601999" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows 1 suggestions
        When I submit valid calf details with "UK324537601999", "27 days ago", "Female", and "Charolais (CH)"
        Then I should see the heading "Dam details"

    # 15 characters is the longest an ear tag may be (16 is refused: see the validation feature)
    @LREG-781
    Scenario: Calf Details - Animal ear tag number - a new ear tag of 15 characters can be given to a calf
        When I submit valid calf details with "UK3245377000001", "27 days ago", "Female", and "Charolais (CH)"
        Then I should see the heading "Dam details"

    # EU imports keep their own ear tags, whose lengths differ by country
    @LREG-781
    Scenario Outline: Calf Details - Animal ear tag number - an EU import ear tag of <length> characters can be given to a calf - '<earTag>'
        When I submit valid calf details with "<earTag>", "27 days ago", "Female", and "Charolais (CH)"
        Then I should see the heading "Dam details"

        Examples:
            | length | earTag          |
            | 10     | BE12345678      |
            | 11     | NL123456789     |
            | 15     | ES1234567890123 |

    # The Cattle API lists ear tags in order. "12345678" is in the six EU import tags on 22/001/0001
    # and nothing else there, so they're listed by country code
    @LREG-781
    Scenario: Calf Details - Animal ear tag number - suggestions are listed in ear tag order
        When I search for "12345678" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field suggests, in this order:
            | BE12345678      |
            | DE123456789012  |
            | ES1234567890123 |
            | FR123456789012  |
            | IE123456789012  |
            | NL123456789     |

    # Sending a registration doesn't work on lis-dev yet, and the step that reads the ear tag stock
    # is a placeholder: remove @fixme and fill it in when it does. 'uk324537400004' is stored in lower
    # case. The page gives the calf UK324537400004, and the Cattle API marks a tag USED by its tidied
    # form, so this checks the stored tag is still found and marked
    @LREG-781 @fixme @localonly
    Scenario: Register a cattle birth - an ear tag stored in lower case is marked used once the registration is sent
        And I submit valid calf details with "UK324537400004", "27 days ago", "Female", and "Charolais (CH)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        And I add no sire details
        And I continue from the "Check calf details" page
        And I submit "No" for add more animals for births
        And I send my cattle birth report
        Then the ear tag stock shows "uk324537400004" as used

    @LREG-783
    Scenario Outline: Genetic Dam Details - Animal ear tag number - search ignores spaces and letter case - '<searchTerm>'
        And I submit valid calf details with "<calfTag>", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        When I search for "<searchTerm>" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field suggests "UK200000000007"
        And every suggestion in the "Animal ear tag number" field contains "<searchTerm>"

        Examples:
            | calfTag        | searchTerm       |
            | UK324537110067 | UK200000 000007  |
            | UK324537110068 | UK 200000000007  |
            | UK324537110069 | uk 200000 000007 |
            | UK324537110070 | uk200000000007   |

    @LREG-784
    Scenario Outline: Surrogate Dam Details - Surrogate dam ear tag number - search ignores spaces and letter case - '<searchTerm>'
        And I submit valid calf details with "<calfTag>", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via surrogate dam"
        When I search for "<searchTerm>" in the "Surrogate dam ear tag number" field
        Then the "Surrogate dam ear tag number" field suggests "UK300000000023"
        And every suggestion in the "Surrogate dam ear tag number" field contains "<searchTerm>"

        Examples:
            | calfTag        | searchTerm       |
            | UK324537110071 | UK300000 000023  |
            | UK324537110072 | UK 300000000023  |
            | UK324537110073 | uk 300000 000023 |
            | UK324537110074 | uk300000000023   |

    @LREG-784
    Scenario: Surrogate Dam Details - Select a surrogate dam from the suggestions and continue
        And I submit valid calf details with "UK324537110044", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via surrogate dam"
        When I search for "UK200000000007" in the "Genetic dam ear tag number (optional)" field
        And I search for "200" in the "Surrogate dam ear tag number" field
        And I select "UK200000000009" from the "Surrogate dam ear tag number" field suggestions
        And I continue from the "Genetic and surrogate dam details" page
        Then I should see the heading "Sire details"

    @LREG-784
    # The genetic dam ear tag is not validated, only the surrogate dam ear tag is
    Scenario: Surrogate Dam Details - A genetic dam ear tag that is not in the herd is accepted
        And I submit valid calf details with "UK324537110045", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via surrogate dam"
        When I add a genetic dam ear tag number as "UK000000000000" and a surrogate dam ear tag number as "UK300000000023"
        Then I should see the heading "Sire details"

    # The sire ear tag and name are optional free text with no validation yet. The BA says
    # validation will probably be added later: check these cases are still accepted when it is
    @fixme
    Scenario Outline: Sire Details - <case> - is accepted
        And I submit valid calf details with "<calfTag>", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        And I add the ear tag of the dam as "UK200000000007"
        When I add sire details with "<earTag>" and "<name>"
        Then I should see the heading "Check calf details"

        Examples:
            | calfTag        | case                         | earTag          | name      |
            | UK324537110046 | ear tag not in the herd      | UK000000000000  | Sire Name |
            | UK324537110055 | name with special characters | UK200000000007  | £$%^&&    |
            | UK324537110056 | EU import ear tag            | IE123456789012  | Sire Name |
            | UK324537110057 | Pre-2000 UK ear tag          | UK AB1234 00123 | Sire Name |

    # Ear tag formats from the BA:
    # - EU imports keep their original ear tag (non-EU imports are given new UK ear tags)
    # - Pre-June 2000 UK ear tags were alphanumeric, e.g. UK AB1234 00123. They aren't issued any
    #   more, but legacy ear tags are still in the systems and must be accepted
    # The calf lookup offers the holding's unallocated ear tags, and bin/seed-local-eartags.sql
    # seeds these four on 22/001/0001. They are stored, and suggested, without spaces
    @LREG-781
    Scenario Outline: Calf Details - Animal ear tag number - <type> ear tag '<earTag>' is accepted
        When I submit valid calf details with "<earTag>", "today", "Female", and "Baltata Romaneasca (BRO)"
        Then I should see the heading "Dam details"

        Examples:
            | type        | earTag         |
            | EU import   | IE123456789012 |
            | EU import   | FR123456789012 |
            | EU import   | DE123456789012 |
            | Pre-2000 UK | UKAB123400123  |

    # Same as above: waiting for the ear tag validation in the next release
    @fixme
    Scenario Outline: Genetic Dam Details - Animal ear tag number - <type> ear tag '<earTag>' is accepted
        And I submit valid calf details with "<calfTag>", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        When I add the ear tag of the dam as "<earTag>"
        Then I should see the heading "Sire details"

        Examples:
            | calfTag        | type        | earTag          |
            | UK324537110047 | EU import   | IE123456789012  |
            | UK324537110058 | EU import   | FR123456789012  |
            | UK324537110059 | EU import   | DE123456789012  |
            | UK324537110060 | Pre-2000 UK | UK AB1234 00123 |

    # Same as above: waiting for the ear tag validation in the next release
    @fixme
    Scenario Outline: Surrogate Dam Details - <type> ear tags '<geneticDam>' and '<surrogateDam>' are accepted
        And I submit valid calf details with "<calfTag>", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via surrogate dam"
        When I add a genetic dam ear tag number as "<geneticDam>" and a surrogate dam ear tag number as "<surrogateDam>"
        Then I should see the heading "Sire details"

        Examples:
            | calfTag        | type        | geneticDam      | surrogateDam   |
            | UK324537110048 | EU import   | IE123456789012  | FR123456789012 |
            | UK324537110061 | EU import   | DE123456789012  | IE123456789013 |
            | UK324537110062 | Pre-2000 UK | UK AB1234 00123 | IE123456789012 |

    # Dam rules. The cow that calved (the genetic dam, or the surrogate dam for a calf born via
    # one) must be a female on the holding, at least 15 months and at most 20 years old at the
    # calf's birth. The animals are lis-fake-service fixtures on 22/001/0001, the only holding
    # that has them:
    #   UK300000000006 male                       UK300000000001 died 2026-01-01
    #   UK300000000025 moved off 2026-06-01       UK300000000026 unknown sex, moved off 2026-06-01
    #   UK300000000004 born 2026-06-01            UK300000000005 born 1990-01-01
    # The register BFF leaves the first four out of the dam lookup, so they show No results found.
    # UK300000000004 is under 15 months at a calf born 27 days ago until September 2027: pick a
    # younger fixture then
    @LREG-783
    Scenario Outline: Genetic Dam Details - <case> can't be used as the dam - '<earTag>'
        And I submit valid calf details with "<calfTag>", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        When I search for "<earTag>" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows No results found
        When I continue from the "Genetic dam details" page
        Then the "Animal ear tag number" field shows the error "Enter the ear tag number of a dam on this holding"

        Examples:
            | calfTag        | case                                | earTag         |
            | UK324537110075 | a male                              | UK300000000006 |
            | UK324537110076 | a dead cow                          | UK300000000001 |
            | UK324537110077 | a cow moved off the holding         | UK300000000025 |
            | UK324537110078 | an animal of unknown sex, moved off | UK300000000026 |

    @LREG-783
    Scenario Outline: Genetic Dam Details - a dam <case> - error
        And I submit valid calf details with "<calfTag>", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via genetic dam"
        When I add the ear tag of the dam as "<earTag>"
        Then the "Animal ear tag number" field shows the error "<error>"

        Examples:
            | calfTag        | case                | earTag         | error                                             |
            | UK324537110079 | under 15 months old | UK300000000004 | The genetic dam appears to be under 15-months old |
            | UK324537110080 | over 20 years old   | UK300000000005 | The genetic dam appears to be over 20 years old   |

    @LREG-784
    Scenario Outline: Surrogate Dam Details - <case> can't be used as the surrogate dam - '<earTag>'
        And I submit valid calf details with "<calfTag>", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via surrogate dam"
        When I search for "<earTag>" in the "Surrogate dam ear tag number" field
        Then the "Surrogate dam ear tag number" field shows No results found
        When I continue from the "Genetic and surrogate dam details" page
        Then the "Surrogate dam ear tag number" field shows the error "Enter the ear tag number of a dam on this holding"

        Examples:
            | calfTag        | case                                | earTag         |
            | UK324537110081 | a male                              | UK300000000006 |
            | UK324537110082 | a dead cow                          | UK300000000001 |
            | UK324537110083 | a cow moved off the holding         | UK300000000025 |
            | UK324537110084 | an animal of unknown sex, moved off | UK300000000026 |

    # The genetic dam of a calf born via a surrogate may be anywhere, so it isn't checked
    @LREG-784
    Scenario Outline: Surrogate Dam Details - a surrogate dam <case> - error
        And I submit valid calf details with "<calfTag>", "27 days ago", "Female", and "Baltata Romaneasca (BRO)"
        And I submit the dam details as "Calf born via surrogate dam"
        When I add a genetic dam ear tag number as "UK000000000000" and a surrogate dam ear tag number as "<earTag>"
        Then the "Surrogate dam ear tag number" field shows the error "<error>"

        Examples:
            | calfTag        | case                | earTag         | error                                              |
            | UK324537110085 | under 15 months old | UK300000000004 | The dam appears to be under 15-months old          |
            | UK324537110086 | over 20 years old   | UK300000000005 | The surrogate dam appears to be over 20 years old  |

    # The dam must not have calved in the 240 days before this calf. The fixtures have calving
    # dates (UK300000000002 calved 2026-05-01; UK300000000003 on the 1st of each month Jan to Apr
    # 2026), but the register BFF doesn't pass them on yet (its "children" are always empty), so
    # these are @fixme: remove it when the BFF fills them in. A calf born 01/06/2026 is a late
    # registration, so Continue is selected again to go past the warning
    @LREG-783
    @fixme
    Scenario Outline: Genetic Dam Details - a dam that <case> - error
        And I submit valid calf details with "<calfTag>", "01/06/2026", "Female", and "Baltata Romaneasca (BRO)"
        And I continue from the "Calf details" page
        And I submit the dam details as "Calf born via genetic dam"
        When I add the ear tag of the dam as "<earTag>"
        Then the "Animal ear tag number" field shows the error "<error>"

        Examples:
            | calfTag        | case                                 | earTag         | error                                                                                 |
            | UK324537110087 | calved in the past 240 days          | UK300000000002 | The dam appears to have given birth in the past 240 days.                             |
            | UK324537110088 | had two calves in the past 240 days  | UK300000000003 | The dam appears to have given birth to two or more calves within the last 240 days. |
