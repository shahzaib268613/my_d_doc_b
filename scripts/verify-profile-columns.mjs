import { Client } from 'pg'

const client = new Client({ connectionString: process.env.DATABASE_URL })
await client.connect()
const result = await client.query(`
  SELECT column_name
  FROM information_schema.columns
  WHERE table_schema = 'public' AND table_name = 'admin_profiles'
  ORDER BY column_name
`)
console.log(result.rows.map((row) => row.column_name).join(', '))
await client.end()
