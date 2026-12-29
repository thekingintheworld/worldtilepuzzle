import { validate } from 'class-validator';

import { LoginDto, RegisterDto } from './dto/auth.dto.js';

describe('authentication DTOs', () => {
  it('rejects missing and short registration fields', async () => {
    const dto = Object.assign(new RegisterDto(), {
      contact: '',
      password: '123',
      confirmPassword: '123',
    });

    const errors = await validate(dto);
    expect(errors.length).toBeGreaterThan(0);
  });

  it('accepts the fields required by login', async () => {
    const dto = Object.assign(new LoginDto(), {
      contact: 'user@example.com',
      password: 'secret1',
    });

    expect(await validate(dto)).toHaveLength(0);
  });
});
