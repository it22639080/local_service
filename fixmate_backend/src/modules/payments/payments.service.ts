import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import {
  BookingStatus,
  NotificationType,
  PaymentMethod,
  PaymentStatus,
  Prisma,
  UserRole,
} from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { JwtUser } from '../auth/types/jwt-user.type';
import { NotificationsService } from '../notifications/notifications.service';
import { CashPaymentDto } from './dto/cash-payment.dto';
import { ConfirmPaymentDto } from './dto/confirm-payment.dto';
import { CreatePaymentIntentDto } from './dto/create-payment-intent.dto';
import { PaymentQueryDto, PaymentStatusFilter } from './dto/payment-query.dto';
import { WebhookDto } from './dto/webhook.dto';

const paymentInclude = {
  booking: {
    select: {
      id: true,
      title: true,
      status: true,
      paymentStatus: true,
      estimatedPrice: true,
      finalPrice: true,
      scheduledDate: true,
      scheduledTime: true,
      category: {
        select: {
          id: true,
          name: true,
          icon: true,
        },
      },
    },
  },
  customer: {
    select: {
      id: true,
      fullName: true,
      email: true,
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
          profileImage: true,
        },
      },
    },
  },
} satisfies Prisma.PaymentInclude;

type PaymentWithRelations = Prisma.PaymentGetPayload<{
  include: typeof paymentInclude;
}>;

