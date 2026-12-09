import { Test } from '@nestjs/testing';
import { DataSource } from 'typeorm';
import { HealthController } from './health.controller.js';

describe('HealthController', () => {
  const query = vi.fn();
  let controller: HealthController;

  beforeEach(async () => {
    query.mockReset();
    const moduleRef = await Test.createTestingModule({
      controllers: [HealthController],
      providers: [{ provide: DataSource, useValue: { query } }],
    }).compile();
    controller = moduleRef.get(HealthController);
  });

  it('reports the database as connected when the query succeeds', async () => {
    query.mockResolvedValue([{ '?column?': 1 }]);
    const result = await controller.check();
    expect(result.status).toBe('ok');
    expect(result.database).toBe('connected');
  });

  it('reports the database as disconnected when the query fails', async () => {
    query.mockRejectedValue(new Error('connection refused'));
    const result = await controller.check();
    expect(result.status).toBe('ok');
    expect(result.database).toBe('disconnected');
  });
});
