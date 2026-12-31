import { expect } from '@playwright/test'
import { After, Given, Then, When } from '../fixtures/test.fixture'
import { CattleServiceClient } from '../features/support/api/cattle.api.client'
import {
  cattleApiFaultProxy,
  UpstreamMode
} from '../features/support/api/upstream.fault.proxy'
import {
  CallResult,
  callThroughProxy,
  callUntilCircuitOpens,
  UpstreamOperation
} from '../features/support/api/upstream.calls'

// Steps for cattle.home.bff.upstream.resilience.feature. These two values must match the settings
// given to lis-be4fe-cattle-home-faults in lis-dev's .tools/compose/journey-tests.yml
const cattleApiTimeoutMs = 2_000
const circuitBreakMs = 5_000

// Most calls it takes to open a circuit. The BFF opens a circuit after 5 failures in a row, or when
// failures outnumber successes once there have been 10 calls in 30 s, so 20 leaves plenty of room
const maxCallsToOpenCircuit = 20

const unknownUser = '00000000-0000-4000-8000-000000000000'

// Each operation has its own circuit and timeout in the BFF.
// upstreamCall is the call the BFF makes to the Cattle API, as the proxy sees it.
// The animal operations use data the BFF doesn't cache (see the feature), so every call reaches the Cattle API
const operations: Record<string, UpstreamOperation> = {
  'holding details': {
    method: 'GET',
    path: '/api/cphs/22/001/0001',
    upstreamCall: /^GET \/v1\/holdings\/\d+\/\d+\/\d+(\?|$)/
  },
  'search holdings': {
    method: 'GET',
    path: '/api/cphs?Search=Oakfield',
    upstreamCall: /^GET \/v1\/holdings(\?|$)/
  },
  // Not found, so a healthy call is a 404 passed back from the Cattle API
  'animal details': {
    method: 'GET',
    path: '/api/cattle/UK999999999999',
    upstreamCall: /^GET \/v1\/cattle\/[^/?]+/
  },
  // A holding with no cattle, so a healthy call is an empty list
  'animals on a holding': {
    method: 'GET',
    path: '/api/cphs/99/999/9999/cattle',
    upstreamCall: /^GET \/v1\/holdings\/[^?]+\/cattle/
  },
  // Not found, so a healthy call is a 404 passed back from the Cattle API
  'user lookup': {
    method: 'GET',
    path: `/api/users/${unknownUser}`,
    upstreamCall: /^GET \/v1\/users\/[^/?]+$/
  },
  // Shares the user lookup's circuit and Cattle API call
  "user's CPHs": {
    method: 'GET',
    path: `/api/users/${unknownUser}/cphs`,
    upstreamCall: /^GET \/v1\/users\/[^/?]+$/
  },
  'create or refresh user': {
    method: 'POST',
    path: '/api/users',
    body: JSON.stringify({
      sub: '00000000-0000-4000-8000-000000000001',
      email: 'lis-journey-tests@example.com',
      given_name: 'FirstName',
      family_name: 'LastName'
    }),
    upstreamCall: /^POST \/v1\/users(\?|$)/
  }
}

// The operations with a circuit of their own, called once while healthy before each scenario
const operationsWithOwnCircuit = Object.keys(operations).filter(
  (name) => name !== "user's CPHs"
)

// The last call made by the steps below. Scenarios in the feature run one at a time
let lastCall: CallResult & { name: string } = {
  name: '',
  elapsedMs: 0,
  reachedUpstream: false
}

function operation(name: string) {
  const found = operations[name]
  if (!found) {
    throw new Error(`No operation called "${name}" in the BFF resilience steps`)
  }
  return found
}

async function callOperation(client: CattleServiceClient, name: string) {
  lastCall = {
    name,
    ...(await callThroughProxy(client, cattleApiFaultProxy, operation(name)))
  }
}

function wait(ms: number) {
  return new Promise((resolve) => setTimeout(resolve, ms))
}

// Frees the proxy's port, as the next scenario may run in another worker
After({ tags: '@bffupstreamresilience' }, async () => {
  await cattleApiFaultProxy.stop()
})

