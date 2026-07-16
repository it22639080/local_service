import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  BookingStatus,
  Chat,
  MessageType,
  Prisma,
  UserRole,
} from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { JwtUser } from '../auth/types/jwt-user.type';
import { NotificationsService } from '../notifications/notifications.service';
import { ChatQueryDto } from './dto/chat-query.dto';
import { CreateMessageDto, MessageTypeInput } from './dto/create-message.dto';

type ChatWithRelations = Chat & {
  customer: {
    id: string;
    fullName: string;
    role: UserRole;
    profileImage: string | null;
  };
  provider: {
    id: string;
    businessName: string;
    userId: string;
    user: {
      id: string;
      fullName: string;
      role: UserRole;
      profileImage: string | null;
    };
  };
  booking: {
    id: string;
    title: string;
    status: BookingStatus;
    category: { id: string; name: string; icon: string | null };
  };
};

const chatInclude = {
  customer: {
    select: {
      id: true,
      fullName: true,
      role: true,
      profileImage: true,
    },
  },
  provider: {
    select: {
      id: true,
      businessName: true,
      userId: true,
      user: {
        select: {
          id: true,
          fullName: true,
          role: true,
          profileImage: true,
        },
      },
    },
  },
  booking: {
    select: {
      id: true,
      title: true,
      status: true,
      category: {
        select: {
          id: true,
          name: true,
          icon: true,
        },
      },
    },
  },
} satisfies Prisma.ChatInclude;

