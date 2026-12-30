import { UserRole } from './entities/user.entity.js';

export interface SafeUser {
  id: number;
  contact: string;
  role: UserRole;
}

export interface AuthenticatedRequestUser extends SafeUser {}

export interface JwtPayload {
  sub: number;
  contact: string;
  role: UserRole;
}
