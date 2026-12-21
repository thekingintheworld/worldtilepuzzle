import { fileURLToPath } from 'node:url';
import { loadEnvFile } from 'node:process';
import { join } from 'node:path';
import { DataSource } from 'typeorm';

// Load the backend environment regardless of the directory used to run the CLI.
loadEnvFile(fileURLToPath(new URL('../../.env', import.meta.url)));

const databasePort = Number(process.env.DB_PORT ?? '5432');

if (!Number.isInteger(databasePort) || databasePort <= 0) {
  throw new Error('DB_PORT must be a positive integer');
}

const dataSource = new DataSource({
  type: 'postgres',
  host: process.env.DB_HOST ?? 'localhost',
  port: databasePort,
  username: process.env.DB_USERNAME ?? 'postgres',
  password: process.env.DB_PASSWORD ?? 'postgres',
  database: process.env.DB_NAME ?? 'worldtilepuzzle_db',
  synchronize: false,
  entities: [join(fileURLToPath(new URL('.', import.meta.url)), '../**/*.entity.{js,ts}')],
  migrations: [join(fileURLToPath(new URL('.', import.meta.url)), 'migrations/*.{js,ts}')],
});

export default dataSource;
