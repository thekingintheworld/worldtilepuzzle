import { BadRequestException } from '@nestjs/common';

const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const phonePattern = /^\+?\d{8,15}$/;

export function normalizeContact(rawContact: string): string {
  const contact = rawContact.trim();

  if (emailPattern.test(contact)) {
    return contact.toLowerCase();
  }

  const phone = contact.replace(/[\s()-]/g, '');
  if (phonePattern.test(phone)) {
    return phone;
  }

  throw new BadRequestException('Contact must be a valid email or phone number');
}
