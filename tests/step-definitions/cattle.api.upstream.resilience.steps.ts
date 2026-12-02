import { expect } from '@playwright/test'
import { Given, Then, When } from '../fixtures/test.fixture'
import { CattleServiceClient } from '../features/support/api/cattle.api.client'
import {
  upstreamFaultProxy,
  UpstreamMode
} from '../features/support/api/upstream.fault.proxy'

// Steps for cattle.api.upstream.resilience.feature. These two values must match the settings
// given to the local Cattle API in the run steps at the top of that feature
const upstreamTimeoutMs = 2_000
const circuitBreakMs = 5_000

// Most calls it takes to open a circuit. Until LREG-1017 is fixed only the failure ratio opens circuits
// (the consecutive-failure threshold of 5 never applies): failures have to outnumber the successes in
// the last 30 s, and each scenario's setup adds successes (4 per holding list call, as it comes back in
// 4 pages), so it can take 15 or more failures. This can come down once LREG-1017 is fixed
const maxCallsToOpenCircuit = 50

type Operation = {
  method: 'GET' | 'POST'
  path: string
  body?: string
  // The call the Cattle API makes to lis-dev's fake service, as the proxy sees it
  upstreamCall: RegExp
}

// Each operation has its own circuit and timeout in the Cattle API
const operations: Record<string, Operation> = {
  'CADS animal details': {
    method: 'GET',
    path: '/v1/cattle/UK200000000001',
    upstreamCall: /^GET \/cads\/api\/v1\/bovine\/animals\/[^/?]+/
  },
  'CADS animals on a holding': {
    method: 'GET',
    path: '/v1/holdings/22/001/0001/cattle',
    upstreamCall: /^GET \/cads\/api\/v1\/bovine\/animals\?/
  },
  'KRDS holding details': {
    method: 'GET',
    path: '/v1/holdings/22/001/0001',
    upstreamCall: /^GET \/krds\/api\/v2\/holdings\/[^?]+/
  },
  'KRDS search holdings': {
    method: 'GET',
    path: '/v1/holdings?search=Oakfield',
    upstreamCall: /^GET \/krds\/api\/v2\/holdings(\?|$)/
  },
  // Not found in the fake, so a healthy call is a 404 passed back from KRDS
  'KRDS user lookup': {
    method: 'GET',
    path: '/v1/users/00000000-0000-4000-8000-000000000000',
    upstreamCall: /^GET \/krds\/api\/v2\/user-accounts\//
  },
  'KRDS create or refresh user': {
    method: 'POST',
    path: '/v1/users',
    body: JSON.stringify({
      sub: '00000000-0000-4000-8000-000000000001',
      email: 'lis-journey-tests@example.com',
      given_name: 'FirstName',
      family_name: 'LastName'
    }),
    upstreamCall: /^POST \/krds\/api\/v2\/user-accounts(\?|$)/
  }
}

// Every page after the first of the CADS holding list (pages start at 1; pageSize also contains "page")
const laterHoldingListPages =
  /^GET \/cads\/api\/v1\/bovine\/animals\?.*[?&]page=([2-9]|\d{2,})(&|$)/

// The last call made by the steps below, and how many failed calls the last circuit took to open.
// Scenarios in the feature run one at a time
let lastCall = { elapsedMs: 0, reachedUpstream: false }
let lastFailedCallsToOpen = 0

function operation(name: string) {
  const found = operations[name]
  if (!found) {
    throw new Error(`No operation called "${name}" in the resilience steps`)
  }
  return found
}

async function callOperation(client: CattleServiceClient, name: string) {
  const { method, path, body, upstreamCall } = operation(name)
  const callsBefore = upstreamFaultProxy.callsTo(upstreamCall)
  const startedAt = Date.now()
  await client.send(method, path, { body })
  lastCall = {
    elapsedMs: Date.now() - startedAt,
    reachedUpstream: upstreamFaultProxy.callsTo(upstreamCall) > callsBefore
  }
}

// Calls until a call is answered 503 without reaching the upstream, which shows the circuit is open.
// Both are needed: on 26 Nov 2026 a call now and then never arrived at the proxy and timed out with a 500
// instead. Returns how many failed calls came before the circuit opened
async function callUntilCircuitOpens(
  client: CattleServiceClient,
  name: string,
  calls = 1
): Promise<number> {
  await callOperation(client, name)
  if (!lastCall.reachedUpstream && client.status === 503) {
    return calls - 1
  }
  if (calls === maxCallsToOpenCircuit) {
    throw new Error(
      `${name}: the circuit was still closed after ${maxCallsToOpenCircuit} failed calls`
    )
  }
  return callUntilCircuitOpens(client, name, calls + 1)
}

