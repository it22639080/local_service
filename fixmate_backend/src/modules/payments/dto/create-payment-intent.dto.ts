import { ApiProperty } from '@nestjs/swagger';
import { IsIn, IsString } from 'class-validator';

export const ONLINE_PAYMENT_METHODS = ['stripe', 'payhere'] as const;
export type OnlinePaymentMethod = (typeof ONLINE_PAYMENT_METHODS)[number];

export class CreatePaymentIntentDto {
  @ApiProperty({ example: 'booking_id_here' })
  @IsString()
  bookingId: string;

  @ApiProperty({ enum: ONLINE_PAYMENT_METHODS, example: 'stripe' })
  @IsIn(ONLINE_PAYMENT_METHODS)
  paymentMethod: OnlinePaymentMethod;
}