// Starts the proxy, waits out any break left by the previous scenario, then calls every
// operation once while healthy, so each circuit is closed before the scenario starts
Given(
  'every circuit on the cattle home BFF is closed',
  async ({ cattleHomeBffClient }) => {
    await cattleApiFaultProxy.start()
    cattleApiFaultProxy.heal()
    await wait(circuitBreakMs + 1_000)

    // One at a time, because each check reads the status of the latest response
    const callHealthy = async (name: string) => {
      await callOperation(cattleHomeBffClient, name)
      expect(
        cattleHomeBffClient.status,
        `${name} should work before the scenario starts`
      ).toBeLessThan(500)
    }
    let calls = Promise.resolve()
    for (const name of operationsWithOwnCircuit) {
      calls = calls.then(() => callHealthy(name))
    }
    await calls
  }
)

// The fault is recorded in the report, so each result can be read with the fault that caused it
Given(
  'the Cattle API for {string} is {string}',
  ({ $testInfo }, name: string, mode: UpstreamMode) => {
    cattleApiFaultProxy.setMode(mode, operation(name).upstreamCall)
    $testInfo.annotations.push({
      type: 'fault',
      description: `${name}: ${mode}`
    })
  }
)

When(
  'I call {string} on the cattle home BFF',
  async ({ cattleHomeBffClient }, name: string) => {
    await callOperation(cattleHomeBffClient, name)
  }
)

// Records how many failed calls opened the circuit
When(
  'I call {string} on the cattle home BFF until its circuit opens',
  async ({ cattleHomeBffClient, $testInfo }, name: string) => {
    const result = await callUntilCircuitOpens(
      cattleHomeBffClient,
      cattleApiFaultProxy,
      operation(name),
      maxCallsToOpenCircuit
    )
    lastCall = { name, ...result.lastCall }
    $testInfo.annotations.push({
      type: 'circuit',
      description: `${name}: the circuit opened after ${result.failedCalls} failed calls`
    })
  }
)

When(
  'I send {int} GET requests to {string} on the cattle home BFF',
  async ({ cattleHomeBffClient }, count: number, path: string) => {
    let requests = Promise.resolve()
    for (let sent = 0; sent < count; sent++) {
      requests = requests.then(() => cattleHomeBffClient.send('GET', path))
    }
    await requests
  }
)

When('I wait for the cattle home BFF circuit break to end', async () => {
  await wait(circuitBreakMs + 1_000)
})

Then('the call reached the Cattle API', () => {
  expect(lastCall.reachedUpstream, lastCall.name).toBe(true)
})

Then('the call did not reach the Cattle API', () => {
  expect(lastCall.reachedUpstream, lastCall.name).toBe(false)
})

// A healthy call passes back whatever the Cattle API answered, including a 404
Then(
  'the cattle home BFF response is not a server error',
  ({ cattleHomeBffClient }) => {
    expect(cattleHomeBffClient.status).toBeLessThan(500)
  }
)

Then(
  'the cattle home BFF answers within {int} second(s)',
  ({ cattleHomeBffClient }, seconds: number) => {
    expect(
      lastCall.elapsedMs,
      `The cattle home BFF answered ${cattleHomeBffClient.status}`
    ).toBeLessThan(seconds * 1_000)
  }
)

// How long it took is also recorded in the report
Then(
  'the cattle home BFF gives up after about its timeout',
  ({ cattleHomeBffClient, $testInfo }) => {
    $testInfo.annotations.push({
      type: 'timeout',
      description: `${lastCall.name}: answered ${cattleHomeBffClient.status} after ${lastCall.elapsedMs} ms`
    })
    expect(lastCall.elapsedMs).toBeGreaterThanOrEqual(cattleApiTimeoutMs - 250)
    expect(lastCall.elapsedMs).toBeLessThan(cattleApiTimeoutMs + 3_000)
  }
)

// The latest call to the Cattle API carried the request ID the test sent to the BFF
Then(
  'the Cattle API received the request ID sent to the cattle home BFF',
  ({ cattleHomeBffClient }) => {
    const requestIds = cattleApiFaultProxy.requestIdsOf(
      operation(lastCall.name).upstreamCall
    )
    expect(cattleHomeBffClient.lastRequestId).toBeDefined()
    expect(requestIds.at(-1)).toBe(cattleHomeBffClient.lastRequestId)
  }
)
