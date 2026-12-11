# Ear tag endpoints, which read the Cattle API's own database (eartag.eartag).
# Local only (@localonly, skipped in CI and on CDP): the tags are seeded by bin/seed-local-eartags.sql,
# which Playwright's global setup runs before every local run. CDP dev has no seeded tags.
# Uses holding 22/099/0099 ("Empty Holding" in lis-fake-service), which no other test uses:
#   UK324797100001-003 NEW, UK324797100004 NEW (marked USED below on every run),
#   UK324797100011 CANCELLED, UK324797100012 USED, UK324797100013 DEAD
# The seed resets UK324797100004 to NEW at the start of every run, so the "use" scenario passes once
# per run: if it fails after marking the tag used, its retry gets 409 until the next run
@api @cattleapi @localonly
Feature: Cattle API - Ear tags

    Scenario: Get every ear tag issued to a holding
        When I send a GET request to "/v1/holdings/22/099/0099/ear-tags" on the Cattle API
        Then the Cattle API responds with status 200
        And the Cattle API response has 7 items
        And the Cattle API response contains "UK324797100001"
        And the Cattle API response contains "UK324797100013"

    Scenario Outline: Get a holding's <status> ear tags
        When I send a GET request to "/v1/holdings/22/099/0099/ear-tags?status=<status>" on the Cattle API
        Then the Cattle API responds with status 200
        And every item in the Cattle API response has "status" equal to "<status>"
        And the Cattle API response contains "<earTag>"

        Examples:
            | status    | earTag         |
            | NEW       | UK324797100001 |
            | CANCELLED | UK324797100011 |
            | USED      | UK324797100012 |
            | DEAD      | UK324797100013 |

    Scenario: An unknown ear tag status is rejected
        When I send a GET request to "/v1/holdings/22/099/0099/ear-tags?status=LOST" on the Cattle API
        Then the Cattle API responds with status 400 and the response contains "Unknown ear tag status"

    # 22/010/0010 is a holding in lis-fake-service that has no ear tags
    Scenario: A holding with no ear tags has an empty list
        When I send a GET request to "/v1/holdings/22/010/0010/ear-tags" on the Cattle API
        Then the Cattle API responds with status 200
        And the Cattle API response has 0 items

    Scenario Outline: Get a <status> ear tag
        When I send a GET request to "/v1/ear-tags/<earTag>" on the Cattle API
        Then the Cattle API responds with status 200
        And the Cattle API response field "tag" is "<earTag>"
        And the Cattle API response field "cph" is "22/099/0099"
        And the Cattle API response field "status" is "<status>"
        And the Cattle API response field "isAvailable" is "<isAvailable>"

        Examples:
            | status    | earTag         | isAvailable |
            | NEW       | UK324797100001 | true        |
            | CANCELLED | UK324797100011 | false       |
            | USED      | UK324797100012 | false       |
            | DEAD      | UK324797100013 | false       |

    # Spaces in the tag are ignored and it isn't case-sensitive (%20 is a space)
    Scenario: Get an ear tag written with spaces and in lower case
        When I send a GET request to "/v1/ear-tags/uk%20324797%20100002" on the Cattle API
        Then the Cattle API responds with status 200
        And the Cattle API response field "tag" is "UK324797100002"

    Scenario: An ear tag that was never issued is not found
        When I send a GET request to "/v1/ear-tags/UK999999999999" on the Cattle API
        Then the Cattle API responds with status 404

    # Allocating a tag to an animal moves it from NEW to USED, and only a NEW tag can be used
    Scenario: Mark a new ear tag as used
        When I send a POST request to "/v1/ear-tags/UK324797100004/use" on the Cattle API with:
            """
            { "changedBy": "journey-tests" }
            """
        Then the Cattle API responds with status 200
        And the Cattle API response field "status" is "USED"
        And the Cattle API response field "isAvailable" is "false"
        And the Cattle API response field "statusChangedBy" is "journey-tests"
        When I send a POST request to "/v1/ear-tags/UK324797100004/use" on the Cattle API with:
            """
            { "changedBy": "journey-tests" }
            """
        Then the Cattle API responds with status 409

    Scenario Outline: A <status> ear tag can't be marked as used
        When I send a POST request to "/v1/ear-tags/<earTag>/use" on the Cattle API with:
            """
            { "changedBy": "journey-tests" }
            """
        Then the Cattle API responds with status 409

        Examples:
            | status    | earTag         |
            | CANCELLED | UK324797100011 |
            | USED      | UK324797100012 |
            | DEAD      | UK324797100013 |

    Scenario: An ear tag that was never issued can't be marked as used
        When I send a POST request to "/v1/ear-tags/UK999999999999/use" on the Cattle API with:
            """
            { "changedBy": "journey-tests" }
            """
        Then the Cattle API responds with status 404

    Scenario: Marking an ear tag as used without saying who changed it is rejected
        When I send a POST request to "/v1/ear-tags/UK324797100001/use" on the Cattle API with:
            """
            {}
            """
        Then the Cattle API responds with status 400 and the response contains "ChangedBy is required"
