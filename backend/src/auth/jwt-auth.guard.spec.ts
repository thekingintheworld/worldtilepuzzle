import { ExecutionContext, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';

import { AuthService } from './auth.service.js';
import { JwtAuthGuard } from './jwt-auth.guard.js';
import { UserRole } from './entities/user.entity.js';

function contextFor(request: object): ExecutionContext {
  return {
    switchToHttp: () => ({ getRequest: () => request }),
  } as ExecutionContext;
}

describe('JwtAuthGuard', () => {
  it('rejects a missing token', async () => {
    const jwt = { verifyAsync: vi.fn() } as unknown as JwtService;
    const auth = { findById: vi.fn() } as unknown as AuthService;
    const guard = new JwtAuthGuard(jwt, auth);

    await expect(guard.canActivate(contextFor({ headers: {} }))).rejects.toBeInstanceOf(
      UnauthorizedException,
    );
  });

  it('rejects an invalid or expired token', async () => {
    const jwt = { verifyAsync: vi.fn().mockRejectedValue(new Error('expired')) } as unknown as JwtService;
    const auth = { findById: vi.fn() } as unknown as AuthService;
    const guard = new JwtAuthGuard(jwt, auth);

    await expect(
      guard.canActivate(contextFor({ headers: { authorization: 'Bearer expired-token' } })),
    ).rejects.toBeInstanceOf(UnauthorizedException);
  });

  it('loads the current user for a valid token', async () => {
    const jwt = { verifyAsync: vi.fn().mockResolvedValue({ sub: 7 }) } as unknown as JwtService;
    const auth = {
      findById: vi.fn().mockResolvedValue({ id: 7, contact: 'admin@example.com', role: UserRole.ADMIN }),
    } as unknown as AuthService;
    const request = { headers: { authorization: 'Bearer valid-token' } } as Record<string, unknown>;
    const guard = new JwtAuthGuard(jwt, auth);

    await expect(guard.canActivate(contextFor(request))).resolves.toBe(true);
    expect(request.user).toEqual({ id: 7, contact: 'admin@example.com', role: UserRole.ADMIN });
  });
});
