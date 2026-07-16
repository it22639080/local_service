import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsIn, IsObject, IsOptional, IsString } from 'class-validator';
import { ONLINE_PAYMENT_METHODS } from './create-payment-intent.dto';
import type { OnlinePaymentMethod } from './create-payment-intent.dto';

export class ConfirmPaymentDto {
  @ApiProperty({ example: 'booking_id_here' })
  @IsString()
  bookingId: string;

  @ApiProperty({ example: 'gateway_transaction_id' })
  @IsString()
  transactionId: string;

  @ApiProperty({ enum: ONLINE_PAYMENT_METHODS, example: 'stripe' })
  @IsIn(ONLINE_PAYMENT_METHODS)
  paymentMethod: OnlinePaymentMethod;

  @ApiPropertyOptional({ type: Object })
  @IsOptional()
  @IsObject()
  gatewayResponse?: Record<string, unknown>;
}
