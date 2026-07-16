import { ApiProperty } from '@nestjs/swagger';
import { IsString } from 'class-validator';

export class CashPaymentDto {
  @ApiProperty({ example: 'booking_id_here' })
  @IsString()
  bookingId: string;
}
