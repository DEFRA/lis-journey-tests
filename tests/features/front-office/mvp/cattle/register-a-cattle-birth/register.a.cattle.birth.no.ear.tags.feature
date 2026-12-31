@ui @frontoffice @dev @cattlebirth @cattlebirthnegative @holding-22-004-0004 @lock:birth-22-004-0004
Feature: Cattle - Register a Cattle Birth - A holding with no ear tags left

    # Runs on 22/004/0004, one of the multiple holdings user's holdings. bin/seed-local-eartags.sql
    # gives it 99 ear tags, UK324789100001-099, all USED, so it has none left to give a calf.
    # The @holding tag tells the hook which draft to clear: keep it the same as the holding opened
    # in the Background

    Background: Sign in to the MVP and start Register a cattle birth
        Given I am authenticated as a front office user with a multiple CPH holding
        And I click the "22/004/0004" CPH number link
        And I select Register a cattle birth

    @LREG-781
    Scenario: Calf Details - Animal ear tag number - a holding with no new ear tags - no results found
        When I search for "324789" in the "Animal ear tag number" field
        Then the "Animal ear tag number" field shows No results found

    # One of the holding's used ear tags, typed in without a suggestion to pick, is refused
    @LREG-781
    Scenario: Calf Details - Animal ear tag number - a holding with no new ear tags - a used ear tag typed in - error
        When I search for "UK324789100001" in the "Animal ear tag number" field
        And I continue from the "Calf details" page
        Then the "Animal ear tag number" field shows the error "Enter an ear tag number that is available on this holding"
