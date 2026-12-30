import { ConflictException, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';

import { AuthService } from './auth.service.js';
import { User, UserRole } from './entities/user.entity.js';

describe('AuthService', () => {
  const makeService = () => {
    const repository = {
      findOne: vi.fn(),
      create: vi.fn((value: Partial<User>) => value as User),
      save: vi.fn(async (value: User) =>
        Object.assign(
          { id: 1, createdAt: new Date(), updatedAt: new Date() },
          value,
        ) as User,
      ),
    };
    const signAsync = vi.fn().mockResolvedValue('test-token');
    const jwt = { signAsync } as unknown as JwtService;
    const config = {
      get: vi.fn((key: string) => (key === 'JWT_SECRET' ? 'test-secret' : undefined)),
    } as unknown as ConfigService;

    return {
      service: new AuthService(repository as never, jwt, config),
      repository,
      signAsync,
    };
  };

  it('registers a user with a hash and the default user role', async () => {
    const { service, repository } = makeService();
    repository.findOne.mockResolvedValue(undefined);

    const result = await service.register({
      contact: ' Sokha@Email.com ',
      password: 'secret1',
      confirmPassword: 'secret1',
    });

    const created = repository.create.mock.calls[0][0] as User;
    expect(created.contact).toBe('sokha@email.com');
    expect(created.role).toBe(UserRole.USER);
    expect(created.passwordHash).not.toBe('secret1');
    expect(await bcrypt.compare('secret1', created.passwordHash)).toBe(true);
    expect(result.user).toEqual({ id: 1, contact: 'sokha@email.com', role: UserRole.USER });
    expect(result.user).not.toHaveProperty('passwordHash');
  });

  it('rejects duplicate registration', async () => {
    const { service, repository } = makeService();
    repository.findOne.mockResolvedValue({ id: 1 } as User);

    await expect(
      service.register({
        contact: 'sokha@email.com',
        password: 'secret1',
        confirmPassword: 'secret1',
      }),
    ).rejects.toBeInstanceOf(ConflictException);
    expect(repository.save).not.toHaveBeenCalled();
  });

  it('logs in with a valid password and returns a token', async () => {
    const { service, repository, signAsync } = makeService();
    repository.findOne.mockResolvedValue({
      id: 4,
      contact: '+85512345678',
      passwordHash: await bcrypt.hash('secret1', 4),
      role: UserRole.USER,
    } as User);

    const result = await service.login({ contact: '+855 12 345 678', password: 'secret1' });

    expect(result.accessToken).toBe('test-token');
    expect(result.user).toEqual({ id: 4, contact: '+85512345678', role: UserRole.USER });
    expect(result.user).not.toHaveProperty('passwordHash');
    expect(signAsync).toHaveBeenCalledWith({
      sub: 4,
      contact: '+85512345678',
      role: UserRole.USER,
    });
  });

  it('rejects invalid credentials', async () => {
    const { service, repository } = makeService();
    repository.findOne.mockResolvedValue(undefined);

    await expect(
      service.login({ contact: 'missing@example.com', password: 'secret1' }),
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });
});
