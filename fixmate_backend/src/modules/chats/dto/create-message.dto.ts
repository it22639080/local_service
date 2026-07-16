import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsIn, IsString, MaxLength, ValidateIf } from 'class-validator';

export const MESSAGE_TYPES = ['text', 'image', 'system'] as const;
export type MessageTypeInput = (typeof MESSAGE_TYPES)[number];

export class CreateMessageDto {
  @ApiProperty({ enum: MESSAGE_TYPES, default: 'text' })
  @IsIn(MESSAGE_TYPES)
  messageType: MessageTypeInput = 'text';

  @ApiPropertyOptional({ example: 'Hello, I am on the way.' })
  @ValidateIf((dto: CreateMessageDto) => dto.messageType !== 'image')
  @IsString()
  @MaxLength(2000)
  messageText?: string;

  @ApiPropertyOptional({ example: 'https://example.com/photo.jpg' })
  @ValidateIf((dto: CreateMessageDto) => dto.messageType === 'image')
  @IsString()
  @MaxLength(1000)
  mediaUrl?: string;
}
