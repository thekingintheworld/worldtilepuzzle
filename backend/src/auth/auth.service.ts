import {
  BadRequestException,
  ConflictException,
  Injectable,
  InternalServerErrorException,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcryptjs';
import { Repository } from 'typeorm';
import { InjectRepository } from '@nestjs/typeorm';

import { LoginDto, RegisterDto } from './dto/auth.dto.js';
import { User, UserRole } from './entities/user.entity.js';
import { JwtPayload, SafeUser } from './auth.types.js';
import { normalizeContact } from './auth.utils.js';

const passwordRounds = 12;

@Injectable()
export class AuthService {
  constructor(
    @InjectRepository(User) private readonly users: Repository<User>,
    private readonly jwt: JwtService,
    private readonly config: ConfigService,
  ) {}

  async register(input: RegisterDto) {
    if (input.password !== input.confirmPassword) {
      throw new BadRequestException('Passwords do not match');
    }

    const contact = normalizeContact(input.contact);
    const existing = await this.users.findOne({ where: { contact } });
    if (existing) {
      throw new ConflictException('An account with this contact already exists');
    }

    const user = this.users.create({
      contact,
      passwordHash: await bcrypt.hash(input.password, passwordRounds),
      role: UserRole.USER,
    });

    try {
      const saved = await this.users.save(user);
      return this.issueToken(saved);
    } catch (error: unknown) {
      if (isUniqueViolation(error)) {
        throw new ConflictException('An account with this contact already exists');
      }
      throw error;
    }
  }

  async login(input: LoginDto) {
    const contact = normalizeContact(input.contact);
    const user = await this.users.findOne({
      where: { contact },
      select: {
        id: true,
        contact: true,
        passwordHash: true,
        role: true,
      },
    });

    if (!user || !(await bcrypt.compare(input.password, user.passwordHash))) {
      throw new UnauthorizedException('Invalid contact or password');
    }

    return this.issueToken(user);
  }

  async findById(id: number): Promise<SafeUser | null> {
    const user = await this.users.findOne({ where: { id } });
    return user ? this.toSafeUser(user) : null;
  }

  toSafeUser(user: User): SafeUser {
    return {
      id: user.id,
      contact: user.contact,
      role: user.role,
    };
  }

  private async issueToken(user: User) {
    if (!this.config.get<string>('JWT_SECRET')) {
      throw new InternalServerErrorException('JWT_SECRET is not configured');
    }

    const payload: JwtPayload = {
      sub: user.id,
      contact: user.contact,
      role: user.role,
    };

    return {
      accessToken: await this.jwt.signAsync(payload),
      user: this.toSafeUser(user),
    };
  }
}

function isUniqueViolation(error: unknown): boolean {
  return (
    typeof error === 'object' &&
    error !== null &&
    'code' in error &&
    error.code === '23505'
  );
}
