import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  IsDateString,
  IsIn,
  IsNumber,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';

export const BOOKING_PAYMENT_METHODS = ['cash', 'online'] as const;
export type BookingPaymentMethod = (typeof BOOKING_PAYMENT_METHODS)[number];

export class CreateBookingDto {
  @ApiProperty({ example: 'provider_profile_id' })
  @IsString()
  providerId: string;

  @ApiProperty({ example: 'category_id' })
  @IsString()
  categoryId: string;

  @ApiProperty({ example: 'Fix leaking kitchen sink', minLength: 3 })
  @IsString()
  @MinLength(3)
  @MaxLength(160)
  title: string;

  @ApiProperty({
    example: 'The sink has been leaking under the cabinet since yesterday.',
    minLength: 10,
  })
  @IsString()
  @MinLength(10)
  @MaxLength(1500)
  description: string;

  @ApiProperty({ example: 'Colombo 05, Sri Lanka' })
  @IsString()
  @MaxLength(250)
  address: string;

  @ApiProperty({ example: 6.9271, minimum: -90, maximum: 90 })
  @Type(() => Number)
  @IsNumber()
  @Min(-90)
  @Max(90)
  latitude: number;

  @ApiProperty({ example: 79.8612, minimum: -180, maximum: 180 })
  @Type(() => Number)
  @IsNumber()
  @Min(-180)
  @Max(180)
  longitude: number;

  @ApiProperty({ example: '2026-07-01' })
  @IsDateString()
  scheduledDate: string;

  @ApiProperty({ example: '14:30' })
  @IsString()
  @MaxLength(20)
  scheduledTime: string;

  @ApiPropertyOptional({ example: 5000 })
  @Type(() => Number)
  @IsOptional()
  @IsNumber()
  @Min(0)
  estimatedPrice?: number;

  @ApiPropertyOptional({ enum: BOOKING_PAYMENT_METHODS, default: 'online' })
  @IsOptional()
  @IsIn(BOOKING_PAYMENT_METHODS)
  paymentMethod?: BookingPaymentMethod;
}
