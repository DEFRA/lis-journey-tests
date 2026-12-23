# Endpoints of the cattle death BFF (lis-be4fe-cattle-death), which the report a cattle death
# journey uses to keep a draft report for a holding and to look up the animals on it.
# Locally the BFF runs in the lis-dev stack on port 8086 (LIS_CATTLE_DEATH_BFF_BASE_URL).
# The drafts are on holding 03/202/0021, which the death journeys don't use, so they can't clash
# with the browser scenarios on 22/001/0001. The death BFF keeps its own drafts, so they can't clash
# with the register BFF's drafts on the same holding either.
# The animal lookups only read data, so they use 22/001/0001 and its cattle from lis-dev's fake service.
# Drafts are kept per user, from the user token the tests send with every request (see
# cattle.api.client.ts). It is always the same test user, so a holding has one test draft at a
# time and the scenarios run one after another (@mode:default).
# Unlike @mode:serial, a failing scenario doesn't skip the ones after it, as none depends on another.
# Each animal saved is deleted when its test ends. The draft itself stays (there is no endpoint
# to delete it) and is continued by the next run.
# The animals are saved as the death journey saves them: one data item per answer, dates as ISO dates
# with the type DATEONLY (the BFF rejects DATE with a 400).
# Not tested yet:
# - Sending a report (POST /submission/{cph}/{id}): ask the dev what it sends and what it returns
#   locally, as the BFF has no downstream service set up for it.
# - The ear tag endpoints (/data/{cph}/ear-tags/...): they are for registering births, and the death
#   journey doesn't use them.
# @deathbff rather than @cattledeathbff, which the chromium-cattle-death project (/@cattledeath/) would pick up
@api @deathbff @dev @mode:default
Feature: Cattle death BFF - Submissions and animals on a holding

    Scenario: The health check responds without an API key
        When I send a GET request to "/health" on the cattle death BFF without the API key
        Then the cattle death BFF responds with status 200

    Scenario: A request without the API key is rejected
        When I send a GET request to "/submission/03/202/0021" on the cattle death BFF without the API key
        Then the cattle death BFF responds with status 401

    Scenario: A request with an invalid API key is rejected
        When I send a GET request to "/submission/03/202/0021" on the cattle death BFF with an invalid API key
        Then the cattle death BFF responds with status 401

    Scenario: A submission request without a user token is rejected
        When I send a GET request to "/submission/03/202/0021" on the cattle death BFF without a user token
        Then the cattle death BFF responds with status 401

    Scenario: A request without a request ID is rejected
        When I send a GET request to "/submission/03/202/0021" on the cattle death BFF without a request ID
        Then the cattle death BFF responds with status 400
        And the cattle death BFF response contains "x-cdp-request-id"

    Scenario: List the death reports for a holding
        When I send a GET request to "/submission/03/202/0021" on the cattle death BFF
        Then the cattle death BFF responds with status 200
        And the cattle death BFF response contains "submissions"

    Scenario: Starting a death report again continues the same draft
        Given I start a submission for "03/202/0021" on the cattle death BFF
        When I send a GET request to "/submission/03/202/0021/start" on the cattle death BFF
        Then the cattle death BFF responds with status 200
        And the cattle death BFF response field "submission-id" is "{submissionId}"

    Scenario: Get a started death report
        Given I start a submission for "03/202/0021" on the cattle death BFF
        When I send a GET request to "/submission/03/202/0021/{submissionId}" on the cattle death BFF
        Then the cattle death BFF responds with status 200
        And the cattle death BFF response field "submission-id" is "{submissionId}"

    Scenario: A saved registered animal's death can be read back
        Given I start a submission for "03/202/0021" on the cattle death BFF
        And I save animal "UK324798100001" to the submission for "03/202/0021" on the cattle death BFF with:
            """
            {
              "status": "COMPLETE",
              "data": [
                { "key": "isRegistered", "value": "yes", "type": "STRING" },
                { "key": "earTagNumber", "value": "UK324798100001", "type": "STRING" },
                { "key": "dateOfDeath", "value": "2026-01-01", "type": "DATEONLY" }
              ]
            }
            """
        When I send a GET request to "/submission/03/202/0021/{submissionId}/UK324798100001" on the cattle death BFF
        Then the cattle death BFF responds with status 200
        And the cattle death BFF response field "animal-id" is "UK324798100001"
        # The death journey saves the status as COMPLETE, and the BFF gives it back in lower case
        And the cattle death BFF response field "status" is "complete"
        And the cattle death BFF response field "data.0.key" is "isRegistered"
        And the cattle death BFF response field "data.0.value" is "yes"
        And the cattle death BFF response field "data.2.key" is "dateOfDeath"
        And the cattle death BFF response field "data.2.value" is "2026-01-01"

    Scenario: A saved unregistered animal's death can be read back
        Given I start a submission for "03/202/0021" on the cattle death BFF
        And I save animal "UK324798100002" to the submission for "03/202/0021" on the cattle death BFF with:
            """
            {
              "status": "COMPLETE",
              "data": [
                { "key": "isRegistered", "value": "no", "type": "STRING" },
                { "key": "earTagNumber", "value": "UK324798100002", "type": "STRING" },
                { "key": "dateOfBirth", "value": "2025-02-11", "type": "DATEONLY" },
                { "key": "dateOfDeath", "value": "2026-01-01", "type": "DATEONLY" },
                { "key": "sex", "value": "male", "type": "STRING" },
                { "key": "breed", "value": "LIM", "type": "STRING" }
              ]
            }
            """
        When I send a GET request to "/submission/03/202/0021/{submissionId}/UK324798100002" on the cattle death BFF
        Then the cattle death BFF responds with status 200
        And the cattle death BFF response field "data.0.value" is "no"
        And the cattle death BFF response field "data.2.key" is "dateOfBirth"
        And the cattle death BFF response field "data.2.value" is "2025-02-11"
        And the cattle death BFF response field "data.4.value" is "male"
        And the cattle death BFF response field "data.5.value" is "LIM"

    Scenario: A saved animal is listed in the death report
        Given I start a submission for "03/202/0021" on the cattle death BFF
        And I save animal "UK324798100003" to the submission for "03/202/0021" on the cattle death BFF with:
            """
            {
              "status": "COMPLETE",
              "data": [{ "key": "dateOfDeath", "value": "2026-01-01", "type": "DATEONLY" }]
            }
            """
        When I send a GET request to "/submission/03/202/0021/{submissionId}" on the cattle death BFF
        Then the cattle death BFF responds with status 200
        And the cattle death BFF response contains "UK324798100003"

    Scenario: Updating a saved animal replaces its data
        Given I start a submission for "03/202/0021" on the cattle death BFF
        And I save animal "UK324798100004" to the submission for "03/202/0021" on the cattle death BFF with:
            """
            {
              "status": "COMPLETE",
              "data": [
                { "key": "isRegistered", "value": "yes", "type": "STRING" },
                { "key": "dateOfDeath", "value": "2026-01-01", "type": "DATEONLY" }
              ]
            }
            """
        When I send a PATCH request to "/submission/03/202/0021/{submissionId}/UK324798100004" on the cattle death BFF with:
            """
            {
              "status": "COMPLETE",
              "data": [{ "key": "dateOfDeath", "value": "2026-01-02", "type": "DATEONLY" }]
            }
            """
        Then the cattle death BFF responds with status 200
        When I send a GET request to "/submission/03/202/0021/{submissionId}/UK324798100004" on the cattle death BFF
        Then the cattle death BFF response field "data.0.key" is "dateOfDeath"
        And the cattle death BFF response field "data.0.value" is "2026-01-02"
        And the cattle death BFF response field "data.length" is "1"

    Scenario: A removed animal can no longer be read
        Given I start a submission for "03/202/0021" on the cattle death BFF
        And I save animal "UK324798100005" to the submission for "03/202/0021" on the cattle death BFF with:
            """
            {
              "status": "COMPLETE",
              "data": [{ "key": "dateOfDeath", "value": "2026-01-01", "type": "DATEONLY" }]
            }
            """
        When I send a DELETE request to "/submission/03/202/0021/{submissionId}/UK324798100005" on the cattle death BFF
        Then the cattle death BFF responds with status 200
        When I send a GET request to "/submission/03/202/0021/{submissionId}/UK324798100005" on the cattle death BFF
        Then the cattle death BFF responds with status 404

    Scenario: Saving an animal without a status is rejected
        Given I start a submission for "03/202/0021" on the cattle death BFF
        When I send a POST request to "/submission/03/202/0021/{submissionId}/UK324798100006" on the cattle death BFF with:
            """
            {
              "data": [{ "key": "dateOfDeath", "value": "2026-01-01", "type": "DATEONLY" }]
            }
            """
        Then the cattle death BFF responds with status 400

    Scenario: Getting an animal that isn't in the death report returns not found
        Given I start a submission for "03/202/0021" on the cattle death BFF
        When I send a GET request to "/submission/03/202/0021/{submissionId}/UK324798100010" on the cattle death BFF
        Then the cattle death BFF responds with status 404

    Scenario: Getting a death report that doesn't exist returns not found
        When I send a GET request to "/submission/03/202/0021/00000000-0000-0000-0000-000000000000" on the cattle death BFF
        Then the cattle death BFF responds with status 404

    Scenario: List the animals on a holding
        When I send a GET request to "/data/22/001/0001/animals" on the cattle death BFF
        Then the cattle death BFF responds with status 200
        And the cattle death BFF response field "cph" is "22/001/0001"
        And the cattle death BFF response contains "UK200000000001"

    Scenario: Get an animal on a holding by its ear tag
        When I send a GET request to "/data/22/001/0001/animals/UK200000000001" on the cattle death BFF
        Then the cattle death BFF responds with status 200
        And the cattle death BFF response field "eartag" is "UK200000000001"
        And the cattle death BFF response field "breed" is "Aberdeen Angus"
        And the cattle death BFF response field "breed-code" is "AA"
        And the cattle death BFF response field "date-of-birth" is "2023-02-01"
        And the cattle death BFF response field "sex" is "Male"

    Scenario: An ear tag in lower case is accepted
        When I send a GET request to "/data/22/001/0001/animals/uk200000000001" on the cattle death BFF
        Then the cattle death BFF responds with status 200
        And the cattle death BFF response field "eartag" is "UK200000000001"

    Scenario: An ear tag that isn't on the holding returns not found
        When I send a GET request to "/data/22/001/0001/animals/UK999999999999" on the cattle death BFF
        Then the cattle death BFF responds with status 404

    # The BFF's OpenAPI document says 404 for an unknown holding, but it passes on the Cattle API's
    # answer, which is an empty list (see cattle.api.cads.krds.feature)
    Scenario: An unknown holding has no animals
        When I send a GET request to "/data/99/999/9999/animals" on the cattle death BFF
        Then the cattle death BFF responds with status 200
        And the cattle death BFF response field "animals.length" is "0"

    Scenario: An invalid CPH is rejected
        When I send a GET request to "/data/2/001/0001/animals" on the cattle death BFF
        Then the cattle death BFF responds with status 400
