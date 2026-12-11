# Reference data endpoints of the cattle register BFF (lis-be4fe-cattle-register), which feed the
# register a cattle birth journey's lookups. Locally the BFF runs in the lis-dev stack on port 8089.
# - Unallocated ear tags come from the Cattle API's ear tags (the NEW ones). They need the tags seeded
#   by bin/seed-local-eartags.sql, so those scenarios are @localonly (skipped in CI and on CDP).
#   Holding 22/099/0099 has UK324797100001-004 NEW and UK324797100011-013 cancelled, used and dead.
# - Dams, sires and animals come from the cattle on the holding (CADS), which CDP dev has too (@dev).
#   22/005/0005 has one cow, UK200000000016, and no bulls. 22/001/0001 has a herd of cows and bulls.
@api @cattleregisterbff
Feature: Cattle register BFF - Reference data

    @localonly
    Scenario: Only a holding's new ear tags are unallocated
        When I send a GET request to "/data/22/099/0099/ear-tags/unallocated" on the cattle register BFF
        Then the cattle register BFF responds with status 200
        And the cattle register BFF response field "cph" is "22/099/0099"
        And the cattle register BFF response contains "UK324797100001"
        And the cattle register BFF response does not contain "UK324797100011"
        And the cattle register BFF response does not contain "UK324797100012"
        And the cattle register BFF response does not contain "UK324797100013"

    # 22/010/0010 is a holding in lis-fake-service that has no ear tags
    @localonly
    Scenario: A holding with no ear tags has no unallocated ear tags
        When I send a GET request to "/data/22/010/0010/ear-tags/unallocated" on the cattle register BFF
        Then the cattle register BFF responds with status 200
        And the cattle register BFF response field "eartags.length" is "0"

    @dev
    Scenario: The dams are the cows on the holding
        When I send a GET request to "/data/22/005/0005/ear-tags/dams" on the cattle register BFF
        Then the cattle register BFF responds with status 200
        And the cattle register BFF response field "animals.length" is "1"
        And the cattle register BFF response field "animals.0.eartag" is "UK200000000016"
        And the cattle register BFF response field "animals.0.sex" is "Female"

    @dev
    Scenario: The sires are the bulls on the holding
        When I send a GET request to "/data/22/001/0001/ear-tags/sires" on the cattle register BFF
        Then the cattle register BFF responds with status 200
        And the cattle register BFF response contains "UK200000000001"
        And the cattle register BFF response field "animals.0.sex" is "Male"

    @dev
    Scenario: A holding with no bulls has no sires
        When I send a GET request to "/data/22/005/0005/ear-tags/sires" on the cattle register BFF
        Then the cattle register BFF responds with status 200
        And the cattle register BFF response field "animals.length" is "0"

    @dev
    Scenario: Get an animal on the holding
        When I send a GET request to "/data/22/005/0005/animals/UK200000000016" on the cattle register BFF
        Then the cattle register BFF responds with status 200
        And the cattle register BFF response field "eartag" is "UK200000000016"
        And the cattle register BFF response field "sex" is "Female"
