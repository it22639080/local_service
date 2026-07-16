import { ApiProperty } from '@nestjs/swagger';
import { IsBoolean } from 'class-validator';

export class FeatureProviderDto {
  @ApiProperty({ example: true })
  @IsBoolean()
  isFeatured: boolean;
}
