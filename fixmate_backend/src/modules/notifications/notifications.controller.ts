import {
  Body,
  Controller,
  Delete,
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
import type { JwtUser } from '../auth/types/jwt-user.type';
import { NotificationQueryDto } from './dto/notification-query.dto';
import { SavePushTokenDto } from './dto/save-push-token.dto';
import { NotificationsService } from './notifications.service';

@ApiTags('notifications')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('notifications')
export class NotificationsController {
  constructor(private readonly notificationsService: NotificationsService) {}

  @Post('push-token')
  @ApiOperation({ summary: 'Save Firebase push token for current user' })
  async savePushToken(
    @CurrentUser() user: JwtUser,
    @Body() dto: SavePushTokenDto,
  ) {
    return {
      message: 'Push token saved successfully',
      data: await this.notificationsService.savePushToken(user, dto),
    };
  }

  @Get()
  @ApiOperation({ summary: 'List current user notifications' })
  async findAll(
    @CurrentUser() user: JwtUser,
    @Query() query: NotificationQueryDto,
  ) {
    return { data: await this.notificationsService.findForUser(user, query) };
  }

  @Patch(':id/read')
  @ApiOperation({ summary: 'Mark notification as read' })
  async markRead(@CurrentUser() user: JwtUser, @Param('id') id: string) {
    return {
      message: 'Notification marked as read',
      data: await this.notificationsService.markRead(user, id),
    };
  }

  @Patch('read-all')
  @ApiOperation({ summary: 'Mark all current user notifications as read' })
  async markAllRead(@CurrentUser() user: JwtUser) {
    return {
      message: 'Notifications marked as read',
      data: await this.notificationsService.markAllRead(user),
    };
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Delete notification' })
  async delete(@CurrentUser() user: JwtUser, @Param('id') id: string) {
    return {
      message: 'Notification deleted',
      data: await this.notificationsService.delete(user, id),
    };
  }
}
