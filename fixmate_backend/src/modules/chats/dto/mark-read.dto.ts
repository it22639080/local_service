import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsOptional, IsString } from 'class-validator';

export class MarkReadDto {
  @ApiPropertyOptional({
    description: 'Optional last message id seen by client.',
  })
  @IsOptional()
  @IsString()
  lastMessageId?: string;
}
