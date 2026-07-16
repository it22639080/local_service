import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  Booking,
  BookingStatus,
  PaymentStatus,
  Prisma,
  ProviderApprovalStatus,
  UserRole,
} from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { JwtUser } from '../auth/types/jwt-user.type';
import { ChatsService } from '../chats/chats.service';
import { NotificationsService } from '../notifications/notifications.service';
import { BookingQueryDto, BookingStatusFilter } from './dto/booking-query.dto';
import { CancelBookingDto } from './dto/cancel-booking.dto';
import { CreateBookingDto } from './dto/create-booking.dto';
import { UpdateBookingStatusDto } from './dto/update-booking-status.dto';

type BookingWithRelations = Booking & {
  customer: {
    id: string;
    fullName: string;
    email: string;
    phone: string;
    profileImage: string | null;
  };
  provider: {
    id: string;
    businessName: string;
    userId: string;
    user: {
      id: string;
      fullName: string;
      email: string;
      phone: string;
      profileImage: string | null;
    };
  };
  category: {
    id: string;
    name: string;
    slug: string;
    icon: string | null;
    description: string | null;
  };
};

const bookingInclude = {
  customer: {
    select: {
      id: true,
      fullName: true,
      email: true,
      phone: true,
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
          email: true,
          phone: true,
          profileImage: true,
        },
      },
    },
  },
  category: {
    select: {
      id: true,
      name: true,
      slug: true,
      icon: true,
      description: true,
    },
  },
} satisfies Prisma.BookingInclude;

