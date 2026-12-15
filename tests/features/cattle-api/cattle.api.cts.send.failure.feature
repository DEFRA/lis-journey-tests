# LREG-925: if CTS can't be reached when a bundle is sent, the bundle is marked as errored and never looks as if
# it was sent. The API tries CTS 3 times (about 3 seconds), then marks the bundle "error" with no receipt.
# The story left "errored or left for retry" as a decision; this checks the current behaviour (errored).
#
# On hold (@fixme) until the real CTS is connected (agreed 15 Dec 2026). Then ask the devs the questions below,
# update the test to match, and remove @fixme:
# - Is a bundle marked errored for good after 3 failed tries, with no later retry?
# - Should its animals stay "submitted"?
# - Will GET /v1/holdings/{cph}/bundles return the reason it failed?
#
# Local only (@localonly): runs against another Cattle API in lis-dev that can't reach CTS,
# http://localhost:8093 (the @cattleapi-port tag). It is in lis-dev's journey-tests compose profile, so start
# lis-dev with: docker compose --profile journey-tests up -d
# Sends from 22/007/0007, as no test counts its cattle. A hook deletes the holding's stored births first
# (@sendsbirths, see cattle.birth.sending.steps.ts).
# The receipt isn't in the API response, so to check it by hand, look in lis-dev's Postgres that cts_receipt_number and
# cts_sent_at are empty for this bundle.
@fixme @localonly @api @cattleapi @ctssendfailure @cattleapi-port-8093 @sendsbirths @holding-22-007-0007 @LREG-925 @timeout:120000
Feature: Cattle API - CTS send failure

    Scenario: A bundle that can't be sent to CTS is marked as errored
        When I send a registration bundle to the Cattle API with:
            """
            {
              "clientReference": "{clientReference}",
              "holding": { "cph": "22/007/0007" },
              "submittedBy": "lis-journey-tests",
              "animals": [
                {
                  "earTag": "UK324792100099",
                  "dateOfBirth": "2026-11-01",
                  "sex": "Female",
                  "breed": "HI",
                  "dam": { "type": "genetic", "geneticDamEarTag": "UK200000000018", "surrogateDamEarTag": "" }
                }
              ]
            }
            """
        Then the Cattle API accepts the registration bundle
        When the Cattle API has finished processing the bundle for holding "22/007/0007"
        Then the bundle status is "error"
