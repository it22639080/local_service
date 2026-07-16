import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsEmail,
  IsIn,
  IsOptional,
  IsPhoneNumber,
  IsString,
  IsUrl,
  MinLength,
} from 'class-validator';

export const PUBLIC_REGISTRATION_ROLES = ['CUSTOMER', 'PROVIDER'] as const;
export type PublicRegistrationRole = (typeof PUBLIC_REGISTRATION_ROLES)[number];

export class RegisterDto {
  @ApiProperty({ example: 'Jane Customer' })
  @IsString()
  fullName: string;

  @ApiProperty({ example: 'jane@example.com' })
  @IsEmail()
  email: string;

  @ApiProperty({ example: '+94771234567' })
  @IsPhoneNumber()
  phone: string;

  @ApiProperty({ minLength: 8, example: 'StrongPass123' })
  @IsString()
  @MinLength(8)
  password: string;

  @ApiProperty({ enum: PUBLIC_REGISTRATION_ROLES })
  @IsIn(PUBLIC_REGISTRATION_ROLES)
  role: PublicRegistrationRole;

  @ApiPropertyOptional({ example: 'https://cdn.fixmate.app/avatar.png' })
  @IsOptional()
  @IsUrl()
  profileImage?: string;
}
