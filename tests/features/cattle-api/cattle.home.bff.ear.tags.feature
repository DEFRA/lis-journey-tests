# Ear tag endpoints of the cattle home BFF (lis-be4fe-cattle-home), which pass through to the
# Cattle API's ear tag endpoints (see cattle.api.ear.tags.feature):
#   GET /api/cphs/{cph}/ear-tags, with an optional status filter, e.g. ?status=NEW
#   GET /api/ear-tags/{tag}
# Local only (@localonly, skipped in CI and on CDP): the tags are seeded by bin/seed-local-eartags.sql,
# which Playwright's global setup runs before every local run. CDP dev has no seeded tags.
# Uses holding 22/099/0099 ("Empty Holding" in lis-fake-service), like the Cattle API ear tag tests:
#   UK324797100001-004 NEW, UK324797100011 CANCELLED, UK324797100012 USED, UK324797100013 DEAD
# UK324797100004 isn't checked here: the Cattle API "use" scenario marks it USED during the run.
# Lookups return { source, cached_until_utc, data }: "source" is "cattle-api" or "cache".
# Errors are only checked by status code, as they are what the BFF returns today. A later dev change
# will align the BFF's error responses, so their messages aren't checked until then.
@api @cattlehomebff @localonly
Feature: Cattle home BFF - Ear tags

    # Ear tags for a holding

    Scenario: Get every ear tag issued to a holding
        When I send a GET request to "/api/cphs/22/099/0099/ear-tags" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.length" is "7"
        And the cattle home BFF response contains "UK324797100001"
        And the cattle home BFF response contains "UK324797100013"

    Scenario Outline: Get a holding's <status> ear tags
        When I send a GET request to "/api/cphs/22/099/0099/ear-tags?status=<status>" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And every item in the cattle home BFF response field "data" has "status" equal to "<status>"
        And the cattle home BFF response contains "<earTag>"

        Examples:
            | status    | earTag         |
            | NEW       | UK324797100001 |
            | CANCELLED | UK324797100011 |
            | USED      | UK324797100012 |
            | DEAD      | UK324797100013 |

    Scenario: The status filter isn't case-sensitive
        When I send a GET request to "/api/cphs/22/099/0099/ear-tags?status=dead" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And every item in the cattle home BFF response field "data" has "status" equal to "DEAD"
        And the cattle home BFF response contains "UK324797100013"

    Scenario: An unknown ear tag status is rejected
        When I send a GET request to "/api/cphs/22/099/0099/ear-tags?status=LOST" on the cattle home BFF
        Then the cattle home BFF responds with status 400

    # 22/010/0010 is a holding in lis-fake-service that has no ear tags
    Scenario Outline: <case> has an empty list
        When I send a GET request to "/api/cphs/<cph>/ear-tags" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.length" is "0"

        Examples:
            | case                         | cph         |
            | A holding with no ear tags   | 22/010/0010 |
            | A holding that doesn't exist | 99/999/9999 |

    # Checks what the BFF does today: an invalid CPH gets an empty list, though GET /api/cphs/{cph}
    # rejects the same CPH with 400. The dev's change to align errors may make this a 400: update it then
    Scenario: Ear tags for an invalid CPH return an empty list
        When I send a GET request to "/api/cphs/2/099/0099/ear-tags" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.length" is "0"

    # Ear tag details

    Scenario Outline: Get a <status> ear tag
        When I send a GET request to "/api/ear-tags/<earTag>" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.tag" is "<earTag>"
        And the cattle home BFF response field "data.cph" is "22/099/0099"
        And the cattle home BFF response field "data.herd" is "324797"
        And the cattle home BFF response field "data.status" is "<status>"
        And the cattle home BFF response field "data.is_available" is "<isAvailable>"
        And the cattle home BFF response field "data.order_type" is "CONVENTIONAL"
        And the cattle home BFF response field "data.status_reason" is "<statusReason>"

        Examples:
            | status    | earTag         | isAvailable | statusReason |
            | NEW       | UK324797100001 | true        | null         |
            | CANCELLED | UK324797100011 | false       | Lost         |
            | USED      | UK324797100012 | false       | null         |
            | DEAD      | UK324797100013 | false       | null         |

    # Spaces in the tag are ignored and it isn't case-sensitive (%20 is a space)
    Scenario: Get an ear tag written with spaces and in lower case
        When I send a GET request to "/api/ear-tags/uk%20324797%20100002" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "data.tag" is "UK324797100002"

    # The first request may already be served from the cache by an earlier test or run,
    # so only the second one is checked
    Scenario: An ear tag looked up again comes from the cache
        When I send a GET request to "/api/ear-tags/UK324797100003" on the cattle home BFF
        And I send a GET request to "/api/ear-tags/UK324797100003" on the cattle home BFF
        Then the cattle home BFF responds with status 200
        And the cattle home BFF response field "source" is "cache"
        And the cattle home BFF response field "data.tag" is "UK324797100003"

    Scenario Outline: An ear tag that <case> is not found
        When I send a GET request to "/api/ear-tags/<earTag>" on the cattle home BFF
        Then the cattle home BFF responds with status 404

        Examples:
            | case               | earTag         |
            | was never issued   | UK999999999999 |
            | isn't an ear tag   | %C2%A3%24%25   |
