import { Injectable } from '@nestjs/common';

@Injectable()
export class AppService {
  getHealth() {
    return {
      message: 'Request successful',
      data: {
        status: 'ok',
        service: 'fixmate-backend',
        timestamp: new Date().toISOString(),
      },
    };
  }
}
