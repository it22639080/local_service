import { ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsIn, IsInt, IsOptional, Max, Min } from 'class-validator';

export const PAYMENT_STATUS_FILTERS = [
  'pending',
  'cash',
  'paid',
  'failed',
  'refunded',
  'cancelled',
] as const;

export type PaymentStatusFilter = (typeof PAYMENT_STATUS_FILTERS)[number];

export class PaymentQueryDto {
  @ApiPropertyOptional({ enum: PAYMENT_STATUS_FILTERS })
  @IsOptional()
  @IsIn(PAYMENT_STATUS_FILTERS)
  status?: PaymentStatusFilter;

  @ApiPropertyOptional({ default: 1, minimum: 1 })
  @Type(() => Number)
  @IsOptional()
  @IsInt()
  @Min(1)
  page = 1;

  @ApiPropertyOptional({ default: 10, minimum: 1, maximum: 50 })
  @Type(() => Number)
  @IsOptional()
  @IsInt()
  @Min(1)
  @Max(50)
  limit = 10;
}
