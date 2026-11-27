import { expect } from '@playwright/test'
import { Then, When } from '../fixtures/test.fixture'
import {
  CattleServiceClient,
  HttpMethod
} from '../features/support/api/cattle.api.client'

// Generic steps for the cattle BFFs: "register" for the cattle register BFF
// (lis-be4fe-cattle-register) and "death" for the cattle death BFF (lis-be4fe-cattle-death).
// Both have the same submission endpoints. Requests and responses are handled by
// CattleServiceClient (tests/features/support/api/cattle.api.client.ts).
// A CPH such as "03/202/0021" goes straight into the path, as the BFFs take it as county/parish/holding.
// {submissionId} in a path or body is the ID saved by "I start a submission ..."

type BffClients = {
  cattleRegisterBffClient: CattleServiceClient
  cattleDeathBffClient: CattleServiceClient
}

function bffClient(clients: BffClients, bff: string) {
  if (bff === 'register') {
    return clients.cattleRegisterBffClient
  }
  if (bff === 'death') {
    return clients.cattleDeathBffClient
  }
  throw new Error(`No cattle BFF called "${bff}": use register or death`)
}

When(
  'I send a {word} request to {string} on the cattle {word} BFF',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient },
    method: string,
    path: string,
    bff: string
  ) => {
    await bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient },
      bff
    ).send(method as HttpMethod, path)
  }
)

// The JSON body goes in a doc string (""") under the step
When(
  'I send a {word} request to {string} on the cattle {word} BFF with:',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient },
    method: string,
    path: string,
    bff: string,
    body: string
  ) => {
    await bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient },
      bff
    ).send(method as HttpMethod, path, { body })
  }
)

When(
  'I send a GET request to {string} on the cattle {word} BFF without the API key',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient },
    path: string,
    bff: string
  ) => {
    await bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient },
      bff
    ).send('GET', path, { apiKey: 'missing' })
  }
)

When(
  'I send a GET request to {string} on the cattle {word} BFF with an invalid API key',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient },
    path: string,
    bff: string
  ) => {
    await bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient },
      bff
    ).send('GET', path, { apiKey: 'invalid' })
  }
)

When(
  'I send a GET request to {string} on the cattle {word} BFF without a request ID',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient },
    path: string,
    bff: string
  ) => {
    await bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient },
      bff
    ).send('GET', path, { withRequestId: false })
  }
)

// Starts a new draft, or continues the holding's existing one, and saves its ID as {submissionId}
When(
  'I start a submission for {string} on the cattle {word} BFF',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient },
    cph: string,
    bff: string
  ) => {
    const client = bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient },
      bff
    )
    await client.send('GET', `/submission/${cph}/start`)
    expect(client.status).toBe(200)
    client.saveField('submission-id', 'submissionId')
  }
)

// Saves an animal to the started draft. The animal is deleted again when the test ends
When(
  'I save animal {string} to the submission for {string} on the cattle {word} BFF with:',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient },
    animalId: string,
    cph: string,
    bff: string,
    body: string
  ) => {
    const client = bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient },
      bff
    )
    const path = `/submission/${cph}/{submissionId}/${animalId}`
    await client.send('POST', path, { body })
    expect(client.status).toBe(200)
    client.pathsToDelete.push(path)
  }
)

Then(
  'the cattle {word} BFF responds with status {int}',
  (
    { cattleRegisterBffClient, cattleDeathBffClient },
    bff: string,
    status: number
  ) => {
    expect(
      bffClient({ cattleRegisterBffClient, cattleDeathBffClient }, bff).status
    ).toBe(status)
  }
)

Then(
  'the cattle {word} BFF response contains {string}',
  (
    { cattleRegisterBffClient, cattleDeathBffClient },
    bff: string,
    text: string
  ) => {
    expect(
      bffClient({ cattleRegisterBffClient, cattleDeathBffClient }, bff).body
    ).toContain(text)
  }
)

// Dots for nesting and numbers for list positions, e.g. "data.0.value" or "animals.length".
// The expected value can use a saved value, e.g. "{submissionId}"
Then(
  'the cattle {word} BFF response field {string} is {string}',
  (
    { cattleRegisterBffClient, cattleDeathBffClient },
    bff: string,
    field: string,
    expected: string
  ) => {
    const client = bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient },
      bff
    )
    expect(String(client.field(field))).toBe(client.fillSavedValues(expected))
  }
)
