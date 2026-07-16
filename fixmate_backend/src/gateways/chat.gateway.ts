import { Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import {
  ConnectedSocket,
  MessageBody,
  OnGatewayConnection,
  OnGatewayDisconnect,
  SubscribeMessage,
  WebSocketGateway,
  WebSocketServer,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';
import { PrismaService } from '../prisma/prisma.service';
import type { JwtUser } from '../modules/auth/types/jwt-user.type';
import { ChatsService } from '../modules/chats/chats.service';
import { CreateMessageDto } from '../modules/chats/dto/create-message.dto';

interface JwtPayload {
  sub: string;
  email: string;
}

@WebSocketGateway({
  namespace: 'chat',
  cors: { origin: true, credentials: true },
})
export class ChatGateway implements OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer()
  server: Server;

  private readonly logger = new Logger(ChatGateway.name);
  private readonly socketUsers = new Map<string, JwtUser>();

  constructor(
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
    private readonly prisma: PrismaService,
    private readonly chatsService: ChatsService,
  ) {}

  async handleConnection(client: Socket) {
    try {
      const user = await this.authenticate(client);
      this.socketUsers.set(client.id, user);
      await client.join(this.userRoom(user.id));
      this.logger.debug(`Socket connected user=${user.id}`);
    } catch (error) {
      client.emit('chat_error', {
        message:
          error instanceof Error
            ? error.message
            : 'Invalid socket authentication.',
      });
      client.disconnect(true);
    }
  }

  handleDisconnect(client: Socket) {
    const userId = this.socketUsers.get(client.id)?.id ?? 'unknown';
    this.socketUsers.delete(client.id);
    this.logger.debug(`Socket disconnected user=${userId}`);
  }

  broadcastNewMessage(chatId: string, message: unknown) {
    if (!this.server) return;
    this.server.to(this.chatRoom(chatId)).emit('new_message', message);
  }

  @SubscribeMessage('join_chat')
  async joinChat(
    @ConnectedSocket() client: Socket,
    @MessageBody() payload: { chatId: string },
  ) {
    const user = this.getSocketUser(client);
    await this.chatsService.findAuthorizedChat(user, payload.chatId);
    await client.join(this.chatRoom(payload.chatId));
    return { event: 'joined_chat', data: { chatId: payload.chatId } };
  }

  @SubscribeMessage('leave_chat')
  async leaveChat(
    @ConnectedSocket() client: Socket,
    @MessageBody() payload: { chatId: string },
  ) {
    await client.leave(this.chatRoom(payload.chatId));
    return { event: 'left_chat', data: { chatId: payload.chatId } };
  }

  @SubscribeMessage('send_message')
  async sendMessage(
    @ConnectedSocket() client: Socket,
    @MessageBody()
    payload: CreateMessageDto & { chatId: string; clientMessageId?: string },
  ) {
    try {
      const user = this.getSocketUser(client);
      const message = await this.chatsService.createMessage(
        user,
        payload.chatId,
        {
          messageType: payload.messageType,
          messageText: payload.messageText,
          mediaUrl: payload.mediaUrl,
        },
      );

      this.broadcastNewMessage(payload.chatId, message);
      client.emit('message_sent', {
        ...message,
        clientMessageId: payload.clientMessageId,
      });

      return { event: 'message_sent', data: message };
    } catch (error) {
      client.emit('chat_error', {
        message:
          error instanceof Error ? error.message : 'Could not send message.',
      });
    }
  }

  @SubscribeMessage('typing_start')
  async typingStart(
    @ConnectedSocket() client: Socket,
    @MessageBody() payload: { chatId: string },
  ) {
    const user = this.getSocketUser(client);
    await this.chatsService.findAuthorizedChat(user, payload.chatId);
    client.to(this.chatRoom(payload.chatId)).emit('user_typing', {
      chatId: payload.chatId,
      userId: user.id,
    });
  }

  @SubscribeMessage('typing_stop')
  async typingStop(
    @ConnectedSocket() client: Socket,
    @MessageBody() payload: { chatId: string },
  ) {
    const user = this.getSocketUser(client);
    await this.chatsService.findAuthorizedChat(user, payload.chatId);
    client.to(this.chatRoom(payload.chatId)).emit('user_stopped_typing', {
      chatId: payload.chatId,
      userId: user.id,
    });
  }

  @SubscribeMessage('mark_read')
  async markRead(
    @ConnectedSocket() client: Socket,
    @MessageBody() payload: { chatId: string },
  ) {
    const user = this.getSocketUser(client);
    await this.chatsService.markRead(user, payload.chatId);
    this.server.to(this.chatRoom(payload.chatId)).emit('message_read', {
      chatId: payload.chatId,
      userId: user.id,
    });
  }

  private async authenticate(client: Socket): Promise<JwtUser> {
    const auth = client.handshake.auth as { token?: unknown };
    const token =
      typeof auth.token === 'string' ? auth.token : this.getBearerToken(client);

    if (!token) {
      throw new Error('Socket token is required.');
    }

    const payload = await this.jwtService.verifyAsync<JwtPayload>(token, {
      secret: this.configService.getOrThrow<string>('jwt.accessSecret'),
    });

    const user = await this.prisma.user.findUnique({
      where: { id: payload.sub },
      select: { id: true, email: true, role: true, isActive: true },
    });

    if (!user?.isActive) {
      throw new Error('Invalid socket credentials.');
    }

    return {
      id: user.id,
      email: user.email,
      role: user.role,
    };
  }

  private getBearerToken(client: Socket) {
    const header = client.handshake.headers.authorization;
    if (!header?.startsWith('Bearer ')) return undefined;
    return header.slice(7);
  }

  private getSocketUser(client: Socket) {
    const user = this.socketUsers.get(client.id);
    if (!user) {
      throw new Error('Socket is not authenticated.');
    }
    return user;
  }

  private chatRoom(chatId: string) {
    return `chat:${chatId}`;
  }

  private userRoom(userId: string) {
    return `user:${userId}`;
  }
}
