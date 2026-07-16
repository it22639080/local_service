import { ApiProperty } from '@nestjs/swagger';
import { IsIn, IsOptional } from 'class-validator';

export const SUBSCRIPTION_PLANS = ['basic', 'pro', 'business'] as const;
export const SUBSCRIPTION_PAYMENT_METHODS = ['cash', 'mock'] as const;

export type SubscriptionPlan = (typeof SUBSCRIPTION_PLANS)[number];
export type SubscriptionPaymentMethod =
  (typeof SUBSCRIPTION_PAYMENT_METHODS)[number];

export class CreateSubscriptionDto {
  @ApiProperty({ enum: SUBSCRIPTION_PLANS, example: 'pro' })
  @IsIn(SUBSCRIPTION_PLANS)
  planName: SubscriptionPlan;

  @ApiProperty({ enum: SUBSCRIPTION_PAYMENT_METHODS, example: 'cash' })
  @IsOptional()
  @IsIn(SUBSCRIPTION_PAYMENT_METHODS)
  paymentMethod: SubscriptionPaymentMethod = 'cash';
}
