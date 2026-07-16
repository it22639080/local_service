import { Test, TestingModule } from '@nestjs/testing';
import { AppController } from './app.controller';
import { AppService } from './app.service';

describe('AppController', () => {
  let appController: AppController;

  beforeEach(async () => {
    const app: TestingModule = await Test.createTestingModule({
      controllers: [AppController],
      providers: [AppService],
    }).compile();

    appController = app.get<AppController>(AppController);
  });

  describe('health', () => {
    it('should return the API health payload', () => {
      const health = appController.getHealth();

      expect(health.message).toBe('Request successful');
      expect(health.data.status).toBe('ok');
      expect(health.data.service).toBe('fixmate-backend');
    });
  });
});
