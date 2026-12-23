# LREG-925: POST /v1/registrations checks the bundle's shape, puts it on the lis_cattle_registration_bundle queue
# and returns 200 straight away. A worker stores the bundle, builds and stores one CTSWeb Birth request,
# sends it and stores the receipt. Part two (LREG-926, polling CTS for the results) is a separate story.
#
# Local only (@localonly): the queue is only in lis-dev. Nothing here is stored, so it can use any holding.
#
# Where the rest of LREG-925 is tested:
# - Valid bundle is stored as submitted, and a calf whose ear tag is taken is turned down (CTWS192):
#   register.a.cattle.birth.sending.feature
# - Nothing about CTS: since lis-api-cattle 0.64.0 CTS is a black box whose answer changes no status and
#   isn't returned (dev, 22 Dec 2026). The CTS status and send failure features were deleted then.
#
# Not tested yet, so we don't forget:
# - Messages that keep failing go to the dead-letter queue after 5 attempts, logged with the correlation ID.
#   Not practical: with the 300s visibility timeout it takes about 25 minutes. Left to the dev's tests.
# - With two or more API instances each bundle is processed exactly once, and a redelivered message doesn't
#   create a second bundle or CTS submission. Needs several instances or a redelivered message. Left to the dev's tests.
# - The message is deleted only after the receipt is stored. The queue was empty after the run (24 Nov 2026),
#   but the order can't be seen from outside. Left to the dev's tests.
# - The correlation ID is carried on the SQS message attribute. The worker's logs showed the request's ID
#   (24 Nov 2026), but the message itself wasn't inspected.
@localonly @api @cattleapi @registrationbundle @LREG-925 @timeout:60000
Feature: Cattle API - Registration bundle submission

    # A rejected bundle must never reach the queue, so this also checks it's never stored
    Scenario: A bundle with no animals is rejected and never stored
        When I send a registration bundle to the Cattle API with:
            """
            {
              "clientReference": "{clientReference}",
              "holding": { "cph": "22/001/0001" },
              "submittedBy": "lis-journey-tests",
              "animals": []
            }
            """
        Then the Cattle API rejects the registration bundle with the error "A registration bundle must contain at least one animal."
        And the bundle is never stored for holding "22/001/0001"

    Scenario: A bundle with a CPH in the wrong form is rejected
        When I send a registration bundle to the Cattle API with:
            """
            {
              "clientReference": "{clientReference}",
              "holding": { "cph": "22-001-0001" },
              "submittedBy": "lis-journey-tests",
              "animals": [
                {
                  "earTag": "UK100000000012",
                  "dateOfBirth": "2026-11-01",
                  "sex": "Female",
                  "breed": "HI",
                  "dam": { "type": "genetic", "geneticDamEarTag": "UK200000000007", "surrogateDamEarTag": "" }
                }
              ]
            }
            """
        Then the Cattle API rejects the registration bundle with the error "The holding CPH must be in the form nn/nnn/nnnn."

    # Another Cattle API in lis-dev (its journey-tests compose profile) whose queue doesn't exist.
    # Until 0.64.0 this was a 503. Since then it is a 500, and the README still says 503: asked the
    # dev on 22 Dec 2026 whether 503 is still meant, with no answer yet. Expects the 500 for now
    @cattleapi-port-8094
    Scenario: A bundle that can't be queued is refused with a 500 and never stored
        When I send a registration bundle to the Cattle API with:
            """
            {
              "clientReference": "{clientReference}",
              "holding": { "cph": "22/001/0001" },
              "submittedBy": "lis-journey-tests",
              "animals": [
                {
                  "earTag": "UK100000000012",
                  "dateOfBirth": "2026-11-01",
                  "sex": "Female",
                  "breed": "HI",
                  "dam": { "type": "genetic", "geneticDamEarTag": "UK200000000007", "surrogateDamEarTag": "" }
                }
              ]
            }
            """
        Then the Cattle API responds with status 500
        And the bundle is never stored for holding "22/001/0001"
