import { Injectable, Logger, NotFoundException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { NotificationType, Prisma } from '@prisma/client';
import { App, cert, getApps, initializeApp } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';
import { PrismaService } from '../../prisma/prisma.service';
import { JwtUser } from '../auth/types/jwt-user.type';
import { NotificationQueryDto } from './dto/notification-query.dto';
import { SavePushTokenDto } from './dto/save-push-token.dto';

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);
  private readonly firebaseApp?: App;

  constructor(
    private readonly prisma: PrismaService,
    private readonly configService: ConfigService,
  ) {
    this.firebaseApp = this.createFirebaseApp();
  }

  async savePushToken(user: JwtUser, dto: SavePushTokenDto) {
    const token = await this.prisma.pushToken.upsert({
      where: { token: dto.token },
      update: {
        userId: user.id,
        platform: dto.platform,
        isActive: true,
      },
      create: {
        userId: user.id,
        token: dto.token,
        platform: dto.platform,
      },
    });

    return this.toPushTokenResponse(token);
  }

  async findForUser(user: JwtUser, query: NotificationQueryDto) {
    const page = query.page ?? 1;
    const limit = Math.min(query.limit ?? 20, 50);
    const where: Prisma.NotificationWhereInput = {
      userId: user.id,
      ...(query.unreadOnly ? { isRead: false } : {}),
    };

    const [items, total] = await Promise.all([
      this.prisma.notification.findMany({
        where,
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.notification.count({ where }),
    ]);

    return {
      items: items.map((notification) =>
        this.toNotificationResponse(notification),
      ),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async markRead(user: JwtUser, id: string) {
    await this.assertOwnNotification(user.id, id);
    const notification = await this.prisma.notification.update({
      where: { id },
      data: { isRead: true },
    });
    return this.toNotificationResponse(notification);
  }

  async markAllRead(user: JwtUser) {
    await this.prisma.notification.updateMany({
      where: { userId: user.id, isRead: false },
      data: { isRead: true },
    });
    return { updated: true };
  }

  async delete(user: JwtUser, id: string) {
    await this.assertOwnNotification(user.id, id);
    await this.prisma.notification.delete({ where: { id } });
    return { deleted: true };
  }

  async createNotification(params: {
    userId: string;
    title: string;
    message: string;
    type: NotificationType;
    data?: Prisma.InputJsonValue;
    push?: boolean;
  }) {
    const notification = await this.prisma.notification.create({
      data: {
        userId: params.userId,
        title: params.title,
        message: params.message,
        type: params.type,
        data: params.data ?? Prisma.JsonNull,
      },
    });

    if (params.push ?? true) {
      await this.sendPushNotification(
        params.userId,
        params.title,
        params.message,
        this.normalizePushData(params.data),
      );
    }

    return this.toNotificationResponse(notification);
  }

  notifyProviderNewBooking(providerUserId: string, bookingId: string) {
    return this.createNotification({
      userId: providerUserId,
      title: 'New Booking Request',
      message: 'You have a new booking request.',
      type: NotificationType.BOOKING_CREATED,
      data: { bookingId },
    });
  }

  notifyCustomerBookingAccepted(customerId: string, bookingId: string) {
    return this.createNotification({
      userId: customerId,
      title: 'Booking Accepted',
      message: 'Your booking has been accepted.',
      type: NotificationType.BOOKING_ACCEPTED,
      data: { bookingId },
    });
  }

  notifyCustomerBookingRejected(customerId: string, bookingId: string) {
    return this.createNotification({
      userId: customerId,
      title: 'Booking Rejected',
      message: 'Your booking has been rejected.',
      type: NotificationType.BOOKING_REJECTED,
      data: { bookingId },
    });
  }

  notifyCustomerJobStarted(customerId: string, bookingId: string) {
    return this.createNotification({
      userId: customerId,
      title: 'Job Started',
      message: 'Your provider has started the job.',
      type: NotificationType.BOOKING_STARTED,
      data: { bookingId },
    });
  }

  notifyCustomerJobCompleted(customerId: string, bookingId: string) {
    return this.createNotification({
      userId: customerId,
      title: 'Job Completed',
      message: 'Your job has been completed.',
      type: NotificationType.BOOKING_COMPLETED,
      data: { bookingId },
    });
  }

  notifyProviderBookingCancelled(providerUserId: string, bookingId: string) {
    return this.createNotification({
      userId: providerUserId,
      title: 'Booking Cancelled',
      message: 'A customer cancelled a booking.',
      type: NotificationType.BOOKING_CANCELLED,
      data: { bookingId },
    });
  }

  notifyChatMessage(userId: string, chatId: string, senderName: string) {
    return this.createNotification({
      userId,
      title: 'New Message',
      message: `${senderName} sent you a message.`,
      type: NotificationType.CHAT_MESSAGE,
      data: { chatId },
    });
  }

  async sendPushNotification(
    userId: string,
    title: string,
    message: string,
    data?: Record<string, string>,
  ) {
    if (!this.firebaseApp) {
      this.logger.warn(
        'Firebase credentials are not configured. Saved database notification only.',
      );
      return;
    }

    const tokens = await this.prisma.pushToken.findMany({
      where: { userId, isActive: true },
    });

    await Promise.all(
      tokens.map(async (token) => {
        try {
          await getMessaging(this.firebaseApp).send({
            token: token.token,
            notification: { title, body: message },
            data: data ?? {},
          });
        } catch (error) {
          this.logger.warn(
            `Push notification failed for token ${token.id}: ${
              error instanceof Error ? error.message : String(error)
            }`,
          );
          await this.prisma.pushToken.update({
            where: { id: token.id },
            data: { isActive: false },
          });
        }
      }),
    );
  }

  private async assertOwnNotification(userId: string, id: string) {
    const notification = await this.prisma.notification.findFirst({
      where: { id, userId },
      select: { id: true },
    });

    if (!notification) {
      throw new NotFoundException('Notification not found.');
    }
  }

  private createFirebaseApp() {
    const projectId = this.configService.get<string>('FIREBASE_PROJECT_ID');
    const clientEmail = this.configService.get<string>('FIREBASE_CLIENT_EMAIL');
    const privateKey = this.configService
      .get<string>('FIREBASE_PRIVATE_KEY')
      ?.replace(/\\n/g, '\n');

    if (!projectId || !clientEmail || !privateKey) {
      return undefined;
    }

    if (getApps().length) {
      return getApps()[0];
    }

    return initializeApp({
      credential: cert({ projectId, clientEmail, privateKey }),
    });
  }

  private normalizePushData(data?: Prisma.InputJsonValue) {
    if (!data || typeof data !== 'object' || Array.isArray(data)) {
      return {};
    }

    return Object.entries(data).reduce<Record<string, string>>(
      (result, [key, value]) => ({
        ...result,
        [key]: String(value),
      }),
      {},
    );
  }

  private toNotificationResponse(notification: {
    id: string;
    title: string;
    message: string;
    type: NotificationType;
    isRead: boolean;
    data: Prisma.JsonValue;
    createdAt: Date;
  }) {
    return {
      id: notification.id,
      title: notification.title,
      message: notification.message,
      type: notification.type.toLowerCase(),
      isRead: notification.isRead,
      data: notification.data,
      createdAt: notification.createdAt,
    };
  }

  private toPushTokenResponse(token: {
    id: string;
    token: string;
    platform: string;
    isActive: boolean;
    createdAt: Date;
    updatedAt: Date;
  }) {
    return {
      id: token.id,
      token: token.token,
      platform: token.platform,
      isActive: token.isActive,
      createdAt: token.createdAt,
      updatedAt: token.updatedAt,
    };
  }
}
