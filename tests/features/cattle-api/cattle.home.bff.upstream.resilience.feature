# Cattle home BFF to Cattle API resilience (LREG-508, part of LREG-496 PRR 1-D):
# each Cattle API operation the BFF calls has its own timeout and circuit breaker.
# Once a circuit opens, calls fail fast with 503 and don't reach the Cattle API; after the break one call is let through.
# Circuits (from the BFF README): one per operation, except that a user's CPHs share the user lookup circuit.
#
# Local only (@localonly): runs against another cattle home BFF in lis-dev, http://localhost:8097 (the
# @homebff-port tag), which calls the Cattle API through a fault proxy the tests start on port 3021
# (tests/features/support/api/upstream.fault.proxy.ts). The proxy passes calls on to lis-dev's Cattle API.
# That BFF is in lis-dev's journey-tests compose profile, so start lis-dev with:
# docker compose --profile journey-tests up -d
# Its timeouts (2 s) and circuit breaks (5 s) are short, so each scenario takes seconds. The steps expect
# these values.
# Its scenarios run one at a time (the @lock tag), because the proxy uses one port and every scenario shares
# the BFF's circuits. They aren't retried (@retries:0), because a retry would start with the circuits the
# failed attempt left behind.
# If Windows Firewall asks about Node.js, allow it on private networks, or lis-dev can't reach the proxy.
#
# The BFF keeps cattle lookups in its cache for 5 minutes, and a cached lookup never reaches the Cattle API.
# Results with no data aren't cached, so the animal operations use an unknown ear tag (404) and a holding
# with no cattle (an empty list). Holding and user lookups aren't cached.
#
# Not tested here:
# - The default timeouts (60 s each in the BFF's appsettings.json): these tests shorten them to run.
# - Logging of circuit changes: checked by hand in the BFF's logs (docker logs lis-dev-lis-be4fe-cattle-home-faults-1).
# - What the keeper sees in the cattle home app (9-A): waiting on the UCD design.
# @mode:default keeps the scenarios in order, and one failing scenario doesn't skip the rest
@localonly @api @bffupstreamresilience @homebff-port-8097 @lock:home-bff-upstream-faults @LREG-508 @mode:default @retries:0 @timeout:180000
Feature: Cattle home BFF - Cattle API resilience

    Background: Every circuit starts closed
        Given every circuit on the cattle home BFF is closed

    Scenario Outline: <operation> - repeated dropped connections open the circuit
        Given the Cattle API for "<operation>" is "dropping connections"
        When I call "<operation>" on the cattle home BFF until its circuit opens
        Then the cattle home BFF responds with status 503
        And the cattle home BFF answers within 1 second

        Examples:
            | operation              |
            | holding details        |
            | search holdings        |
            | animal details         |
            | animals on a holding   |
            | user lookup            |
            | create or refresh user |

    Scenario Outline: <operation> - a Cattle API that doesn't answer times out with 503
        Given the Cattle API for "<operation>" is "not answering"
        When I call "<operation>" on the cattle home BFF
        Then the call reached the Cattle API
        And the cattle home BFF responds with status 503
        And the cattle home BFF gives up after about its timeout

        Examples:
            | operation              |
            | holding details        |
            | search holdings        |
            | animal details         |
            | animals on a holding   |
            | user lookup            |
            | create or refresh user |

    Scenario Outline: <operation> - repeated timeouts open the circuit
        Given the Cattle API for "<operation>" is "not answering"
        When I call "<operation>" on the cattle home BFF until its circuit opens
        Then the cattle home BFF responds with status 503
        And the cattle home BFF answers within 1 second

        Examples:
            | operation       |
            | holding details |
            | animal details  |

    # Only the user calls treat a 503 from the Cattle API as the service being unavailable; the other
    # statuses here are what the BFF returns for an error response it doesn't handle
    Scenario Outline: <operation> - a <upstreamStatus> from the Cattle API is passed back as <status>
        Given the Cattle API for "<operation>" is "returning <upstreamStatus>"
        When I call "<operation>" on the cattle home BFF
        Then the call reached the Cattle API
        And the cattle home BFF responds with status <status>

        Examples:
            | operation              | upstreamStatus | status |
            | holding details        | 503            | 500    |
            | search holdings        | 503            | 500    |
            | animal details         | 503            | 500    |
            | animals on a holding   | 503            | 500    |
            | user lookup            | 503            | 503    |
            | create or refresh user | 503            | 503    |
            | holding details        | 504            | 500    |
            | animal details         | 504            | 500    |
            | user lookup            | 504            | 500    |

    Scenario Outline: <operation> - repeated 503s from the Cattle API open the circuit
        Given the Cattle API for "<operation>" is "returning 503"
        When I call "<operation>" on the cattle home BFF until its circuit opens
        Then the cattle home BFF responds with status 503

        Examples:
            | operation       |
            | holding details |
            | animal details  |

    Scenario Outline: <operation> - the circuit closes after the break when the Cattle API is healthy again
        Given the Cattle API for "<operation>" is "dropping connections"
        And I call "<operation>" on the cattle home BFF until its circuit opens
        And the Cattle API for "<operation>" is "healthy"
        When I wait for the cattle home BFF circuit break to end
        And I call "<operation>" on the cattle home BFF
        Then the call reached the Cattle API
        And the cattle home BFF response is not a server error
        When I call "<operation>" on the cattle home BFF
        Then the call reached the Cattle API

        Examples:
            | operation              |
            | holding details        |
            | search holdings        |
            | animal details         |
            | animals on a holding   |
            | user lookup            |
            | create or refresh user |

    # After the break one call is let through; when it fails the circuit opens again
    Scenario Outline: <operation> - the circuit opens again after the break when the Cattle API is still failing
        Given the Cattle API for "<operation>" is "dropping connections"
        And I call "<operation>" on the cattle home BFF until its circuit opens
        When I wait for the cattle home BFF circuit break to end
        And I call "<operation>" on the cattle home BFF
        Then the call reached the Cattle API
        When I call "<operation>" on the cattle home BFF
        Then the call did not reach the Cattle API
        And the cattle home BFF responds with status 503

        Examples:
            | operation            |
            | holding details      |
            | animal details       |
            | animals on a holding |
            | user lookup          |

    Scenario Outline: <open> circuit open - <other> still reaches the Cattle API
        Given the Cattle API for "<open>" is "dropping connections"
        And I call "<open>" on the cattle home BFF until its circuit opens
        When I call "<other>" on the cattle home BFF
        Then the call reached the Cattle API
        And the cattle home BFF response is not a server error

        Examples:
            | open                   | other                  |
            | holding details        | search holdings        |
            | holding details        | animals on a holding   |
            | animal details         | animals on a holding   |
            | animals on a holding   | holding details        |
            | user lookup            | create or refresh user |
            | create or refresh user | user lookup            |
            | user lookup            | holding details        |

    # Getting a user's CPHs uses the user lookup, so it shares that circuit
    Scenario: User lookup circuit open - a user's CPHs fail fast too
        Given the Cattle API for "user lookup" is "dropping connections"
        And I call "user lookup" on the cattle home BFF until its circuit opens
        When I call "user's CPHs" on the cattle home BFF
        Then the call did not reach the Cattle API
        And the cattle home BFF responds with status 503
        And the cattle home BFF answers within 1 second

    # Normal errors are passed back and don't stop the next valid request
    Scenario Outline: <operation> - repeated 404 responses don't open the circuit
        When I send 10 GET requests to "<errorPath>" on the cattle home BFF
        Then the cattle home BFF responds with status 404
        When I call "<operation>" on the cattle home BFF
        Then the call reached the Cattle API
        And the cattle home BFF response is not a server error

        Examples:
            | operation       | errorPath                                       |
            | holding details | /api/cphs/99/999/9999                           |
            | user lookup     | /api/users/00000000-0000-4000-8000-000000000000 |

    # The request ID the cattle home app sends is passed on, so a request can be followed through the logs
    Scenario Outline: <operation> - the request ID is passed on to the Cattle API
        When I call "<operation>" on the cattle home BFF
        Then the call reached the Cattle API
        And the Cattle API received the request ID sent to the cattle home BFF

        Examples:
            | operation              |
            | holding details        |
            | search holdings        |
            | animal details         |
            | animals on a holding   |
            | user lookup            |
            | create or refresh user |
