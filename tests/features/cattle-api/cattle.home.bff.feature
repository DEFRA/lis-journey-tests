# Endpoints of the cattle home BFF (lis-be4fe-cattle-home), which the cattle home app uses to look up
# holdings, the cattle on them and the user's holdings. It gets them from the Cattle API.
# Locally the BFF runs in the lis-dev stack on port 8087 (LIS_CATTLE_HOME_BFF_BASE_URL).
# Test data is the holding, cattle and user the MVP journey tests use (22/001/0001, Oakfield Farm),
# from lis-dev's fake services. These tests only read data, so they can run in parallel.
# Lookups return { source, cached_until_utc, data }: "source" is "cattle-api" or "cache".
# Errors are only checked by status code, as they are what the BFF returns today. A later dev change
# will align the BFF's error responses, so their messages aren't checked until then.
# Creating a user (POST /api/users) uses a new random ID and email each run, so it never touches the
# users the browser tests sign in with. There is no endpoint to delete a user, so each run leaves one
# new user in lis-dev's fake keeper data service. Refreshing Oakfield Farmer sends their current details.
@api @cattlehomebff @dev
Feature: Cattle home BFF - Holdings, cattle and users

    Scenario: The health check responds without an API key
        When I send a GET request to "/health" on the cattle home BFF without the API key
        Then the cattle home BFF responds with status 200

    Scenario: A request without the API key is rejected
        When I send a GET request to "/api/cphs/22/001/0001" on the cattle home BFF without the API key
        Then the cattle home BFF responds with status 401

    Scenario: A request with an invalid API key is rejected
        When I send a GET request to "/api/cphs/22/001/0001" on the cattle home BFF with an invalid API key
        Then the cattle home BFF responds with status 401

    Scenario: A request without a request ID is rejected
        When I send a GET request to "/api/cphs/22/001/0001" on the cattle home BFF without a request ID
        Then the cattle home BFF responds with status 400

    # Holdings

    Scenario: Get the details of a holding
        When I send a GET request to "/api/cphs/22/001/0001" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.cph" is "22/001/0001"
        And the cattle home BFF response field "data.name" is "Oakfield Farm"
        And the cattle home BFF response field "data.keeper_name" is "Oakfield Farmer"
        And the cattle home BFF response field "data.herd_marks.0.mark" is "UK 324537"
        And the cattle home BFF response contains "SY4 1AB"

    Scenario: Getting a holding that doesn't exist returns not found
        When I send a GET request to "/api/cphs/99/999/9999" on the cattle home BFF
        Then the cattle home BFF responds with status 404

    Scenario: An invalid CPH is rejected
        When I send a GET request to "/api/cphs/2/001/0001" on the cattle home BFF
        Then the cattle home BFF responds with status 400

    Scenario: Search holdings by name
        When I send a GET request to "/api/cphs?Search=Oakfield" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "total_count" is "1"
        And the cattle home BFF response field "items.0.cph" is "22/001/0001"

    Scenario: Search holdings with no match returns an empty page
        When I send a GET request to "/api/cphs?Search=Nomatchfarmxyz" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "total_count" is "0"

    Scenario: Search holdings returns the requested page
        When I send a GET request to "/api/cphs?Page=2&PageSize=2" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "page" is "2"
        And the cattle home BFF response field "page_size" is "2"
        And the cattle home BFF response field "has_previous_page" is "true"
        And the cattle home BFF response field "items.length" is "2"

    # The BFF passes the Cattle API's rules on, so this only checks one of them
    Scenario: Search holdings rejects an invalid page size
        When I send a GET request to "/api/cphs?PageSize=0" on the cattle home BFF
        Then the cattle home BFF responds with status 400

    # Cattle

    Scenario: Get the cattle on a holding
        When I send a GET request to "/api/cphs/22/001/0001/cattle" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.length" is "35"

    Scenario: Filter the cattle on a holding by ear tag, breed and sex
        When I send a GET request to "/api/cphs/22/001/0001/cattle?Eartag=UK2000&Breed=AA&Sex=male" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.length" is "1"
        And the cattle home BFF response field "data.0.eartag" is "UK200000000001"
        And the cattle home BFF response field "data.0.breed_code" is "AA"
        And the cattle home BFF response field "data.0.sex" is "Male"

    Scenario: Filter the cattle on a holding with no match returns an empty list
        When I send a GET request to "/api/cphs/22/001/0001/cattle?Eartag=UK999" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.length" is "0"

    Scenario: An unknown holding has no cattle
        When I send a GET request to "/api/cphs/99/999/9999/cattle" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.length" is "0"

    Scenario: Get the details of an animal
        When I send a GET request to "/api/cattle/UK200000000001" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.eartag" is "UK200000000001"
        And the cattle home BFF response field "data.breed" is "AA"
        And the cattle home BFF response field "data.date_of_birth" is "2023-02-01"
        And the cattle home BFF response field "data.current_location.identifier" is "22/001/0001"
        And the cattle home BFF response field "data.genetic_dam_tag" is "UK200000000098"
        And the cattle home BFF response field "data.sire_tag" is "UK200000000099"

    Scenario: An ear tag in lower case is accepted
        When I send a GET request to "/api/cattle/uk200000000001" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.eartag" is "UK200000000001"

    # The first request may already be served from the cache by an earlier test or run,
    # so only the second one is checked
    Scenario: An animal looked up again comes from the cache
        When I send a GET request to "/api/cattle/UK200000000002" on the cattle home BFF
        And I send a GET request to "/api/cattle/UK200000000002" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "source" is "cache"
        And the cattle home BFF response field "data.eartag" is "UK200000000002"

    Scenario: Getting an animal that doesn't exist returns not found
        When I send a GET request to "/api/cattle/UK999999999999" on the cattle home BFF
        Then the cattle home BFF responds with status 404

    # Users. 3a6f0e9b-... is Oakfield Farmer, the single CPH user from lis-dev's fake identity provider
    # The BFF only stores a user once they sign in (POST /api/users), and a fresh lis-dev stack has none,
    # so the scenarios that read Oakfield Farmer send their sign-in details first

    Scenario: Get a user's details
        Given I send a POST request to "/api/users" on the cattle home BFF with:
            """
            {
              "sub": "3a6f0e9b-fc47-4537-b904-8b98a88a67fe",
              "email": "defralivestock+oakfield@gmail.com",
              "given_name": "Oakfield",
              "family_name": "Farmer"
            }
            """
        When I send a GET request to "/api/users/3a6f0e9b-fc47-4537-b904-8b98a88a67fe" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.subject" is "3a6f0e9b-fc47-4537-b904-8b98a88a67fe"
        And the cattle home BFF response field "data.display_name" is "Oakfield Farmer"
        And the cattle home BFF response field "data.cphs.0.cph" is "22/001/0001"

    # The user is owner and keeper of the holding, so it's listed once for each role
    Scenario: Get the holdings a user can use
        Given I send a POST request to "/api/users" on the cattle home BFF with:
            """
            {
              "sub": "3a6f0e9b-fc47-4537-b904-8b98a88a67fe",
              "email": "defralivestock+oakfield@gmail.com",
              "given_name": "Oakfield",
              "family_name": "Farmer"
            }
            """
        When I send a GET request to "/api/users/3a6f0e9b-fc47-4537-b904-8b98a88a67fe/cphs" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.0.cph" is "22/001/0001"
        And the cattle home BFF response field "data.0.holding_name" is "Oakfield Farm"
        And the cattle home BFF response contains "owner"
        And the cattle home BFF response contains "keeper"

    Scenario Outline: Getting <endpoint> for an unknown user returns not found
        When I send a GET request to "<path>" on the cattle home BFF
        Then the cattle home BFF responds with status 404

        Examples:
            | endpoint        | path                                                 |
            | the user        | /api/users/00000000-0000-4000-8000-000000000000      |
            | the user's CPHs | /api/users/00000000-0000-4000-8000-000000000000/cphs |

    Scenario: A user ID that isn't a valid ID is rejected
        When I send a GET request to "/api/users/not-a-uuid" on the cattle home BFF
        Then the cattle home BFF responds with status 400

    Scenario: Create a new user
        Given a new ID is saved as "userId" for the cattle home BFF
        When I send a POST request to "/api/users" on the cattle home BFF with:
            """
            {
              "sub": "{userId}",
              "email": "lis-journey-tests+{userId}@example.com",
              "given_name": "Journey",
              "family_name": "Tester"
            }
            """
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.subject" is "{userId}"
        And the cattle home BFF response field "data.email" is "lis-journey-tests+{userId}@example.com"
        And the cattle home BFF response field "data.first_name" is "Journey"
        And the cattle home BFF response field "data.last_name" is "Tester"
        When I send a GET request to "/api/users/{userId}" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.subject" is "{userId}"

    Scenario: Refresh an existing user
        When I send a POST request to "/api/users" on the cattle home BFF with:
            """
            {
              "sub": "3a6f0e9b-fc47-4537-b904-8b98a88a67fe",
              "email": "defralivestock+oakfield@gmail.com",
              "given_name": "Oakfield",
              "family_name": "Farmer"
            }
            """
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.subject" is "3a6f0e9b-fc47-4537-b904-8b98a88a67fe"
        And the cattle home BFF response field "data.cphs.0.cph" is "22/001/0001"

    Scenario Outline: Creating a user without <claim> is rejected
        Given a new ID is saved as "userId" for the cattle home BFF
        When I send a POST request to "/api/users" on the cattle home BFF with:
            """
            {
              <body>
            }
            """
        Then the cattle home BFF responds with status 400

        Examples:
            | claim         | body                                                                                                |
            | a sub         | "email": "lis-journey-tests+{userId}@example.com", "given_name": "Journey", "family_name": "Tester" |
            | an email      | "sub": "{userId}", "given_name": "Journey", "family_name": "Tester"                                 |
            | a given name  | "sub": "{userId}", "email": "lis-journey-tests+{userId}@example.com", "family_name": "Tester"       |
            | a family name | "sub": "{userId}", "email": "lis-journey-tests+{userId}@example.com", "given_name": "Journey"       |

    # Checks what the BFF does today: it creates the user, though GET /api/users/{userId} rejects the
    # same sub with 400. The dev's change to align errors should make this a 400, so update it then
    Scenario: Creating a user with a sub that isn't a valid ID is accepted
        Given a new ID is saved as "userId" for the cattle home BFF
        When I send a POST request to "/api/users" on the cattle home BFF with:
            """
            {
              "sub": "not-a-uuid",
              "email": "lis-journey-tests+{userId}@example.com",
              "given_name": "Journey",
              "family_name": "Tester"
            }
            """
        Then the cattle home BFF responds with status 200

    Scenario: Creating a user with an email that belongs to another account is rejected
        Given a new ID is saved as "userId" for the cattle home BFF
        When I send a POST request to "/api/users" on the cattle home BFF with:
            """
            {
              "sub": "{userId}",
              "email": "defralivestock+oakfield@gmail.com",
              "given_name": "Journey",
              "family_name": "Tester"
            }
            """
        Then the cattle home BFF responds with status 409
