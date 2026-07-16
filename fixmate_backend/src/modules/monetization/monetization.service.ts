import {
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  BoostStatus,
  BoostType,
  NotificationType,
  ProviderApprovalStatus,
  SubscriptionStatus,
  UserRole,
} from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { JwtUser } from '../auth/types/jwt-user.type';
import { NotificationsService } from '../notifications/notifications.service';
import {
  BoostTypeValue,
  CreateProviderBoostDto,
} from './dto/create-provider-boost.dto';
import {
  CreateSubscriptionDto,
  SubscriptionPlan,
} from './dto/create-subscription.dto';

@Injectable()
export class MonetizationService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
  ) {}

  async createProviderBoost(user: JwtUser, dto: CreateProviderBoostDto) {
    const provider = await this.getApprovedProvider(user);
    const startsAt = new Date();
    const endsAt = this.addDays(startsAt, dto.durationDays);
    const boostType = this.toBoostType(dto.boostType);

    const boost = await this.prisma.providerBoost.create({
      data: {
        providerId: provider.id,
        boostType,
        amount: this.boostPrice(dto.boostType, dto.durationDays),
        status: BoostStatus.ACTIVE,
        startsAt,
        endsAt,
      },
    });

    if (
      [BoostType.FEATURED, BoostType.TOP_SEARCH, BoostType.PRIORITY].includes(
        boostType,
      )
    ) {
      await this.prisma.providerProfile.update({
        where: { id: provider.id },
        data: { isFeatured: true },
      });
    }

    await this.notificationsService.createNotification({
      userId: provider.userId,
      title: 'Provider Boost Activated',
      message: 'Your provider boost is now active.',
      type: NotificationType.SYSTEM,
      data: { boostId: boost.id },
    });

    return this.toBoostResponse(boost);
  }

  async myBoosts(user: JwtUser) {
    const provider = await this.getProvider(user);
    await this.syncFeaturedFlag(provider.id);
    const boosts = await this.prisma.providerBoost.findMany({
      where: { providerId: provider.id },
      orderBy: { createdAt: 'desc' },
    });

    return boosts.map((boost) => this.toBoostResponse(boost));
  }

  async createSubscription(user: JwtUser, dto: CreateSubscriptionDto) {
    const provider = await this.getApprovedProvider(user);
    const startsAt = new Date();
    const endsAt = this.addDays(startsAt, 30);

    const subscription = await this.prisma.providerSubscription.create({
      data: {
        providerId: provider.id,
        planName: dto.planName,
        amount: this.subscriptionPrice(dto.planName),
        status: SubscriptionStatus.ACTIVE,
        startsAt,
        endsAt,
      },
    });

    await this.notificationsService.createNotification({
      userId: provider.userId,
      title: 'Subscription Activated',
      message: 'Your provider subscription is now active.',
      type: NotificationType.SYSTEM,
      data: { subscriptionId: subscription.id },
    });

    return this.toSubscriptionResponse(subscription);
  }

  async mySubscriptions(user: JwtUser) {
    const provider = await this.getProvider(user);
    const subscriptions = await this.prisma.providerSubscription.findMany({
      where: { providerId: provider.id },
      orderBy: { createdAt: 'desc' },
    });

    return subscriptions.map((subscription) =>
      this.toSubscriptionResponse(subscription),
    );
  }

  private async getProvider(user: JwtUser) {
    if (user.role !== UserRole.PROVIDER) {
      throw new ForbiddenException('Only providers can use monetization.');
    }

    const provider = await this.prisma.providerProfile.findUnique({
      where: { userId: user.id },
    });

    if (!provider) {
      throw new NotFoundException('Provider profile not found.');
    }

    return provider;
  }

  private async getApprovedProvider(user: JwtUser) {
    const provider = await this.getProvider(user);
    if (provider.approvalStatus !== ProviderApprovalStatus.APPROVED) {
      throw new ForbiddenException(
        'Only approved providers can activate boosts or subscriptions.',
      );
    }
    return provider;
  }

  private async syncFeaturedFlag(providerId: string) {
    const now = new Date();
    await this.prisma.providerBoost.updateMany({
      where: {
        providerId,
        status: BoostStatus.ACTIVE,
        endsAt: { lt: now },
      },
      data: { status: BoostStatus.EXPIRED },
    });

    const activeFeatured = await this.prisma.providerBoost.findFirst({
      where: {
        providerId,
        status: BoostStatus.ACTIVE,
        startsAt: { lte: now },
        endsAt: { gte: now },
      },
    });

    await this.prisma.providerProfile.update({
      where: { id: providerId },
      data: { isFeatured: Boolean(activeFeatured) },
    });
  }

  private addDays(date: Date, days: number) {
    const result = new Date(date);
    result.setDate(result.getDate() + days);
    return result;
  }

  private toBoostType(boostType: BoostTypeValue) {
    const map: Record<BoostTypeValue, BoostType> = {
      featured: BoostType.FEATURED,
      priority: BoostType.PRIORITY,
      top_search: BoostType.TOP_SEARCH,
    };
    return map[boostType];
  }

  private boostPrice(boostType: BoostTypeValue, durationDays: number) {
    const dailyPrice: Record<BoostTypeValue, number> = {
      featured: 500,
      priority: 700,
      top_search: 900,
    };
    return dailyPrice[boostType] * durationDays;
  }

  private subscriptionPrice(planName: SubscriptionPlan) {
    const prices: Record<SubscriptionPlan, number> = {
      basic: 1500,
      pro: 3000,
      business: 5000,
    };
    return prices[planName];
  }

  private toBoostResponse(boost: {
    id: string;
    providerId: string;
    boostType: BoostType;
    amount: unknown;
    status: BoostStatus;
    startsAt: Date;
    endsAt: Date;
    paymentId: string | null;
    createdAt: Date;
    updatedAt: Date;
  }) {
    return {
      id: boost.id,
      providerId: boost.providerId,
      boostType: boost.boostType.toLowerCase(),
      amount: boost.amount,
      status: boost.status.toLowerCase(),
      startsAt: boost.startsAt,
      endsAt: boost.endsAt,
      paymentId: boost.paymentId,
      createdAt: boost.createdAt,
      updatedAt: boost.updatedAt,
    };
  }

  private toSubscriptionResponse(subscription: {
    id: string;
    providerId: string;
    planName: string;
    amount: unknown;
    status: SubscriptionStatus;
    startsAt: Date;
    endsAt: Date;
    paymentId: string | null;
    createdAt: Date;
    updatedAt: Date;
  }) {
    return {
      id: subscription.id,
      providerId: subscription.providerId,
      planName: subscription.planName,
      amount: subscription.amount,
      status: subscription.status.toLowerCase(),
      startsAt: subscription.startsAt,
      endsAt: subscription.endsAt,
      paymentId: subscription.paymentId,
      createdAt: subscription.createdAt,
      updatedAt: subscription.updatedAt,
    };
  }
}
