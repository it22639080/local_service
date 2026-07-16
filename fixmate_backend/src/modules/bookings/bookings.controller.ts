import {
  Body,
  Controller,
  Get,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiCreatedResponse,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import { UserRole } from '@prisma/client';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { Roles } from '../../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import type { JwtUser } from '../auth/types/jwt-user.type';
import { BookingQueryDto } from './dto/booking-query.dto';
import { CancelBookingDto } from './dto/cancel-booking.dto';
import { CreateBookingDto } from './dto/create-booking.dto';
import { UpdateBookingStatusDto } from './dto/update-booking-status.dto';
import { BookingsService } from './bookings.service';

@ApiTags('bookings')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('bookings')
export class BookingsController {
  constructor(private readonly bookingsService: BookingsService) {}

  @Post()
  @Roles(UserRole.CUSTOMER)
  @ApiOperation({ summary: 'Create a customer booking request' })
  @ApiCreatedResponse({ description: 'Booking created successfully.' })
  async create(@CurrentUser() user: JwtUser, @Body() dto: CreateBookingDto) {
    return {
      message: 'Booking created successfully',
      data: await this.bookingsService.create(user, dto),
    };
  }

  @Get('my')
  @Roles(UserRole.CUSTOMER)
  @ApiOperation({ summary: 'List current customer bookings' })
  @ApiOkResponse({ description: 'Customer bookings returned.' })
  async findMy(@CurrentUser() user: JwtUser, @Query() query: BookingQueryDto) {
    return { data: await this.bookingsService.findMyBookings(user, query) };
  }

  @Get('provider/requests')
  @Roles(UserRole.PROVIDER)
  @ApiOperation({ summary: 'List pending booking requests for provider' })
  async findProviderRequests(
    @CurrentUser() user: JwtUser,
    @Query() query: BookingQueryDto,
  ) {
    return {
      data: await this.bookingsService.findProviderRequests(user, query),
    };
  }

  @Get('provider/jobs')
  @Roles(UserRole.PROVIDER)
  @ApiOperation({ summary: 'List accepted and in-progress provider jobs' })
  async findProviderJobs(
    @CurrentUser() user: JwtUser,
    @Query() query: BookingQueryDto,
  ) {
    return { data: await this.bookingsService.findProviderJobs(user, query) };
  }

  @Get(':id')
  @Roles(UserRole.CUSTOMER, UserRole.PROVIDER)
  @ApiOperation({ summary: 'Get booking by id for customer or provider' })
  async findOne(@CurrentUser() user: JwtUser, @Param('id') id: string) {
    return { data: await this.bookingsService.findOneForUser(user, id) };
  }

  @Patch(':id/cancel')
  @Roles(UserRole.CUSTOMER)
  @ApiOperation({ summary: 'Cancel own pending or accepted booking' })
  async cancel(
    @CurrentUser() user: JwtUser,
    @Param('id') id: string,
    @Body() dto: CancelBookingDto,
  ) {
    return {
      message: 'Booking cancelled successfully',
      data: await this.bookingsService.cancel(user, id, dto),
    };
  }

  @Patch(':id/accept')
  @Roles(UserRole.PROVIDER)
  @ApiOperation({ summary: 'Accept pending booking' })
  async accept(@CurrentUser() user: JwtUser, @Param('id') id: string) {
    return {
      message: 'Booking accepted successfully',
      data: await this.bookingsService.accept(user, id),
    };
  }

  @Patch(':id/reject')
  @Roles(UserRole.PROVIDER)
  @ApiOperation({ summary: 'Reject pending booking' })
  async reject(
    @CurrentUser() user: JwtUser,
    @Param('id') id: string,
    @Body() dto: UpdateBookingStatusDto,
  ) {
    return {
      message: 'Booking rejected successfully',
      data: await this.bookingsService.reject(user, id, dto),
    };
  }

  @Patch(':id/start')
  @Roles(UserRole.PROVIDER)
  @ApiOperation({ summary: 'Start accepted booking job' })
  async start(@CurrentUser() user: JwtUser, @Param('id') id: string) {
    return {
      message: 'Booking started successfully',
      data: await this.bookingsService.start(user, id),
    };
  }

  @Patch(':id/complete')
  @Roles(UserRole.PROVIDER)
  @ApiOperation({ summary: 'Complete in-progress booking job' })
  async complete(
    @CurrentUser() user: JwtUser,
    @Param('id') id: string,
    @Body() dto: UpdateBookingStatusDto,
  ) {
    return {
      message: 'Booking completed successfully',
      data: await this.bookingsService.complete(user, id, dto),
    };
  }
}
