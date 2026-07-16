import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { redisClientProvider } from './common/utils/redis.provider';
import { RolesGuard } from './common/guards/roles.guard';
import appConfig from './config/app.config';
import databaseConfig from './config/database.config';
import { validateEnvironment } from './config/env.validation';
import jwtConfig from './config/jwt.config';
import redisConfig from './config/redis.config';
import { AdminModule } from './modules/admin/admin.module';
import { AuthModule } from './modules/auth/auth.module';
import { BookingsModule } from './modules/bookings/bookings.module';
import { CategoriesModule } from './modules/categories/categories.module';
import { ChatsModule } from './modules/chats/chats.module';
import { ComplaintsModule } from './modules/complaints/complaints.module';
import { MonetizationModule } from './modules/monetization/monetization.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { PaymentsModule } from './modules/payments/payments.module';
import { ProvidersModule } from './modules/providers/providers.module';
import { ReviewsModule } from './modules/reviews/reviews.module';
import { UsersModule } from './modules/users/users.module';
import { PrismaModule } from './prisma/prisma.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      cache: true,
      load: [appConfig, databaseConfig, jwtConfig, redisConfig],
      validate: validateEnvironment,
    }),
    PrismaModule,
    AuthModule,
    UsersModule,
    ProvidersModule,
    CategoriesModule,
    BookingsModule,
    ReviewsModule,
    ChatsModule,
    NotificationsModule,
    PaymentsModule,
    MonetizationModule,
    ComplaintsModule,
    AdminModule,
  ],
  controllers: [AppController],
  providers: [AppService, redisClientProvider, RolesGuard],
})
export class AppModule {}