function wait(ms: number) {
  return new Promise((resolve) => setTimeout(resolve, ms))
}

// Starts the proxy, waits out any break left by the previous scenario, then calls every
// operation once while healthy, so each circuit is closed before the scenario starts
Given(
  'every upstream circuit on the Cattle API is closed',
  async ({ cattleApiClient }) => {
    await upstreamFaultProxy.start()
    upstreamFaultProxy.heal()
    await wait(circuitBreakMs + 1_000)

    // One at a time, because each check reads the status of the latest response
    const callHealthy = async (name: string) => {
      await callOperation(cattleApiClient, name)
      expect(
        cattleApiClient.status,
        `${name} should work before the scenario starts`
      ).toBeLessThan(500)
    }
    let calls = Promise.resolve()
    for (const name of Object.keys(operations)) {
      calls = calls.then(() => callHealthy(name))
    }
    await calls
  }
)

// The fault is recorded in the report, so each result can be read with the fault that caused it
Given(
  'the upstream for {string} is {string}',
  ({ $testInfo }, name: string, mode: UpstreamMode) => {
    upstreamFaultProxy.setMode(mode, operation(name).upstreamCall)
    $testInfo.annotations.push({
      type: 'fault',
      description: `${name}: ${mode}`
    })
  }
)

Given(
  'the upstream stops answering after the first page of {string}',
  ({ $testInfo }, name: string) => {
    expect(name).toBe('CADS animals on a holding')
    upstreamFaultProxy.setMode('not answering', laterHoldingListPages)
    $testInfo.annotations.push({
      type: 'fault',
      description: `${name}: not answering from page 2`
    })
  }
)

When(
  'I call {string} on the Cattle API',
  async ({ cattleApiClient }, name: string) => {
    await callOperation(cattleApiClient, name)
  }
)

// Records how many failed calls opened the circuit, as the guide says it depends on the SDK
When(
  'I call {string} until its circuit opens',
  async ({ cattleApiClient, $testInfo }, name: string) => {
    const failedCalls = await callUntilCircuitOpens(cattleApiClient, name)
    lastFailedCallsToOpen = failedCalls
    $testInfo.annotations.push({
      type: 'circuit',
      description: `${name}: the circuit opened after ${failedCalls} failed calls`
    })
  }
)

Then(
  'the circuit opened after {int} failed calls',
  ({ cattleApiClient }, calls: number) => {
    expect(
      lastFailedCallsToOpen,
      `Failed calls before the circuit opened (the last answer was ${cattleApiClient.status})`
    ).toBe(calls)
  }
)

When(
  'I send {int} GET requests to {string} on the Cattle API',
  async ({ cattleApiClient }, count: number, path: string) => {
    let requests = Promise.resolve()
    for (let sent = 0; sent < count; sent++) {
      requests = requests.then(() => cattleApiClient.send('GET', path))
    }
    await requests
  }
)

When('I wait for the circuit break to end', async () => {
  await wait(circuitBreakMs + 1_000)
})

Then('the call reached the upstream', () => {
  expect(lastCall.reachedUpstream).toBe(true)
})

Then('the call did not reach the upstream', () => {
  expect(lastCall.reachedUpstream).toBe(false)
})

// A healthy call passes back whatever the upstream answered, including a 404
Then('the Cattle API response is not a server error', ({ cattleApiClient }) => {
  expect(cattleApiClient.status).toBeLessThan(500)
})

Then(
  'the Cattle API answers within {int} second(s)',
  ({ cattleApiClient }, seconds: number) => {
    expect(
      lastCall.elapsedMs,
      `The Cattle API answered ${cattleApiClient.status}`
    ).toBeLessThan(seconds * 1_000)
  }
)

// The guide doesn't say what status a timeout gives, so it is recorded, not checked
Then(
  'the Cattle API gives up after about the upstream timeout',
  ({ cattleApiClient, $testInfo }) => {
    $testInfo.annotations.push({
      type: 'timeout',
      description: `Answered ${cattleApiClient.status} after ${lastCall.elapsedMs} ms`
    })
    expect(lastCall.elapsedMs).toBeGreaterThanOrEqual(upstreamTimeoutMs - 250)
    expect(lastCall.elapsedMs).toBeLessThan(upstreamTimeoutMs + 3_000)
  }
)
