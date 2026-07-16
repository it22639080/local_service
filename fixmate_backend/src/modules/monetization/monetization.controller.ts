import { Body, Controller, Get, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import type { JwtUser } from '../auth/types/jwt-user.type';
import { CreateProviderBoostDto } from './dto/create-provider-boost.dto';
import { CreateSubscriptionDto } from './dto/create-subscription.dto';
import { MonetizationService } from './monetization.service';

@ApiTags('monetization')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('monetization')
export class MonetizationController {
  constructor(private readonly monetizationService: MonetizationService) {}

  @Post('provider-boost')
  @ApiOperation({ summary: 'Activate provider profile boost placeholder' })
  async createProviderBoost(
    @CurrentUser() user: JwtUser,
    @Body() dto: CreateProviderBoostDto,
  ) {
    return {
      message: 'Provider boost activated',
      data: await this.monetizationService.createProviderBoost(user, dto),
    };
  }

  @Get('provider-boost/my')
  @ApiOperation({ summary: 'List current provider boosts' })
  async myBoosts(@CurrentUser() user: JwtUser) {
    return { data: await this.monetizationService.myBoosts(user) };
  }

  @Post('subscription')
  @ApiOperation({ summary: 'Activate provider subscription placeholder' })
  async createSubscription(
    @CurrentUser() user: JwtUser,
    @Body() dto: CreateSubscriptionDto,
  ) {
    return {
      message: 'Provider subscription activated',
      data: await this.monetizationService.createSubscription(user, dto),
    };
  }

  @Get('subscription/my')
  @ApiOperation({ summary: 'List current provider subscriptions' })
  async mySubscriptions(@CurrentUser() user: JwtUser) {
    return { data: await this.monetizationService.mySubscriptions(user) };
  }
}
