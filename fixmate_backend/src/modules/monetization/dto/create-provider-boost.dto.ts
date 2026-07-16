import { ApiProperty } from '@nestjs/swagger';
import { IsIn, IsInt, IsOptional, Min } from 'class-validator';

export const BOOST_TYPES = ['featured', 'priority', 'top_search'] as const;
export const BOOST_PAYMENT_METHODS = ['cash', 'mock'] as const;

export type BoostTypeValue = (typeof BOOST_TYPES)[number];
export type BoostPaymentMethod = (typeof BOOST_PAYMENT_METHODS)[number];

export class CreateProviderBoostDto {
  @ApiProperty({ enum: BOOST_TYPES, example: 'featured' })
  @IsIn(BOOST_TYPES)
  boostType: BoostTypeValue;

  @ApiProperty({ example: 7, minimum: 1 })
  @IsInt()
  @Min(1)
  durationDays: number;

  @ApiProperty({ enum: BOOST_PAYMENT_METHODS, example: 'cash' })
  @IsOptional()
  @IsIn(BOOST_PAYMENT_METHODS)
  paymentMethod: BoostPaymentMethod = 'cash';
}