@Injectable()
export class ChatsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
  ) {}

  async createForAcceptedBooking(bookingId: string) {
    const booking = await this.prisma.booking.findUnique({
      where: { id: bookingId },
      include: { provider: true },
    });

    if (!booking) {
      throw new NotFoundException('Booking not found.');
    }

    if (booking.status !== BookingStatus.ACCEPTED) {
      throw new BadRequestException(
        'Chat can only be created after booking acceptance.',
      );
    }

    return this.prisma.chat.upsert({
      where: { bookingId: booking.id },
      update: {},
      create: {
        bookingId: booking.id,
        customerId: booking.customerId,
        providerId: booking.providerId,
      },
      include: chatInclude,
    });
  }

  async findAll(user: JwtUser, query: ChatQueryDto) {
    const page = query.page ?? 1;
    const limit = Math.min(query.limit ?? 20, 50);
    const where = await this.getChatWhereForUser(user);

    const [items, total] = await Promise.all([
      this.prisma.chat.findMany({
        where,
        include: chatInclude,
        orderBy: [{ lastMessageAt: 'desc' }, { createdAt: 'desc' }],
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.chat.count({ where }),
    ]);

    return {
      items: items.map((chat) => this.toChatResponse(chat, user)),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async findOne(user: JwtUser, id: string) {
    const chat = await this.findAuthorizedChat(user, id);
    return this.toChatResponse(chat, user);
  }

  async findMessages(user: JwtUser, chatId: string, query: ChatQueryDto) {
    await this.findAuthorizedChat(user, chatId);
    const page = query.page ?? 1;
    const limit = Math.min(query.limit ?? 20, 50);

    const [items, total] = await Promise.all([
      this.prisma.message.findMany({
        where: { chatId },
        include: {
          sender: {
            select: {
              id: true,
              fullName: true,
              role: true,
            },
          },
        },
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.message.count({ where: { chatId } }),
    ]);

    return {
      items: items.reverse().map((message) => this.toMessageResponse(message)),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async createMessage(user: JwtUser, chatId: string, dto: CreateMessageDto) {
    const chat = await this.findAuthorizedChat(user, chatId);
    const messageType = this.toPrismaMessageType(dto.messageType);
    const text = dto.messageText?.trim();
    const mediaUrl = dto.mediaUrl?.trim();

    if (messageType === MessageType.TEXT && !text) {
      throw new BadRequestException('Message text is required.');
    }

    if (messageType === MessageType.IMAGE && !mediaUrl) {
      throw new BadRequestException('Image media URL is required.');
    }

    const message = await this.prisma.$transaction(async (tx) => {
      const created = await tx.message.create({
        data: {
          chatId,
          senderId: user.id,
          messageType,
          messageText: text,
          mediaUrl,
        },
        include: {
          sender: {
            select: {
              id: true,
              fullName: true,
              role: true,
            },
          },
        },
      });

      await tx.chat.update({
        where: { id: chatId },
        data: {
          lastMessage:
            messageType === MessageType.IMAGE ? 'Image attachment' : text,
          lastMessageAt: created.createdAt,
        },
      });

      return created;
    });

    const receiverId = this.getReceiverUserId(chat, user.id);
    await this.notificationsService.notifyChatMessage(
      receiverId,
      chat.id,
      message.sender.fullName,
    );

    return this.toMessageResponse(message);
  }

  async markRead(user: JwtUser, chatId: string) {
    await this.findAuthorizedChat(user, chatId);
    await this.prisma.message.updateMany({
      where: { chatId, senderId: { not: user.id }, isRead: false },
      data: { isRead: true },
    });

    return { read: true };
  }

  async findAuthorizedChat(user: JwtUser, id: string) {
    const chat = await this.prisma.chat.findUnique({
      where: { id },
      include: chatInclude,
    });

    if (!chat) {
      throw new NotFoundException('Chat not found.');
    }

    this.assertChatAvailable(chat);
    this.assertUserBelongsToChat(user, chat);
    return chat;
  }

  private async getChatWhereForUser(
    user: JwtUser,
  ): Promise<Prisma.ChatWhereInput> {
    if (user.role === UserRole.CUSTOMER) {
      return {
        customerId: user.id,
        booking: {
          status: {
            in: [
              BookingStatus.ACCEPTED,
              BookingStatus.IN_PROGRESS,
              BookingStatus.COMPLETED,
            ],
          },
        },
      };
    }

    if (user.role === UserRole.PROVIDER) {
      const provider = await this.prisma.providerProfile.findUnique({
        where: { userId: user.id },
        select: { id: true },
      });

      if (!provider) {
        throw new ForbiddenException('Provider profile is required.');
      }

      return {
        providerId: provider.id,
        booking: {
          status: {
            in: [
              BookingStatus.ACCEPTED,
              BookingStatus.IN_PROGRESS,
              BookingStatus.COMPLETED,
            ],
          },
        },
      };
    }

    throw new ForbiddenException('Private chats are not available to admins.');
  }

  private assertChatAvailable(chat: ChatWithRelations) {
    const availableStatuses: BookingStatus[] = [
      BookingStatus.ACCEPTED,
      BookingStatus.IN_PROGRESS,
      BookingStatus.COMPLETED,
    ];

    if (!availableStatuses.includes(chat.booking.status)) {
      throw new ForbiddenException(
        'Chat is only available after booking acceptance.',
      );
    }
  }

  private assertUserBelongsToChat(user: JwtUser, chat: ChatWithRelations) {
    if (user.role === UserRole.CUSTOMER && chat.customerId === user.id) {
      return;
    }

    if (user.role === UserRole.PROVIDER && chat.provider.userId === user.id) {
      return;
    }

    throw new ForbiddenException('You do not have access to this chat.');
  }

  private getReceiverUserId(chat: ChatWithRelations, senderId: string) {
    return senderId === chat.customerId
      ? chat.provider.userId
      : chat.customerId;
  }

  private toPrismaMessageType(type: MessageTypeInput) {
    const map: Record<MessageTypeInput, MessageType> = {
      text: MessageType.TEXT,
      image: MessageType.IMAGE,
      system: MessageType.SYSTEM,
    };

    return map[type];
  }

  private toChatResponse(chat: ChatWithRelations, user: JwtUser) {
    const otherUser =
      user.id === chat.customerId
        ? {
            id: chat.provider.user.id,
            fullName: chat.provider.user.fullName,
            role: chat.provider.user.role.toLowerCase(),
            profileImage: chat.provider.user.profileImage,
            businessName: chat.provider.businessName,
          }
        : {
            id: chat.customer.id,
            fullName: chat.customer.fullName,
            role: chat.customer.role.toLowerCase(),
            profileImage: chat.customer.profileImage,
          };

    return {
      id: chat.id,
      bookingId: chat.bookingId,
      booking: {
        id: chat.booking.id,
        title: chat.booking.title,
        status: chat.booking.status.toLowerCase(),
        category: chat.booking.category,
      },
      otherUser,
      lastMessage: chat.lastMessage,
      lastMessageAt: chat.lastMessageAt,
      createdAt: chat.createdAt,
      updatedAt: chat.updatedAt,
    };
  }

  private toMessageResponse(message: {
    id: string;
    chatId: string;
    senderId: string;
    sender: {
      id: string;
      fullName: string;
      role: UserRole;
    };
    messageType: MessageType;
    messageText: string | null;
    mediaUrl: string | null;
    isRead: boolean;
    createdAt: Date;
  }) {
    return {
      id: message.id,
      chatId: message.chatId,
      senderId: message.senderId,
      senderName: message.sender.fullName,
      senderRole: message.sender.role.toLowerCase(),
      messageType: message.messageType.toLowerCase(),
      messageText: message.messageText,
      mediaUrl: message.mediaUrl,
      isRead: message.isRead,
      createdAt: message.createdAt,
    };
  }
}
