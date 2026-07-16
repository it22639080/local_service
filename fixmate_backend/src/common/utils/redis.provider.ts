import { Provider } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import Redis from 'ioredis';

export const REDIS_CLIENT = Symbol('REDIS_CLIENT');

export const redisClientProvider: Provider = {
  provide: REDIS_CLIENT,
  inject: [ConfigService],
  useFactory: (configService: ConfigService) =>
    new Redis(configService.getOrThrow<string>('redis.url'), {
      lazyConnect: true,
      maxRetriesPerRequest: 3,
    }),
};