@Injectable()
export class PaymentsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly configService: ConfigService,
    private readonly notificationsService: NotificationsService,
  ) {}

  async createIntent(customer: JwtUser, dto: CreatePaymentIntentDto) {
    const booking = await this.getPayableBooking(customer, dto.bookingId);
    await this.assertNotAlreadyPaid(booking.id);

    const amount = this.resolveBookingAmount(booking);
    const commission = this.calculateCommission(amount);
    const paymentMethod = this.toPaymentMethod(dto.paymentMethod);
    const gatewayConfigured = this.isGatewayConfigured(dto.paymentMethod);

    const payment = await this.prisma.payment.create({
      data: {
        bookingId: booking.id,
        customerId: booking.customerId,
        providerId: booking.providerId,
        amount,
        platformCommission: commission,
        providerAmount: amount - commission,
        paymentMethod,
        paymentStatus: PaymentStatus.PENDING,
        transactionId: this.mockTransactionId(dto.paymentMethod),
        gatewayResponse: {
          mode: gatewayConfigured ? 'gateway_ready' : 'mock',
          provider: dto.paymentMethod,
        },
      },
      include: paymentInclude,
    });

    return {
      payment: this.toPaymentResponse(payment),
      gateway: dto.paymentMethod,
      mode: gatewayConfigured ? 'gateway_ready' : 'mock',
      clientSecret: gatewayConfigured ? null : `mock_secret_${payment.id}`,
      message: gatewayConfigured
        ? 'Gateway credentials found. Wire real SDK confirmation next.'
        : 'Demo payment mode. Confirm this payment with the mock transaction.',
    };
  }

  async confirm(customer: JwtUser, dto: ConfirmPaymentDto) {
    const booking = await this.getPayableBooking(customer, dto.bookingId);
    await this.assertNotAlreadyPaid(booking.id);

    const payment = await this.prisma.$transaction(async (tx) => {
      const amount = this.resolveBookingAmount(booking);
      const commission = this.calculateCommission(amount);
      const existingPending = await tx.payment.findFirst({
        where: {
          bookingId: booking.id,
          customerId: customer.id,
          paymentStatus: PaymentStatus.PENDING,
        },
        orderBy: { createdAt: 'desc' },
      });

      const data = {
        bookingId: booking.id,
        customerId: booking.customerId,
        providerId: booking.providerId,
        amount,
        platformCommission: commission,
        providerAmount: amount - commission,
        paymentMethod: this.toPaymentMethod(dto.paymentMethod),
        paymentStatus: PaymentStatus.PAID,
        transactionId: dto.transactionId.trim(),
        gatewayResponse:
          (dto.gatewayResponse as Prisma.InputJsonValue | undefined) ??
          Prisma.JsonNull,
        paidAt: new Date(),
      };

      const saved = existingPending
        ? await tx.payment.update({
            where: { id: existingPending.id },
            data,
            include: paymentInclude,
          })
        : await tx.payment.create({
            data,
            include: paymentInclude,
          });

      await tx.booking.update({
        where: { id: booking.id },
        data: { paymentStatus: PaymentStatus.PAID },
      });

      return saved;
    });

    await this.notifyPaymentSuccessful(payment);

    return this.toPaymentResponse(payment);
  }

  async cash(customer: JwtUser, dto: CashPaymentDto) {
    const booking = await this.getPayableBooking(customer, dto.bookingId);
    await this.assertNotAlreadyPaid(booking.id);

    const payment = await this.prisma.$transaction(async (tx) => {
      const amount = this.resolveBookingAmount(booking);
      const commission = this.calculateCommission(amount);

      const saved = await tx.payment.create({
        data: {
          bookingId: booking.id,
          customerId: booking.customerId,
          providerId: booking.providerId,
          amount,
          platformCommission: commission,
          providerAmount: amount - commission,
          paymentMethod: PaymentMethod.CASH,
          paymentStatus: PaymentStatus.CASH,
          transactionId: this.mockTransactionId('cash'),
          gatewayResponse: { mode: 'cash_on_service' },
          paidAt: new Date(),
        },
        include: paymentInclude,
      });

      await tx.booking.update({
        where: { id: booking.id },
        data: { paymentStatus: PaymentStatus.CASH },
      });

      return saved;
    });

    await this.notifyCashPaymentSelected(payment);

    return this.toPaymentResponse(payment);
  }

  async history(user: JwtUser, query: PaymentQueryDto) {
    const page = query.page ?? 1;
    const limit = Math.min(query.limit ?? 10, 50);
    const where: Prisma.PaymentWhereInput = {
      ...(user.role === UserRole.CUSTOMER ? { customerId: user.id } : {}),
      ...(user.role === UserRole.PROVIDER
        ? { provider: { userId: user.id } }
        : {}),
      ...(query.status
        ? { paymentStatus: this.toPrismaStatus(query.status) }
        : {}),
    };

    if (user.role !== UserRole.CUSTOMER && user.role !== UserRole.PROVIDER) {
      throw new ForbiddenException(
        'Payment history is only available to customers and providers.',
      );
    }

    const [items, total] = await Promise.all([
      this.prisma.payment.findMany({
        where,
        include: paymentInclude,
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.payment.count({ where }),
    ]);

    return {
      items: items.map((payment) => this.toPaymentResponse(payment)),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async findOne(user: JwtUser, id: string) {
    const payment = await this.prisma.payment.findUnique({
      where: { id },
      include: paymentInclude,
    });

    if (!payment) {
      throw new NotFoundException('Payment not found.');
    }

    if (user.role === UserRole.CUSTOMER && payment.customerId !== user.id) {
      throw new ForbiddenException('You can only view your own payments.');
    }

    if (
      user.role === UserRole.PROVIDER &&
      payment.provider.userId !== user.id
    ) {
      throw new ForbiddenException('You can only view your provider payments.');
    }

    if (user.role !== UserRole.CUSTOMER && user.role !== UserRole.PROVIDER) {
      throw new ForbiddenException('Payment details are private.');
    }

    return this.toPaymentResponse(payment);
  }

  webhook(dto: WebhookDto) {
    return {
      received: true,
      mode: 'placeholder',
      eventType: dto.eventType ?? 'unknown',
      message:
        'Webhook received. Add Stripe/PayHere signature verification before production.',
    };
  }

  async providerEarningsSummary(user: JwtUser) {
    if (user.role !== UserRole.PROVIDER) {
      throw new ForbiddenException('Only providers can view earnings.');
    }

    const provider = await this.prisma.providerProfile.findUnique({
      where: { userId: user.id },
    });

    if (!provider) {
      throw new NotFoundException('Provider profile not found.');
    }

    return this.getProviderEarnings(provider.id);
  }

  async getProviderEarnings(providerId: string) {
    const startOfMonth = new Date();
    startOfMonth.setDate(1);
    startOfMonth.setHours(0, 0, 0, 0);

    const payments = await this.prisma.payment.findMany({
      where: {
        providerId,
        paymentStatus: { in: [PaymentStatus.PAID, PaymentStatus.CASH] },
      },
      include: paymentInclude,
      orderBy: { createdAt: 'desc' },
    });

    const completedJobs = await this.prisma.booking.count({
      where: { providerId, status: BookingStatus.COMPLETED },
    });

    const totalEarnings = payments.reduce(
      (sum, payment) => sum + Number(payment.providerAmount),
      0,
    );
    const thisMonthEarnings = payments
      .filter((payment) => payment.createdAt >= startOfMonth)
      .reduce((sum, payment) => sum + Number(payment.providerAmount), 0);
    const platformCommissionTotal = payments.reduce(
      (sum, payment) => sum + Number(payment.platformCommission),
      0,
    );

    return {
      totalEarnings,
      thisMonthEarnings,
      pendingPayout: totalEarnings,
      platformCommissionTotal,
      completedJobs,
      paidJobs: payments.filter(
        (payment) => payment.paymentStatus === PaymentStatus.PAID,
      ).length,
      cashJobs: payments.filter(
        (payment) => payment.paymentStatus === PaymentStatus.CASH,
      ).length,
      onlineJobs: payments.filter(
        (payment) => payment.paymentMethod !== PaymentMethod.CASH,
      ).length,
      recentPayments: payments
        .slice(0, 10)
        .map((payment) => this.toPaymentResponse(payment)),
      payoutStatus: 'placeholder',
    };
  }

  private async getPayableBooking(user: JwtUser, bookingId: string) {
    if (user.role !== UserRole.CUSTOMER) {
      throw new ForbiddenException('Only customers can pay for bookings.');
    }

    const booking = await this.prisma.booking.findUnique({
      where: { id: bookingId },
      include: {
        provider: {
          include: {
            user: true,
          },
        },
      },
    });

    if (!booking) {
      throw new NotFoundException('Booking not found.');
    }

    if (booking.customerId !== user.id) {
      throw new ForbiddenException('You can only pay for your own bookings.');
    }

    const payableStatuses: BookingStatus[] = [
      BookingStatus.ACCEPTED,
      BookingStatus.IN_PROGRESS,
      BookingStatus.COMPLETED,
    ];
    if (!payableStatuses.includes(booking.status)) {
      throw new BadRequestException(
        'Booking must be accepted, in progress, or completed before payment.',
      );
    }

    const completedPaymentStatuses: PaymentStatus[] = [
      PaymentStatus.CASH,
      PaymentStatus.PAID,
    ];
    if (completedPaymentStatuses.includes(booking.paymentStatus)) {
      throw new BadRequestException('This booking is already paid.');
    }

    return booking;
  }

  private async assertNotAlreadyPaid(bookingId: string) {
    const paidPayment = await this.prisma.payment.findFirst({
      where: {
        bookingId,
        paymentStatus: { in: [PaymentStatus.CASH, PaymentStatus.PAID] },
      },
    });

    if (paidPayment) {
      throw new BadRequestException(
        'This booking already has a completed payment.',
      );
    }
  }

  private resolveBookingAmount(booking: {
    estimatedPrice: Prisma.Decimal | null;
    finalPrice: Prisma.Decimal | null;
  }) {
    const amount = Number(booking.finalPrice ?? booking.estimatedPrice ?? 0);
    if (!Number.isFinite(amount) || amount <= 0) {
      throw new BadRequestException(
        'Booking needs an estimated or final price before payment.',
      );
    }
    return amount;
  }

  private calculateCommission(amount: number) {
    const percentage = Number(
      this.configService.get<string>('PLATFORM_COMMISSION_PERCENTAGE') ?? 10,
    );
    const safePercentage = Number.isFinite(percentage) ? percentage : 10;
    return Number(((amount * safePercentage) / 100).toFixed(2));
  }

  private isGatewayConfigured(method: string) {
    if (method === 'stripe') {
      return Boolean(this.configService.get<string>('STRIPE_SECRET_KEY'));
    }

    if (method === 'payhere') {
      return Boolean(
        this.configService.get<string>('PAYHERE_MERCHANT_ID') &&
        this.configService.get<string>('PAYHERE_SECRET'),
      );
    }

    return false;
  }

  private toPaymentMethod(method: string) {
    const map: Record<string, PaymentMethod> = {
      cash: PaymentMethod.CASH,
      stripe: PaymentMethod.STRIPE,
      payhere: PaymentMethod.PAYHERE,
    };
    return map[method] ?? PaymentMethod.STRIPE;
  }

  private toPrismaStatus(status: PaymentStatusFilter) {
    const map: Record<PaymentStatusFilter, PaymentStatus> = {
      pending: PaymentStatus.PENDING,
      cash: PaymentStatus.CASH,
      paid: PaymentStatus.PAID,
      failed: PaymentStatus.FAILED,
      refunded: PaymentStatus.REFUNDED,
      cancelled: PaymentStatus.CANCELLED,
    };
    return map[status];
  }

  private mockTransactionId(method: string) {
    return `${method}_${Date.now()}`;
  }

  private async notifyPaymentSuccessful(payment: PaymentWithRelations) {
    await Promise.all([
      this.notificationsService.createNotification({
        userId: payment.customerId,
        title: 'Payment Successful',
        message: 'Your booking payment was completed successfully.',
        type: NotificationType.SYSTEM,
        data: { paymentId: payment.id, bookingId: payment.bookingId },
      }),
      this.notificationsService.createNotification({
        userId: payment.provider.userId,
        title: 'Payment Received',
        message: 'A customer completed an online payment.',
        type: NotificationType.SYSTEM,
        data: { paymentId: payment.id, bookingId: payment.bookingId },
      }),
    ]);
  }

  private async notifyCashPaymentSelected(payment: PaymentWithRelations) {
    await this.notificationsService.createNotification({
      userId: payment.provider.userId,
      title: 'Cash Payment Selected',
      message: 'A customer selected cash payment for a booking.',
      type: NotificationType.SYSTEM,
      data: { paymentId: payment.id, bookingId: payment.bookingId },
    });
  }

  private toPaymentResponse(payment: PaymentWithRelations) {
    return {
      id: payment.id,
      bookingId: payment.bookingId,
      customer: payment.customer,
      provider: {
        id: payment.provider.id,
        businessName: payment.provider.businessName,
        user: payment.provider.user,
      },
      booking: {
        id: payment.booking.id,
        title: payment.booking.title,
        status: payment.booking.status.toLowerCase(),
        paymentStatus: payment.booking.paymentStatus.toLowerCase(),
        estimatedPrice: payment.booking.estimatedPrice,
        finalPrice: payment.booking.finalPrice,
        scheduledDate: payment.booking.scheduledDate,
        scheduledTime: payment.booking.scheduledTime,
        category: payment.booking.category,
      },
      amount: payment.amount,
      platformCommission: payment.platformCommission,
      providerAmount: payment.providerAmount,
      paymentMethod: payment.paymentMethod.toLowerCase(),
      paymentStatus: payment.paymentStatus.toLowerCase(),
      transactionId: payment.transactionId,
      gatewayResponse: payment.gatewayResponse,
      paidAt: payment.paidAt,
      createdAt: payment.createdAt,
      updatedAt: payment.updatedAt,
    };
  }
}
