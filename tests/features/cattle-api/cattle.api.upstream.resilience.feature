# KRDS resilience (LREG-509): each upstream operation has its own timeout and circuit breaker.
# Once a circuit opens, calls fail fast with 503 and don't reach the upstream; after the break one call is let through.
#
# KRDS only: since lis-api-cattle 0.64.0 the API reads animals from its own database, never from CADS, so no
# request makes a CADS call any more. Its only CADS calls are the births, moves and deaths it posts from a queue,
# fire and forget, which no API response shows. The CADS scenarios were deleted then (22 Dec 2026).
#
# Local only (@localonly): runs against another Cattle API in lis-dev, http://localhost:8092 (the
# @cattleapi-port tag), which calls KRDS through a fault proxy the tests start on port 3020
# (tests/features/support/api/upstream.fault.proxy.ts). The proxy passes calls on to lis-dev's fake service.
# That API is in lis-dev's journey-tests compose profile, so start lis-dev with:
# docker compose --profile journey-tests up -d
# Its timeouts (2 s) and circuit breaks (5 s) are short, so each scenario takes seconds. The steps expect these values.
# Its scenarios run one at a time (the @lock tag), because the proxy uses one port and every scenario shares
# the API's circuits. They aren't retried (@retries:0), because a retry would start with the circuits the
# failed attempt left behind.
# If Windows Firewall asks about Node.js, allow it on private networks, or lis-dev can't reach the proxy.
#
# The proxy fails one operation's calls in one of three ways: dropping connections (no response), returning 503,
# or not answering. It counts the calls that reach it, which is how a scenario shows a call didn't reach the upstream.
# The number of failures it took to open a circuit, and the status each timeout gave, are recorded in the report
# (the test annotations), as the guide says both depend on the SDK and aren't agreed yet.
#
# Not tested yet:
# - Observability: checked by hand in the API's logs (docker logs lis-dev-lis-api-cattle-faults-1) during a run: failures and
#   circuit changes carry the request's correlation ID, and no credentials or personal data are logged.
# - Deployed settings on CDP, which may differ from the repository defaults and can't be faulted from the tests.
# @mode:default keeps the scenarios in order, and one failing scenario doesn't skip the rest
@localonly @api @cattleapi @upstreamresilience @cattleapi-port-8092 @lock:cattle-api-upstream-faults @LREG-509 @mode:default @retries:0 @timeout:180000
Feature: Cattle API - KRDS resilience

    Background: Every circuit starts closed
        Given every upstream circuit on the Cattle API is closed

    Scenario Outline: <operation> - repeated upstream failures open the circuit
        Given the upstream for "<operation>" is "dropping connections"
        When I call "<operation>" until its circuit opens
        Then the Cattle API responds with status 503
        And the Cattle API answers within 1 second

        Examples:
            | operation                   |
            | KRDS holding details        |
            | KRDS search holdings        |
            | KRDS user lookup            |
            | KRDS create or refresh user |

    # 5 failures in a row open a circuit (fixed in LREG-1017)
    @LREG-1017
    Scenario Outline: <operation> - 5 failures in a row open the circuit
        Given the upstream for "<operation>" is "dropping connections"
        When I call "<operation>" until its circuit opens
        Then the circuit opened after 5 failed calls
        And the Cattle API responds with status 503

        Examples:
            | operation                   |
            | KRDS holding details        |
            | KRDS search holdings        |
            | KRDS user lookup            |
            | KRDS create or refresh user |

    Scenario Outline: <operation> - repeated 503s from the upstream open the circuit
        Given the upstream for "<operation>" is "returning 503"
        When I call "<operation>" until its circuit opens
        Then the Cattle API responds with status 503

        Examples:
            | operation            |
            | KRDS holding details |

    Scenario Outline: <operation> - the circuit closes after the break when the upstream is healthy again
        Given the upstream for "<operation>" is "dropping connections"
        And I call "<operation>" until its circuit opens
        And the upstream for "<operation>" is "healthy"
        When I wait for the circuit break to end
        And I call "<operation>" on the Cattle API
        Then the call reached the upstream
        And the Cattle API response is not a server error
        When I call "<operation>" on the Cattle API
        Then the call reached the upstream

        Examples:
            | operation                   |
            | KRDS holding details        |
            | KRDS search holdings        |
            | KRDS user lookup            |
            | KRDS create or refresh user |

    # After the break one call is let through; when it fails the circuit opens again.
    # That call's own status is in the report: the guide doesn't say what a failed call returns
    Scenario Outline: <operation> - the circuit opens again after the break when the upstream is still failing
        Given the upstream for "<operation>" is "dropping connections"
        And I call "<operation>" until its circuit opens
        When I wait for the circuit break to end
        And I call "<operation>" on the Cattle API
        Then the call reached the upstream
        When I call "<operation>" on the Cattle API
        Then the call did not reach the upstream
        And the Cattle API responds with status 503

        Examples:
            | operation            |
            | KRDS holding details |
            | KRDS user lookup     |

    Scenario Outline: <open> circuit open - <other> still reaches its upstream
        Given the upstream for "<open>" is "dropping connections"
        And I call "<open>" until its circuit opens
        When I call "<other>" on the Cattle API
        Then the call reached the upstream
        And the Cattle API response is not a server error

        Examples:
            | open                        | other                       |
            | KRDS holding details        | KRDS search holdings        |
            | KRDS user lookup            | KRDS create or refresh user |
            | KRDS create or refresh user | KRDS user lookup            |

    # The status is recorded in the report rather than checked: the API has no timeout-to-status mapping yet
    Scenario Outline: <operation> - an upstream that doesn't answer times out
        Given the upstream for "<operation>" is "not answering"
        When I call "<operation>" on the Cattle API
        Then the call reached the upstream
        And the Cattle API gives up after about the upstream timeout

        Examples:
            | operation                   |
            | KRDS holding details        |
            | KRDS search holdings        |
            | KRDS user lookup            |
            | KRDS create or refresh user |

    # The guide hasn't established whether timeouts count towards opening the circuit.
    # If this fails, send the dev the result: the circuit didn't open after repeated timeouts
    Scenario Outline: <operation> - repeated timeouts open the circuit
        Given the upstream for "<operation>" is "not answering"
        When I call "<operation>" until its circuit opens
        Then the Cattle API responds with status 503
        And the Cattle API answers within 1 second

        Examples:
            | operation            |
            | KRDS holding details |

    # Normal errors are passed back and don't stop the next valid request
    Scenario Outline: <operation> - repeated <status> responses don't open the circuit
        When I send 10 GET requests to "<errorPath>" on the Cattle API
        Then the Cattle API responds with status <status>
        When I call "<operation>" on the Cattle API
        Then the call reached the upstream
        And the Cattle API response is not a server error

        Examples:
            | operation            | errorPath                | status |
            | KRDS holding details | /v1/holdings/99/999/9999 | 404    |
            | KRDS holding details | /v1/holdings/2/001/0001  | 400    |
            | KRDS user lookup     | /v1/users/not-a-uuid     | 400    |
