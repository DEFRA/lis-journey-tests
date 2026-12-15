import { Client } from 'pg'

// The Cattle API's Postgres in the local lis-dev stack (LIS_DEV_POSTGRES_URL in .env.docker).
// Local runs only: dev and CDP runs never touch a database
export async function withLisDevDatabase<T>(
  work: (client: Client) => Promise<T>
): Promise<T> {
  const connectionString = process.env.LIS_DEV_POSTGRES_URL
  if (!connectionString) {
    throw new Error(
      'LIS_DEV_POSTGRES_URL is not set: local runs read it from .env.docker'
    )
  }

  const client = new Client({ connectionString })
  await client.connect()
  try {
    return await work(client)
  } finally {
    await client.end()
  }
}
