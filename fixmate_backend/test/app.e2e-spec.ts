import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types';
import { AppModule } from './../src/app.module';

interface HealthResponse {
  message: string;
  data: {
    status: string;
    service: string;
  };
}

describe('AppController (e2e)', () => {
  let app: INestApplication<App>;

  beforeEach(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    await app.init();
  });

  it('/health (GET)', () => {
    return request(app.getHttpServer())
      .get('/health')
      .expect(200)
      .expect((response) => {
        const body = response.body as unknown as HealthResponse;

        expect(body.message).toBe('Request successful');
        expect(body.data.status).toBe('ok');
        expect(body.data.service).toBe('fixmate-backend');
      });
  });

  afterEach(async () => {
    await app.close();
  });
});
