import { CattleServiceClient } from './cattle.api.client'
import { UpstreamFaultProxy } from './upstream.fault.proxy'

// Shared by the resilience steps for the Cattle API (its CADS and KRDS calls go through
// upstreamFaultProxy) and the cattle home BFF (its Cattle API calls go through cattleApiFaultProxy)

export type UpstreamOperation = {
  method: 'GET' | 'POST'
  path: string
  body?: string
  // The call the service makes to its upstream, as the proxy sees it
  upstreamCall: RegExp
}

export type CallResult = { elapsedMs: number; reachedUpstream: boolean }

export async function callThroughProxy(
  client: CattleServiceClient,
  proxy: UpstreamFaultProxy,
  { method, path, body, upstreamCall }: UpstreamOperation
): Promise<CallResult> {
  const callsBefore = proxy.callsTo(upstreamCall)
  const startedAt = Date.now()
  await client.send(method, path, { body })
  return {
    elapsedMs: Date.now() - startedAt,
    reachedUpstream: proxy.callsTo(upstreamCall) > callsBefore
  }
}

// Calls until a call is answered 503 without reaching the upstream, which shows the circuit is open.
// Both are needed: on 26 Nov 2026 a call now and then never arrived at the proxy and timed out with a 500
// instead. Returns the last call and how many failed calls came before the circuit opened
export async function callUntilCircuitOpens(
  client: CattleServiceClient,
  proxy: UpstreamFaultProxy,
  operation: UpstreamOperation,
  maxCalls: number,
  calls = 1
): Promise<{ lastCall: CallResult; failedCalls: number }> {
  const lastCall = await callThroughProxy(client, proxy, operation)
  if (!lastCall.reachedUpstream && client.status === 503) {
    return { lastCall, failedCalls: calls - 1 }
  }
  if (calls === maxCalls) {
    throw new Error(
      `${operation.method} ${operation.path}: the circuit was still closed after ${maxCalls} failed calls`
    )
  }
  return callUntilCircuitOpens(client, proxy, operation, maxCalls, calls + 1)
}
