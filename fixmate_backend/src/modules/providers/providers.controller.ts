import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Put,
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
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import type { JwtUser } from '../auth/types/jwt-user.type';
import { FeaturedProviderQueryDto } from '../monetization/dto/featured-provider-query.dto';
import { NearbyProvidersQueryDto } from './dto/nearby-providers-query.dto';
import {
  ProviderProfileDto,
  UpdateProviderProfileDto,
} from './dto/provider-profile.dto';
import { ProvidersService } from './providers.service';

@ApiTags('providers')
@Controller('providers')
export class ProvidersController {
  constructor(private readonly providersService: ProvidersService) {}

  @Post('apply')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Apply as a service provider' })
  @ApiCreatedResponse({ description: 'Provider profile created as pending.' })
  async apply(@CurrentUser() user: JwtUser, @Body() dto: ProviderProfileDto) {
    return {
      message: 'Provider application submitted',
      data: await this.providersService.apply(user, dto),
    };
  }

  @Get('profile')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get own provider profile' })
  @ApiOkResponse({ description: 'Provider profile returned.' })
  async getProfile(@CurrentUser() user: JwtUser) {
    return { data: await this.providersService.getOwnProfile(user) };
  }

  @Put('profile')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Update own provider profile' })
  @ApiOkResponse({ description: 'Provider profile updated.' })
  async updateProfile(
    @CurrentUser() user: JwtUser,
    @Body() dto: UpdateProviderProfileDto,
  ) {
    return {
      message: 'Provider profile updated',
      data: await this.providersService.updateOwnProfile(user, dto),
    };
  }

  @Get('dashboard')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get provider dashboard summary' })
  async getDashboard(@CurrentUser() user: JwtUser) {
    return { data: await this.providersService.getDashboard(user) };
  }

  @Get('bookings')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get provider bookings' })
  async getBookings(@CurrentUser() user: JwtUser) {
    return { data: await this.providersService.getBookings(user) };
  }

  @Get('earnings')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get provider earnings details' })
  async getEarnings(@CurrentUser() user: JwtUser) {
    return { data: await this.providersService.getEarnings(user) };
  }

  @Get('earnings/summary')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get provider earnings summary' })
  async getEarningsSummary(@CurrentUser() user: JwtUser) {
    return { data: await this.providersService.getEarnings(user) };
  }

  @Get('nearby')
  @ApiOperation({ summary: 'Search nearby approved providers by location' })
  @ApiOkResponse({ description: 'Nearby providers fetched successfully.' })
  async findNearby(@Query() query: NearbyProvidersQueryDto) {
    return {
      message: 'Nearby providers fetched successfully',
      data: await this.providersService.findNearby(query),
    };
  }

  @Get('featured')
  @ApiOperation({ summary: 'List active featured providers' })
  async findFeatured(@Query() query: FeaturedProviderQueryDto) {
    return {
      message: 'Featured providers fetched successfully',
      data: await this.providersService.findFeatured(query),
    };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get approved public provider profile' })
  @ApiOkResponse({ description: 'Approved provider returned.' })
  async findOne(@Param('id') id: string) {
    return { data: await this.providersService.findPublicById(id) };
  }
}
