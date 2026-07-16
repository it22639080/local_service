import { Controller, Get, Param, Query, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { Roles } from '../../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { BookingsService } from '../bookings/bookings.service';
import { BookingQueryDto } from '../bookings/dto/booking-query.dto';

@ApiTags('admin bookings')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(UserRole.ADMIN)
@Controller('admin/bookings')
export class AdminBookingsController {
  constructor(private readonly bookingsService: BookingsService) {}

  @Get()
  @ApiOperation({ summary: 'List all bookings for admin' })
  async findAll(@Query() query: BookingQueryDto) {
    return { data: await this.bookingsService.findAllForAdmin(query) };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get booking by id for admin' })
  async findOne(@Param('id') id: string) {
    return { data: await this.bookingsService.findOneForAdmin(id) };
  }
}
