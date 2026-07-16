import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsOptional, IsString } from 'class-validator';

export class LogoutDto {
  @ApiPropertyOptional({
    description: 'Optional refresh token supplied by clients that store it.',
  })
  @IsOptional()
  @IsString()
  refreshToken?: string;
}
