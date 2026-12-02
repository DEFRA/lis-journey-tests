import {
  createServer,
  request as forwardRequest,
  IncomingMessage,
  Server,
  ServerResponse
} from 'node:http'

// Sits between a local Cattle API and lis-dev's fake service (which serves both CADS and KRDS), so a
// scenario can make one upstream operation fail, stop answering or recover, and count the calls that
// reach it. The Cattle API is pointed at it with CadsApi__BaseUrl and KrdsApi__BaseUrl
// (see the run steps in cattle.api.upstream.resilience.feature).

export type UpstreamMode =
  'healthy' | 'dropping connections' | 'returning 503' | 'not answering'

const port = Number(process.env.UPSTREAM_FAULT_PROXY_PORT ?? 3020)
const fakeService = new URL(
  process.env.LIS_FAKE_SERVICE_URL ?? 'http://localhost:3010'
)

class UpstreamFaultProxy {
  private server?: Server
  private fault?: { mode: UpstreamMode; calls: RegExp }
  private stalled: ServerResponse[] = []
  private readonly received: string[] = []

  async start() {
    if (this.server) {
      return
    }
    const server = createServer((req, res) => this.handle(req, res))
    // So the proxy doesn't keep the test worker running once the tests finish
    server.unref()
    await new Promise<void>((resolve, reject) => {
      server.once('error', reject)
      server.listen(port, resolve)
    })
    this.server = server
  }

  // Calls are matched as "METHOD /path?query", e.g. "GET /cads/api/v1/bovine/animals/UK200000000001".
  // Matching calls get the fault; every other call is passed through to the fake service
  setMode(mode: UpstreamMode, calls: RegExp) {
    this.releaseStalledCalls()
    this.fault = mode === 'healthy' ? undefined : { mode, calls }
  }

  heal() {
    this.setMode('healthy', /.*/)
  }

  // How many calls matching the pattern have reached the proxy since it started
  callsTo(calls: RegExp) {
    return this.received.filter((call) => calls.test(call)).length
  }

  private handle(req: IncomingMessage, res: ServerResponse) {
    const call = `${req.method} ${req.url}`
    this.received.push(call)

    if (this.fault?.calls.test(call)) {
      if (this.fault.mode === 'not answering') {
        this.stalled.push(res)
      } else if (this.fault.mode === 'dropping connections') {
        res.socket?.destroy()
      } else {
        res.writeHead(503).end()
      }
      return
    }

    const upstream = forwardRequest(
      {
        hostname: fakeService.hostname,
        port: fakeService.port,
        path: req.url,
        method: req.method,
        headers: { ...req.headers, host: fakeService.host }
      },
      (upstreamRes) => {
        res.writeHead(upstreamRes.statusCode ?? 502, upstreamRes.headers)
        upstreamRes.pipe(res)
      }
    )
    upstream.on('error', () => res.writeHead(502).end())
    req.pipe(upstream)
  }

  // Closes calls left waiting, so the Cattle API isn't left holding connections open
  private releaseStalledCalls() {
    for (const res of this.stalled) {
      res.socket?.destroy()
    }
    this.stalled = []
  }
}

export const upstreamFaultProxy = new UpstreamFaultProxy()
