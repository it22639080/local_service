import { Module } from '@nestjs/common';
import { BookingsModule } from '../bookings/bookings.module';
import { CategoriesModule } from '../categories/categories.module';
import { ProvidersModule } from '../providers/providers.module';
import { AdminBookingsController } from './admin-bookings.controller';
import { AdminCategoriesController } from './admin-categories.controller';
import { AdminController } from './admin.controller';
import { AdminProvidersController } from './admin-providers.controller';
import { AdminService } from './admin.service';

@Module({
  imports: [BookingsModule, CategoriesModule, ProvidersModule],
  controllers: [
    AdminController,
    AdminBookingsController,
    AdminCategoriesController,
    AdminProvidersController,
  ],
  providers: [AdminService],
})
export class AdminModule {}
