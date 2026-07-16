import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import type { JwtUser } from '../auth/types/jwt-user.type';
import { CashPaymentDto } from './dto/cash-payment.dto';
import { ConfirmPaymentDto } from './dto/confirm-payment.dto';
import { CreatePaymentIntentDto } from './dto/create-payment-intent.dto';
import { PaymentQueryDto } from './dto/payment-query.dto';
import { WebhookDto } from './dto/webhook.dto';
import { PaymentsService } from './payments.service';

@ApiTags('payments')
@Controller('payments')
export class PaymentsController {
  constructor(private readonly paymentsService: PaymentsService) {}

  @Post('create-intent')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Create online payment intent or mock intent' })
  async createIntent(
    @CurrentUser() user: JwtUser,
    @Body() dto: CreatePaymentIntentDto,
  ) {
    return {
      message: 'Payment intent created successfully',
      data: await this.paymentsService.createIntent(user, dto),
    };
  }

  @Post('confirm')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Confirm online payment' })
  async confirm(@CurrentUser() user: JwtUser, @Body() dto: ConfirmPaymentDto) {
    return {
      message: 'Payment completed successfully',
      data: await this.paymentsService.confirm(user, dto),
    };
  }

  @Post('cash')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Select cash payment for a booking' })
  async cash(@CurrentUser() user: JwtUser, @Body() dto: CashPaymentDto) {
    return {
      message: 'Cash payment selected successfully',
      data: await this.paymentsService.cash(user, dto),
    };
  }

  @Get('history')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get current user payment history' })
  async history(@CurrentUser() user: JwtUser, @Query() query: PaymentQueryDto) {
    return { data: await this.paymentsService.history(user, query) };
  }

  @Get(':id')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Get payment details' })
  async findOne(@CurrentUser() user: JwtUser, @Param('id') id: string) {
    return { data: await this.paymentsService.findOne(user, id) };
  }

  @Post('webhook')
  @ApiOperation({ summary: 'Payment gateway webhook placeholder' })
  webhook(@Body() dto: WebhookDto) {
    return {
      message: 'Payment webhook received',
      data: this.paymentsService.webhook(dto),
    };
  }
}
