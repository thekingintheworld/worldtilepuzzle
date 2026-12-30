import * as bcrypt from 'bcryptjs';

import { ensureAdmin } from './seed.js';
import { User, UserRole } from '../auth/entities/user.entity.js';

describe('admin seed helper', () => {
  it('creates an admin with a hash and does not expose the password', async () => {
    const repository = {
      findOne: vi.fn().mockResolvedValue(undefined),
      create: vi.fn((value: Partial<User>) => value as User),
      save: vi.fn(async (value: User) => value),
    };

    const result = await ensureAdmin(repository, ' Admin@Example.com ', 'admin-password');
    const created = repository.create.mock.calls[0][0] as User;

    expect(result).toBe('created');
    expect(created.contact).toBe('admin@example.com');
    expect(created.role).toBe(UserRole.ADMIN);
    expect(created.passwordHash).not.toBe('admin-password');
    expect(await bcrypt.compare('admin-password', created.passwordHash)).toBe(true);
  });

  it('is idempotent and does not overwrite an existing account', async () => {
    const repository = {
      findOne: vi.fn().mockResolvedValue({ id: 1, role: UserRole.USER } as User),
      create: vi.fn(),
      save: vi.fn(),
    };

    await expect(ensureAdmin(repository, 'admin@example.com', 'new-password')).resolves.toBe('exists');
    expect(repository.create).not.toHaveBeenCalled();
    expect(repository.save).not.toHaveBeenCalled();
  });
});
