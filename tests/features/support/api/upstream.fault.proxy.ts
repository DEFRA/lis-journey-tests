import {
  createServer,
  request as forwardRequest,
  IncomingMessage,
  Server,
  ServerResponse
} from 'node:http'

// Sits between a service and the service it calls, so a scenario can make one operation fail,
// stop answering or recover, and count the calls that reach it. Two are used:
// - upstreamFaultProxy: between lis-dev's Cattle API on port 8092 and its fake service (which serves
//   KRDS, and CADS which no request calls any more). See cattle.api.upstream.resilience.feature
// - cattleApiFaultProxy: between lis-dev's cattle home BFF on port 8097 and its Cattle API.
//   See cattle.home.bff.upstream.resilience.feature

export type UpstreamMode =
  | 'healthy'
  | 'dropping connections'
  | 'returning 503'
  | 'returning 504'
  | 'not answering'

export class UpstreamFaultProxy {
  private server?: Server
  private fault?: { mode: UpstreamMode; calls: RegExp }
  private stalled: ServerResponse[] = []
  private readonly received: { call: string; requestId?: string }[] = []

  constructor(
    private readonly port: number,
    private readonly target: URL
  ) {}

  async start() {
    if (this.server) {
      return
    }
    const server = createServer((req, res) => this.handle(req, res))
    // So the proxy doesn't keep the test worker running once the tests finish
    server.unref()
    await new Promise<void>((resolve, reject) => {
      server.once('error', reject)
      server.listen(this.port, resolve)
    })
    this.server = server
  }

  async stop() {
    const server = this.server
    if (!server) {
      return
    }
    this.server = undefined
    this.heal()
    await new Promise((resolve) => {
      server.close(resolve)
      // The calling service keeps connections open, which would stop the server closing
      server.closeAllConnections()
    })
  }

  // Calls are matched as "METHOD /path?query", e.g. "GET /krds/api/v2/user-accounts/00000000-0000-4000-8000-000000000000".
  // Matching calls get the fault; every other call is passed through to the target
  setMode(mode: UpstreamMode, calls: RegExp) {
    this.releaseStalledCalls()
    this.fault = mode === 'healthy' ? undefined : { mode, calls }
  }

  heal() {
    this.setMode('healthy', /.*/)
  }

  // How many calls matching the pattern have reached the proxy since it started
  callsTo(calls: RegExp) {
    return this.received.filter(({ call }) => calls.test(call)).length
  }

  // The x-cdp-request-id of each call matching the pattern, oldest first
  requestIdsOf(calls: RegExp) {
    return this.received
      .filter(({ call }) => calls.test(call))
      .map(({ requestId }) => requestId)
  }

  private handle(req: IncomingMessage, res: ServerResponse) {
    const call = `${req.method} ${req.url}`
    const requestId = req.headers['x-cdp-request-id']
    this.received.push({
      call,
      requestId: Array.isArray(requestId) ? requestId[0] : requestId
    })

    if (this.fault?.calls.test(call)) {
      if (this.fault.mode === 'not answering') {
        this.stalled.push(res)
      } else if (this.fault.mode === 'dropping connections') {
        res.socket?.destroy()
      } else {
        res.writeHead(this.fault.mode === 'returning 504' ? 504 : 503).end()
      }
      return
    }

    const upstream = forwardRequest(
      {
        hostname: this.target.hostname,
        port: this.target.port,
        path: req.url,
        method: req.method,
        headers: { ...req.headers, host: this.target.host }
      },
      (upstreamRes) => {
        res.writeHead(upstreamRes.statusCode ?? 502, upstreamRes.headers)
        upstreamRes.pipe(res)
      }
    )
    upstream.on('error', () => res.writeHead(502).end())
    req.pipe(upstream)
  }

  // Closes calls left waiting, so the calling service isn't left holding connections open
  private releaseStalledCalls() {
    for (const res of this.stalled) {
      res.socket?.destroy()
    }
    this.stalled = []
  }
}

export const upstreamFaultProxy = new UpstreamFaultProxy(
  Number(process.env.UPSTREAM_FAULT_PROXY_PORT ?? 3020),
  new URL(process.env.LIS_FAKE_SERVICE_URL ?? 'http://localhost:3010')
)

// Passes calls on to lis-dev's Cattle API, which runs on the host on port 8091
export const cattleApiFaultProxy = new UpstreamFaultProxy(
  Number(process.env.CATTLE_API_FAULT_PROXY_PORT ?? 3021),
  new URL('http://localhost:8091')
)
