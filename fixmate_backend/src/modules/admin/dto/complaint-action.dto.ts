import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsIn, IsOptional, IsString } from 'class-validator';

export const COMPLAINT_ACTION_STATUSES = [
  'open',
  'in_review',
  'resolved',
  'rejected',
] as const;

export class ComplaintActionDto {
  @ApiPropertyOptional({ enum: COMPLAINT_ACTION_STATUSES })
  @IsOptional()
  @IsIn(COMPLAINT_ACTION_STATUSES)
  status?: (typeof COMPLAINT_ACTION_STATUSES)[number];

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  adminResponse?: string;
}