@Injectable()
export class BookingsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly notificationsService: NotificationsService,
    private readonly chatsService: ChatsService,
  ) {}

  async create(customer: JwtUser, dto: CreateBookingDto) {
    this.assertRole(
      customer,
      UserRole.CUSTOMER,
      'Only customers can create bookings.',
    );

    const booking = await this.prisma.$transaction(async (tx) => {
      const provider = await tx.providerProfile.findUnique({
        where: { id: dto.providerId },
        include: {
          user: true,
          categories: {
            where: { id: dto.categoryId },
          },
        },
      });

      if (!provider) {
        throw new NotFoundException('Provider not found.');
      }

      if (provider.userId === customer.id) {
        throw new BadRequestException('Customer cannot book themselves.');
      }

      if (
        !provider.user.isActive ||
        provider.approvalStatus !== ProviderApprovalStatus.APPROVED
      ) {
        throw new BadRequestException('Provider is not approved for bookings.');
      }

      const category = await tx.category.findUnique({
        where: { id: dto.categoryId },
      });

      if (!category?.isActive) {
        throw new BadRequestException('Category is invalid or inactive.');
      }

      if (provider.categories.length === 0) {
        throw new BadRequestException(
          'Provider does not offer the selected category.',
        );
      }

      return tx.booking.create({
        data: {
          customerId: customer.id,
          providerId: provider.id,
          categoryId: category.id,
          title: dto.title.trim(),
          description: dto.description.trim(),
          address: dto.address.trim(),
          latitude: dto.latitude,
          longitude: dto.longitude,
          scheduledDate: new Date(dto.scheduledDate),
          scheduledTime: dto.scheduledTime.trim(),
          estimatedPrice: dto.estimatedPrice,
          status: BookingStatus.PENDING,
          paymentStatus:
            dto.paymentMethod === 'cash'
              ? PaymentStatus.CASH
              : PaymentStatus.PENDING,
        },
        include: bookingInclude,
      });
    });

    await this.notificationsService.notifyProviderNewBooking(
      booking.provider.userId,
      booking.id,
    );

    return this.toBookingResponse(booking);
  }

  async findMyBookings(user: JwtUser, query: BookingQueryDto) {
    this.assertRole(
      user,
      UserRole.CUSTOMER,
      'Only customers can view customer bookings.',
    );
    return this.findPaginated({
      query,
      where: { customerId: user.id },
    });
  }

  async findProviderRequests(user: JwtUser, query: BookingQueryDto) {
    const provider = await this.getProviderForUser(user);
    return this.findPaginated({
      query,
      where: { providerId: provider.id, status: BookingStatus.PENDING },
    });
  }

  async findProviderJobs(user: JwtUser, query: BookingQueryDto) {
    const provider = await this.getProviderForUser(user);
    return this.findPaginated({
      query,
      where: {
        providerId: provider.id,
        status: { in: [BookingStatus.ACCEPTED, BookingStatus.IN_PROGRESS] },
      },
    });
  }

  async findOneForUser(user: JwtUser, id: string) {
    const booking = await this.findBookingOrThrow(id);

    if (user.role === UserRole.CUSTOMER && booking.customerId !== user.id) {
      throw new ForbiddenException('You can only view your own bookings.');
    }

    if (user.role === UserRole.PROVIDER) {
      const provider = await this.getProviderForUser(user);
      if (booking.providerId !== provider.id) {
        throw new ForbiddenException('You can only view assigned bookings.');
      }
    }

    if (user.role !== UserRole.CUSTOMER && user.role !== UserRole.PROVIDER) {
      throw new ForbiddenException(
        'This booking route is for customers and providers.',
      );
    }

    return this.toBookingResponse(booking);
  }

  async cancel(user: JwtUser, id: string, dto: CancelBookingDto) {
    this.assertRole(
      user,
      UserRole.CUSTOMER,
      'Only customers can cancel bookings.',
    );

    const booking = await this.findBookingOrThrow(id);
    if (booking.customerId !== user.id) {
      throw new ForbiddenException('You can only cancel your own bookings.');
    }

    this.assertStatusIn(booking, [
      BookingStatus.PENDING,
      BookingStatus.ACCEPTED,
    ]);

    const updated = await this.prisma.booking.update({
      where: { id },
      data: {
        status: BookingStatus.CANCELLED,
        cancellationReason: dto.reason?.trim(),
        cancelledAt: new Date(),
      },
      include: bookingInclude,
    });

    await this.notificationsService.notifyProviderBookingCancelled(
      updated.provider.userId,
      updated.id,
    );

    return this.toBookingResponse(updated);
  }

  async accept(providerUser: JwtUser, id: string) {
    const booking = await this.updateProviderBookingStatus({
      providerUser,
      id,
      allowedCurrentStatuses: [BookingStatus.PENDING],
      data: { status: BookingStatus.ACCEPTED },
    });

    await this.notificationsService.notifyCustomerBookingAccepted(
      booking.customerId,
      booking.id,
    );
    await this.chatsService.createForAcceptedBooking(booking.id);

    return this.toBookingResponse(booking);
  }

  async reject(providerUser: JwtUser, id: string, dto: UpdateBookingStatusDto) {
    const booking = await this.updateProviderBookingStatus({
      providerUser,
      id,
      allowedCurrentStatuses: [BookingStatus.PENDING],
      data: {
        status: BookingStatus.REJECTED,
        rejectionReason: dto.reason?.trim(),
      },
    });

    await this.notificationsService.notifyCustomerBookingRejected(
      booking.customerId,
      booking.id,
    );

    return this.toBookingResponse(booking);
  }

  async start(providerUser: JwtUser, id: string) {
    const booking = await this.updateProviderBookingStatus({
      providerUser,
      id,
      allowedCurrentStatuses: [BookingStatus.ACCEPTED],
      data: {
        status: BookingStatus.IN_PROGRESS,
        startedAt: new Date(),
      },
    });

    await this.notificationsService.notifyCustomerJobStarted(
      booking.customerId,
      booking.id,
    );

    return this.toBookingResponse(booking);
  }

  async complete(
    providerUser: JwtUser,
    id: string,
    dto: UpdateBookingStatusDto,
  ) {
    const booking = await this.updateProviderBookingStatus({
      providerUser,
      id,
      allowedCurrentStatuses: [BookingStatus.IN_PROGRESS],
      data: {
        status: BookingStatus.COMPLETED,
        completedAt: new Date(),
        ...(dto.finalPrice !== undefined ? { finalPrice: dto.finalPrice } : {}),
      },
    });

    await this.prisma.providerProfile.update({
      where: { id: booking.providerId },
      data: { completedJobs: { increment: 1 } },
    });

    await this.notificationsService.notifyCustomerJobCompleted(
      booking.customerId,
      booking.id,
    );

    return this.toBookingResponse(booking);
  }

  async findAllForAdmin(query: BookingQueryDto) {
    return this.findPaginated({
      query,
      where: {},
      allowAdminFilters: true,
    });
  }

  async findOneForAdmin(id: string) {
    return this.toBookingResponse(await this.findBookingOrThrow(id));
  }

  private async updateProviderBookingStatus(params: {
    providerUser: JwtUser;
    id: string;
    allowedCurrentStatuses: BookingStatus[];
    data: Prisma.BookingUpdateInput;
  }) {
    const provider = await this.getProviderForUser(params.providerUser);
    const booking = await this.findBookingOrThrow(params.id);

    if (booking.providerId !== provider.id) {
      throw new ForbiddenException(
        'You can only manage bookings assigned to you.',
      );
    }

    this.assertStatusIn(booking, params.allowedCurrentStatuses);

    return this.prisma.booking.update({
      where: { id: params.id },
      data: params.data,
      include: bookingInclude,
    });
  }

  private async findPaginated(params: {
    query: BookingQueryDto;
    where: Prisma.BookingWhereInput;
    allowAdminFilters?: boolean;
  }) {
    const page = params.query.page ?? 1;
    const limit = Math.min(params.query.limit ?? 10, 50);
    const where = this.buildBookingWhere(
      params.where,
      params.query,
      params.allowAdminFilters ?? false,
    );

    const [items, total] = await Promise.all([
      this.prisma.booking.findMany({
        where,
        include: bookingInclude,
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.booking.count({ where }),
    ]);

    return {
      items: items.map((booking) => this.toBookingResponse(booking)),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  private buildBookingWhere(
    baseWhere: Prisma.BookingWhereInput,
    query: BookingQueryDto,
    allowAdminFilters: boolean,
  ): Prisma.BookingWhereInput {
    const where: Prisma.BookingWhereInput = { ...baseWhere };

    if (query.status) {
      where.status = this.toPrismaStatus(query.status);
    }

    if (query.categoryId) {
      where.categoryId = query.categoryId;
    }

    if (allowAdminFilters && query.providerId) {
      where.providerId = query.providerId;
    }

    if (allowAdminFilters && query.customerId) {
      where.customerId = query.customerId;
    }

    if (query.fromDate || query.toDate) {
      where.scheduledDate = {
        ...(query.fromDate ? { gte: new Date(query.fromDate) } : {}),
        ...(query.toDate ? { lte: new Date(query.toDate) } : {}),
      };
    }

    if (allowAdminFilters && query.search?.trim()) {
      const search = query.search.trim();
      where.OR = [
        { id: { contains: search, mode: 'insensitive' } },
        { title: { contains: search, mode: 'insensitive' } },
        { description: { contains: search, mode: 'insensitive' } },
        { address: { contains: search, mode: 'insensitive' } },
        { customer: { fullName: { contains: search, mode: 'insensitive' } } },
        { customer: { email: { contains: search, mode: 'insensitive' } } },
        {
          provider: {
            businessName: { contains: search, mode: 'insensitive' },
          },
        },
        { category: { name: { contains: search, mode: 'insensitive' } } },
      ];
    }

    return where;
  }

  private async findBookingOrThrow(id: string) {
    const booking = await this.prisma.booking.findUnique({
      where: { id },
      include: bookingInclude,
    });

    if (!booking) {
      throw new NotFoundException('Booking not found.');
    }

    return booking;
  }

  private async getProviderForUser(user: JwtUser) {
    this.assertRole(
      user,
      UserRole.PROVIDER,
      'Only providers can manage bookings.',
    );

    const provider = await this.prisma.providerProfile.findUnique({
      where: { userId: user.id },
    });

    if (!provider) {
      throw new ForbiddenException('Provider profile is required.');
    }

    return provider;
  }

  private assertRole(user: JwtUser, role: UserRole, message: string) {
    if (user.role !== role) {
      throw new ForbiddenException(message);
    }
  }

  private assertStatusIn(booking: Booking, allowedStatuses: BookingStatus[]) {
    if (
      booking.status === BookingStatus.REJECTED ||
      booking.status === BookingStatus.CANCELLED
    ) {
      throw new BadRequestException('This booking can no longer be updated.');
    }

    if (booking.status === BookingStatus.COMPLETED) {
      throw new BadRequestException('Completed bookings cannot be updated.');
    }

    if (!allowedStatuses.includes(booking.status)) {
      throw new BadRequestException(
        `Booking must be ${allowedStatuses
          .map((status) => this.toApiStatus(status))
          .join(' or ')} for this action.`,
      );
    }
  }

  private toPrismaStatus(status: BookingStatusFilter): BookingStatus {
    const statusMap: Record<BookingStatusFilter, BookingStatus> = {
      pending: BookingStatus.PENDING,
      accepted: BookingStatus.ACCEPTED,
      rejected: BookingStatus.REJECTED,
      in_progress: BookingStatus.IN_PROGRESS,
      completed: BookingStatus.COMPLETED,
      cancelled: BookingStatus.CANCELLED,
      disputed: BookingStatus.DISPUTED,
    };

    return statusMap[status];
  }

  private toApiStatus(status: BookingStatus) {
    return status.toLowerCase();
  }

  private toApiPaymentStatus(status: PaymentStatus) {
    return status.toLowerCase();
  }

  private toBookingResponse(booking: BookingWithRelations) {
    return {
      id: booking.id,
      customer: booking.customer,
      provider: {
        id: booking.provider.id,
        businessName: booking.provider.businessName,
        user: booking.provider.user,
      },
      category: booking.category,
      title: booking.title,
      description: booking.description,
      address: booking.address,
      latitude: booking.latitude,
      longitude: booking.longitude,
      scheduledDate: booking.scheduledDate,
      scheduledTime: booking.scheduledTime,
      status: this.toApiStatus(booking.status),
      paymentStatus: this.toApiPaymentStatus(booking.paymentStatus),
      estimatedPrice: booking.estimatedPrice,
      finalPrice: booking.finalPrice,
      cancellationReason: booking.cancellationReason,
      rejectionReason: booking.rejectionReason,
      startedAt: booking.startedAt,
      completedAt: booking.completedAt,
      cancelledAt: booking.cancelledAt,
      createdAt: booking.createdAt,
      updatedAt: booking.updatedAt,
    };
  }
}
