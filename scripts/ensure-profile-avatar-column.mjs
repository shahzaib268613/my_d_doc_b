import { Client } from 'pg'

const sql = `
ALTER TABLE "admin_profiles"
ADD COLUMN IF NOT EXISTS "avatar_url" text;
`

const client = new Client({ connectionString: process.env.DATABASE_URL })
await client.connect()
await client.query(sql)
console.log('Ready: admin_profiles.avatar_url')
await client.end()
