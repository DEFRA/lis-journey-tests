# CADS and KRDS resilience (LREG-509): each upstream operation has its own timeout and circuit breaker.
# Once a circuit opens, calls fail fast with 503 and don't reach the upstream; after the break one call is let through.
#
# A one-off check, skipped unless RUN_MANUAL_TESTS=true (@manual, see skipped.tests.hooks.ts, so it still shows in the runner as skipped). The fake service has no switch to make CADS or KRDS fail, so a
# second Cattle API is pointed at a fault proxy the tests start on port 3020
# (tests/features/support/api/upstream.fault.proxy.ts), which passes calls on to lis-dev's fake service on 3010.
# 1. In lis-dev/api/cattle/compose.override.yml (don't commit), under lis_cattle > environment:
#    - change CadsApi__BaseUrl to http://host.docker.internal:3020/cads/
#      and KrdsApi__BaseUrl to http://host.docker.internal:3020/krds/
#    - add, so each scenario takes seconds rather than minutes (the steps expect these values):
#      CadsApi__GetAnimalDetailsTimeout: "2000"      CadsApi__GetAnimalsOnHoldingTimeout: "2000"
#      KrdsApi__GetHoldingDetailsTimeout: "2000"     KrdsApi__SearchHoldingsTimeout: "2000"
#      KrdsApi__GetUserAccountTimeout: "2000"        KrdsApi__EnsureUserAccountTimeout: "2000"
#      CadsApi__CircuitBreakerDurationOfBreak: "5000"  KrdsApi__CircuitBreakerDurationOfBreak: "5000"
#      CadsApi__PageSize: "10" (so the 35 cattle on 22/001/0001 come back over 4 pages)
#    The other circuit breaker settings stay at their defaults.
# 2. In lis-dev/api/cattle run docker compose -f compose.override.yml up --build -d (the API is on port 3001).
# 3. Set LIS_CATTLE_API_BASE_URL=http://localhost:3001 in .env.dev and run:
#    $env:ENVIRONMENT="dev"; $env:RUN_MANUAL_TESTS="true"; npx bddgen; npx playwright test --grep "@upstreamresilience" --workers=1 --retries=0
#    One worker, because the proxy uses one port and every scenario shares the API's circuits; no retries,
#    because a retry would start with the circuits the failed attempt left behind.
#    If Windows Firewall asks about Node.js, allow it on private networks, or the API can't reach the proxy.
# 4. Run Remove-Item Env:RUN_MANUAL_TESTS, set LIS_CATTLE_API_BASE_URL back to http://localhost:8091, and in lis-dev/api/cattle run
#    git checkout -- compose.override.yml and docker compose -f compose.override.yml down -v.
#
# The proxy fails one operation's calls in one of three ways: dropping connections (no response), returning 503,
# or not answering. It counts the calls that reach it, which is how a scenario shows a call didn't reach the upstream.
# The number of failures it took to open a circuit, and the status each timeout gave, are recorded in the report
# (the test annotations), as the guide says both depend on the SDK and aren't agreed yet.
#
# Not tested yet:
# - Submission validation with CADS unavailable or its circuit open: it needs a stored bundle, and the guide only
#   says the validation results may change. Ask the dev what result to expect first.
# - Observability: checked by hand in the second API's logs (docker logs lis_cattle) during a run: failures and
#   circuit changes carry the request's correlation ID, and no credentials or personal data are logged.
# - Deployed settings on CDP, which may differ from the repository defaults and can't be faulted from the tests.
# @mode:default so one failing scenario doesn't skip the rest (--workers=1 above keeps them in order)
@manual @api @cattleapi @upstreamresilience @LREG-509 @mode:default @timeout:180000
Feature: Cattle API - CADS and KRDS resilience

    Background: Every circuit starts closed
        Given every upstream circuit on the Cattle API is closed

    Scenario Outline: <operation> - repeated upstream failures open the circuit
        Given the upstream for "<operation>" is "dropping connections"
        When I call "<operation>" until its circuit opens
        Then the Cattle API responds with status 503
        And the Cattle API answers within 1 second

        Examples:
            | operation                   |
            | CADS animal details         |
            | CADS animals on a holding   |
            | KRDS holding details        |
            | KRDS search holdings        |
            | KRDS user lookup            |
            | KRDS create or refresh user |

    # The consecutive-failure threshold (5) on its own (fixed in LREG-1017). Run these on their own: in the run steps
    # also add CadsApi__CircuitBreakerMinimumThroughput: "1000" and KrdsApi__CircuitBreakerMinimumThroughput: "1000",
    # so the failure ratio can't open the circuit first, and run with --grep "@LREG-1017".
    # Take the two settings out again before running the rest, which need the failure ratio
    @LREG-1017
    Scenario Outline: <operation> - 5 failures in a row open the circuit
        Given the upstream for "<operation>" is "dropping connections"
        When I call "<operation>" until its circuit opens
        Then the circuit opened after 5 failed calls
        And the Cattle API responds with status 503

        Examples:
            | operation                   |
            | CADS animal details         |
            | CADS animals on a holding   |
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
            | CADS animal details  |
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
            | CADS animal details         |
            | CADS animals on a holding   |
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
            | operation                 |
            | CADS animal details       |
            | CADS animals on a holding |
            | KRDS holding details      |
            | KRDS user lookup          |

    Scenario Outline: <open> circuit open - <other> still reaches its upstream
        Given the upstream for "<open>" is "dropping connections"
        And I call "<open>" until its circuit opens
        When I call "<other>" on the Cattle API
        Then the call reached the upstream
        And the Cattle API response is not a server error

        Examples:
            | open                        | other                       |
            | CADS animal details         | CADS animals on a holding   |
            | CADS animals on a holding   | CADS animal details         |
            | CADS animal details         | KRDS holding details        |
            | KRDS holding details        | KRDS search holdings        |
            | KRDS holding details        | CADS animals on a holding   |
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
            | CADS animal details         |
            | CADS animals on a holding   |
            | KRDS holding details        |
            | KRDS search holdings        |
            | KRDS user lookup            |
            | KRDS create or refresh user |

    # The timeout is per page, so a later page that doesn't answer times out on its own
    Scenario: CADS animals on a holding - a later page that doesn't answer times out
        Given the upstream stops answering after the first page of "CADS animals on a holding"
        When I call "CADS animals on a holding" on the Cattle API
        Then the Cattle API gives up after about the upstream timeout

    # The guide hasn't established whether timeouts count towards opening the circuit.
    # If this fails, send the dev the result: the circuit didn't open after repeated timeouts
    Scenario Outline: <operation> - repeated timeouts open the circuit
        Given the upstream for "<operation>" is "not answering"
        When I call "<operation>" until its circuit opens
        Then the Cattle API responds with status 503
        And the Cattle API answers within 1 second

        Examples:
            | operation            |
            | CADS animal details  |
            | KRDS holding details |

    # Normal errors are passed back and don't stop the next valid request
    Scenario Outline: <operation> - repeated <status> responses don't open the circuit
        When I send 10 GET requests to "<errorPath>" on the Cattle API
        Then the Cattle API responds with status <status>
        When I call "<operation>" on the Cattle API
        Then the call reached the upstream
        And the Cattle API response is not a server error

        Examples:
            | operation            | errorPath                 | status |
            | CADS animal details  | /v1/cattle/UK999999999999 | 404    |
            | KRDS holding details | /v1/holdings/99/999/9999  | 404    |
            | KRDS holding details | /v1/holdings/2/001/0001   | 400    |
            | KRDS user lookup     | /v1/users/not-a-uuid      | 400    |
