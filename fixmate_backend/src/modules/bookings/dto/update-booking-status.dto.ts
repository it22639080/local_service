import { ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  IsNumber,
  IsOptional,
  IsString,
  MaxLength,
  Min,
} from 'class-validator';

export class UpdateBookingStatusDto {
  @ApiPropertyOptional({ example: 'Provider is unavailable.' })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  reason?: string;

  @ApiPropertyOptional({ example: 6500 })
  @Type(() => Number)
  @IsOptional()
  @IsNumber()
  @Min(0)
  finalPrice?: number;
}
