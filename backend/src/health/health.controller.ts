import { Controller, Get } from '@nestjs/common';
import { DataSource } from 'typeorm';

@Controller('health')
export class HealthController {
  constructor(private readonly dataSource: DataSource) {}

  // GET /api/health — used by the frontend to check the connection
  @Get()
  async check() {
    let database = 'disconnected';
    try {
      await this.dataSource.query('SELECT 1');
      database = 'connected';
    } catch {
      // database is unreachable; report it instead of crashing
    }
    return { status: 'ok', database, time: new Date().toISOString() };
  }
}
