import dataSource from './data-source.js';

async function seed(): Promise<void> {
  await dataSource.initialize();

  try {
    // Seed data will be added by the Auth, Words, and Levels tasks.
    console.log('Seed complete: no seed data is configured yet.');
  } finally {
    await dataSource.destroy();
  }
}

seed().catch((error: unknown) => {
  console.error('Seed failed:', error instanceof Error ? error.message : 'Unknown error');
  process.exitCode = 1;
});
