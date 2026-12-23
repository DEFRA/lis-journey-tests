import { expect } from '@playwright/test'
import { randomUUID } from 'node:crypto'
import { Given, Then, When } from '../fixtures/test.fixture'
import {
  CattleServiceClient,
  HttpMethod
} from '../features/support/api/cattle.api.client'

// Generic steps for the cattle BFFs: "register" for the cattle register BFF
// (lis-be4fe-cattle-register), "death" for the cattle death BFF (lis-be4fe-cattle-death)
// and "home" for the cattle home BFF (lis-be4fe-cattle-home).
// Register and death have the same submission endpoints. Requests and responses are handled by
// CattleServiceClient (tests/features/support/api/cattle.api.client.ts).
// A CPH such as "03/202/0021" goes straight into the path, as the BFFs take it as county/parish/holding.
// {submissionId} in a path or body is the ID saved by "I start a submission ..."

type BffClients = {
  cattleRegisterBffClient: CattleServiceClient
  cattleDeathBffClient: CattleServiceClient
  cattleHomeBffClient: CattleServiceClient
}

function bffClient(clients: BffClients, bff: string) {
  if (bff === 'register') {
    return clients.cattleRegisterBffClient
  }
  if (bff === 'death') {
    return clients.cattleDeathBffClient
  }
  if (bff === 'home') {
    return clients.cattleHomeBffClient
  }
  throw new Error(`No cattle BFF called "${bff}": use register, death or home`)
}

// Saves a new random ID as {name}, e.g. for a user that doesn't exist yet
Given(
  'a new ID is saved as {string} for the cattle {word} BFF',
  (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    name: string,
    bff: string
  ) => {
    const client = bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
      bff
    )
    client.saved[name] = randomUUID()
  }
)

When(
  'I send a {word} request to {string} on the cattle {word} BFF',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    method: string,
    path: string,
    bff: string
  ) => {
    await bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
      bff
    ).send(method as HttpMethod, path)
  }
)

// The JSON body goes in a doc string (""") under the step
When(
  'I send a {word} request to {string} on the cattle {word} BFF with:',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    method: string,
    path: string,
    bff: string,
    body: string
  ) => {
    await bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
      bff
    ).send(method as HttpMethod, path, { body })
  }
)

When(
  'I send a GET request to {string} on the cattle {word} BFF without the API key',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    path: string,
    bff: string
  ) => {
    await bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
      bff
    ).send('GET', path, { apiKey: 'missing' })
  }
)

When(
  'I send a GET request to {string} on the cattle {word} BFF with an invalid API key',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    path: string,
    bff: string
  ) => {
    await bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
      bff
    ).send('GET', path, { apiKey: 'invalid' })
  }
)

When(
  'I send a GET request to {string} on the cattle {word} BFF without a request ID',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    path: string,
    bff: string
  ) => {
    await bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
      bff
    ).send('GET', path, { withRequestId: false })
  }
)

When(
  'I send a GET request to {string} on the cattle {word} BFF without a user token',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    path: string,
    bff: string
  ) => {
    await bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
      bff
    ).send('GET', path, { withUserToken: false })
  }
)

// Starts a new draft, or continues the holding's existing one, and saves its ID as {submissionId}
When(
  'I start a submission for {string} on the cattle {word} BFF',
  async (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    cph: string,
    bff: string
  ) => {
    const client = bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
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
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    animalId: string,
    cph: string,
    bff: string,
    body: string
  ) => {
    const client = bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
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
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    bff: string,
    status: number
  ) => {
    expect(
      bffClient(
        { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
        bff
      ).status
    ).toBe(status)
  }
)

Then(
  'the cattle {word} BFF response contains {string}',
  (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    bff: string,
    text: string
  ) => {
    expect(
      bffClient(
        { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
        bff
      ).body
    ).toContain(text)
  }
)

Then(
  'the cattle {word} BFF response does not contain {string}',
  (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    bff: string,
    text: string
  ) => {
    expect(
      bffClient(
        { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
        bff
      ).body
    ).not.toContain(text)
  }
)

// Dots for nesting and numbers for list positions, e.g. "data.0.value" or "data.length".
// The expected value can use a saved value, e.g. "{submissionId}"
Then(
  'the cattle {word} BFF response field {string} is {string}',
  (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    bff: string,
    field: string,
    expected: string
  ) => {
    const client = bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
      bff
    )
    expect(String(client.field(field))).toBe(client.fillSavedValues(expected))
  }
)

// Every item of a list in the response, e.g. "data", has the field given, e.g. "status" is "NEW".
// Fails on an empty list, so a filter that returns nothing can't pass by mistake
Then(
  'every item in the cattle {word} BFF response field {string} has {string} equal to {string}',
  (
    { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
    bff: string,
    listField: string,
    itemField: string,
    expected: string
  ) => {
    const client = bffClient(
      { cattleRegisterBffClient, cattleDeathBffClient, cattleHomeBffClient },
      bff
    )
    const items = client.field(listField) as Record<string, unknown>[]
    expect(items.length).toBeGreaterThan(0)
    for (const item of items) {
      expect(String(item[itemField])).toBe(expected)
    }
  }
)
