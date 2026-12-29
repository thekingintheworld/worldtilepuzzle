import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import dataSource from './data-source.js';
import * as bcrypt from 'bcryptjs';
import { Repository } from 'typeorm';

import { normalizeContact } from '../auth/auth.utils.js';
import { User, UserRole } from '../auth/entities/user.entity.js';

export async function ensureAdmin(
  users: Pick<Repository<User>, 'findOne' | 'create' | 'save'>,
  rawContact: string,
  password: string,
): Promise<'created' | 'exists'> {
  const contact = normalizeContact(rawContact);
  const existing = await users.findOne({ where: { contact } });
  if (existing) return 'exists';

  const user = users.create({
    contact,
    passwordHash: await bcrypt.hash(password, 12),
    role: UserRole.ADMIN,
  });
  await users.save(user);
  return 'created';
}

async function seed(): Promise<void> {
  const contact = process.env.ADMIN_CONTACT;
  const password = process.env.ADMIN_PASSWORD;
  if (!contact || !password) {
    throw new Error('ADMIN_CONTACT and ADMIN_PASSWORD must be configured');
  }

  await dataSource.initialize();

  try {
    const result = await ensureAdmin(dataSource.getRepository(User), contact, password);
    console.log(result === 'created' ? 'Admin seed complete.' : 'Admin account already exists; no changes made.');
  } finally {
    await dataSource.destroy();
  }
}

const currentFile = fileURLToPath(import.meta.url);
const invokedFile = process.argv[1] ? resolve(process.argv[1]) : undefined;

if (invokedFile === currentFile) {
  seed().catch((error: unknown) => {
    console.error('Seed failed:', error instanceof Error ? error.message : 'Unknown error');
    process.exitCode = 1;
  });
}
