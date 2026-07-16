import {
  Body,
  Controller,
  Get,
  Param,
  Patch,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { ChatGateway } from '../../gateways/chat.gateway';
import type { JwtUser } from '../auth/types/jwt-user.type';
import { ChatsService } from './chats.service';
import { ChatQueryDto } from './dto/chat-query.dto';
import { CreateMessageDto } from './dto/create-message.dto';

@ApiTags('chats')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('chats')
export class ChatsController {
  constructor(
    private readonly chatsService: ChatsService,
    private readonly chatGateway: ChatGateway,
  ) {}

  @Get()
  @ApiOperation({ summary: 'List current user chats' })
  async findAll(@CurrentUser() user: JwtUser, @Query() query: ChatQueryDto) {
    return { data: await this.chatsService.findAll(user, query) };
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get chat details' })
  async findOne(@CurrentUser() user: JwtUser, @Param('id') id: string) {
    return { data: await this.chatsService.findOne(user, id) };
  }

  @Get(':id/messages')
  @ApiOperation({ summary: 'List chat messages' })
  async findMessages(
    @CurrentUser() user: JwtUser,
    @Param('id') id: string,
    @Query() query: ChatQueryDto,
  ) {
    return { data: await this.chatsService.findMessages(user, id, query) };
  }

  @Post(':id/messages')
  @ApiOperation({ summary: 'Send chat message' })
  async createMessage(
    @CurrentUser() user: JwtUser,
    @Param('id') id: string,
    @Body() dto: CreateMessageDto,
  ) {
    const message = await this.chatsService.createMessage(user, id, dto);
    this.chatGateway.broadcastNewMessage(id, message);

    return {
      message: 'Message sent successfully',
      data: message,
    };
  }

  @Patch(':id/read')
  @ApiOperation({ summary: 'Mark chat messages as read' })
  async markRead(@CurrentUser() user: JwtUser, @Param('id') id: string) {
    return {
      message: 'Messages marked as read',
      data: await this.chatsService.markRead(user, id),
    };
  }
}
