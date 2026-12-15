# CTS status flow (LREG-925 / LREG-926): a bundle sent to POST /v1/registrations goes on the
# lis_cattle_registration_bundle queue, is sent to CTS as a Birth request, and a poller records the outcome.
#
# Local only (@localonly): needs lis-dev's queue and its fake CTS, which accepts a fixed list of ear tags
# for each holding (data/fixtures/cts-unused-ear-tags.json in lis-fake-service).
# Sends from 22/006/0006, as no test counts its cattle, and a birth that CTS rejects is added to them.
# Its only cow, UK200000000017, is the dam. A hook deletes the holding's stored births before each scenario
# (@sendsbirths, see cattle.birth.sending.steps.ts), so the ear tags work on every run.
#
# UK123456789012 is a valid ear tag that was never issued, so CTS rejects it with CTWS111.
# Each run finds its own bundle by a unique client reference, as there is no API to delete one.
#
# LREG-926: these scenarios check each animal's status and error codes and the bundle's final status.
# Checked by hand on the run of 24 Nov 2026, as the API doesn't return them:
# - one CTS status call per bundle, not per animal (counted in the fake's logs)
# - a bundle can take several polls (the first poll logged "not ready yet", the second completed it)
# - completed_at and updated_at are set, and exactly one error row is stored per CTS error (Postgres)
# - a completed bundle isn't polled again (the API's logs)
#
# LREG-926 not tested yet, so we don't forget:
# - CTS unavailable while polling: the bundle is left unchanged, the failure is logged and the batch carries on.
#   The fake's outage setting also fails the first send, so the bundle never gets a receipt to poll with.
#   Asked the dev for a fake setting that only fails the status calls.
# - Animals missing from a response keep their status and a later poll updates them. The fake returned every
#   animal in one response. Asked the dev whether it can split them.
# - Bundles without a receipt are left alone, each bundle is polled by only one of several API instances, and
#   polling the same response twice changes nothing. Can't be set up through the API. Left to the dev's tests.
# @mode:default so the scenarios run one at a time, as the hook clears the holding before each one
@localonly @api @cattleapi @ctsstatus @sendsbirths @holding-22-006-0006 @LREG-925 @LREG-926 @mode:default @timeout:120000
Feature: Cattle API - CTS status

    Scenario: A bundle where CTS accepts every animal is complete
        When I send a registration bundle to the Cattle API with:
            """
            {
              "clientReference": "{clientReference}",
              "holding": { "cph": "22/006/0006" },
              "submittedBy": "lis-journey-tests",
              "animals": [
                {
                  "earTag": "UK324791100001",
                  "dateOfBirth": "2026-11-01",
                  "sex": "Female",
                  "breed": "HI",
                  "dam": { "type": "genetic", "geneticDamEarTag": "UK200000000017", "surrogateDamEarTag": "" }
                },
                {
                  "earTag": "UK324791100002",
                  "dateOfBirth": "2026-11-01",
                  "sex": "Male",
                  "breed": "HI",
                  "dam": { "type": "genetic", "geneticDamEarTag": "UK200000000017", "surrogateDamEarTag": "" }
                }
              ]
            }
            """
        Then the Cattle API accepts the registration bundle
        When the Cattle API has finished processing the bundle for holding "22/006/0006"
        Then the bundle status is "complete"
        And animal "UK324791100001" in the bundle has status "complete" with no errors
        And animal "UK324791100002" in the bundle has status "complete" with no errors

    Scenario: A bundle where CTS rejects one animal is complete with errors
        When I send a registration bundle to the Cattle API with:
            """
            {
              "clientReference": "{clientReference}",
              "holding": { "cph": "22/006/0006" },
              "submittedBy": "lis-journey-tests",
              "animals": [
                {
                  "earTag": "UK324791100003",
                  "dateOfBirth": "2026-11-01",
                  "sex": "Female",
                  "breed": "HI",
                  "dam": { "type": "genetic", "geneticDamEarTag": "UK200000000017", "surrogateDamEarTag": "" }
                },
                {
                  "earTag": "UK123456789012",
                  "dateOfBirth": "2026-11-01",
                  "sex": "Male",
                  "breed": "HI",
                  "dam": { "type": "genetic", "geneticDamEarTag": "UK200000000017", "surrogateDamEarTag": "" }
                }
              ]
            }
            """
        Then the Cattle API accepts the registration bundle
        When the Cattle API has finished processing the bundle for holding "22/006/0006"
        Then the bundle status is "complete_with_errors"
        And animal "UK324791100003" in the bundle has status "complete" with no errors
        And animal "UK123456789012" in the bundle has status "error" with error code "CTWS111"
