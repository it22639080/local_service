import { Injectable, NotFoundException } from '@nestjs/common';
import {
  BookingStatus,
  BoostStatus,
  ComplaintStatus,
  PaymentMethod,
  PaymentStatus,
  Prisma,
  ProviderApprovalStatus,
  SubscriptionStatus,
  UserRole,
} from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { AdminQueryDto } from './dto/admin-query.dto';
import { ComplaintActionDto } from './dto/complaint-action.dto';

@Injectable()
export class AdminService {
  constructor(private readonly prisma: PrismaService) {}

  async dashboard() {
    const [
      totalUsers,
      totalCustomers,
      totalProviders,
      pendingProviders,
      totalBookings,
      completedBookings,
      openComplaints,
      payments,
      recentBookings,
      recentComplaints,
      recentPayments,
      pendingProviderRows,
    ] = await Promise.all([
      this.prisma.user.count(),
      this.prisma.user.count({ where: { role: UserRole.CUSTOMER } }),
      this.prisma.providerProfile.count(),
      this.prisma.providerProfile.count({
        where: { approvalStatus: ProviderApprovalStatus.PENDING },
      }),
      this.prisma.booking.count(),
      this.prisma.booking.count({ where: { status: BookingStatus.COMPLETED } }),
      this.prisma.complaint.count({ where: { status: ComplaintStatus.OPEN } }),
      this.prisma.payment.findMany({
        where: {
          paymentStatus: { in: [PaymentStatus.PAID, PaymentStatus.CASH] },
        },
      }),
      this.prisma.booking.findMany({
        take: 5,
        orderBy: { createdAt: 'desc' },
        include: this.bookingInclude(),
      }),
      this.prisma.complaint.findMany({
        take: 5,
        orderBy: { createdAt: 'desc' },
        include: this.complaintInclude(),
      }),
      this.prisma.payment.findMany({
        take: 5,
        orderBy: { createdAt: 'desc' },
        include: this.paymentInclude(),
      }),
      this.prisma.providerProfile.findMany({
        where: { approvalStatus: ProviderApprovalStatus.PENDING },
        take: 5,
        orderBy: { createdAt: 'asc' },
        include: this.providerInclude(),
      }),
    ]);

    const totalRevenue = payments.reduce(
      (sum, payment) => sum + Number(payment.amount),
      0,
    );

    return {
      stats: {
        totalUsers,
        totalCustomers,
        totalProviders,
        pendingProviders,
        totalBookings,
        completedBookings,
        totalRevenue,
        openComplaints,
      },
      charts: {
        bookingStatus: await this.bookingStatusChart(),
        revenue: await this.revenueChart(),
        userGrowth: await this.userGrowthChart(),
        providerApproval: await this.providerApprovalChart(),
      },
      recentBookings: recentBookings.map((booking) => this.toBooking(booking)),
      recentComplaints: recentComplaints.map((complaint) =>
        this.toComplaint(complaint),
      ),
      recentPayments: recentPayments.map((payment) => this.toPayment(payment)),
      pendingProviders: pendingProviderRows.map((provider) =>
        this.toProvider(provider),
      ),
    };
  }

  async users(query: AdminQueryDto) {
    const where: Prisma.UserWhereInput = {
      ...(query.role ? { role: this.toUserRole(query.role) } : {}),
      ...(query.status === 'active' ? { isActive: true } : {}),
      ...(query.status === 'suspended' ? { isActive: false } : {}),
      ...(query.search
        ? {
            OR: [
              { fullName: { contains: query.search, mode: 'insensitive' } },
              { email: { contains: query.search, mode: 'insensitive' } },
              { phone: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    return this.paginate(
      query,
      () =>
        this.prisma.user.findMany({
          where,
          orderBy: { createdAt: 'desc' },
          skip: this.skip(query),
          take: this.take(query),
          select: this.safeUserSelect(),
        }),
      () => this.prisma.user.count({ where }),
    );
  }

  async userById(id: string) {
    const user = await this.prisma.user.findUnique({
      where: { id },
      select: this.safeUserSelect(),
    });
    if (!user) throw new NotFoundException('User not found.');
    return user;
  }

  async setUserActive(id: string, isActive: boolean) {
    await this.userById(id);
    return this.prisma.user.update({
      where: { id },
      data: { isActive },
      select: this.safeUserSelect(),
    });
  }

  async payments(query: AdminQueryDto) {
    const where: Prisma.PaymentWhereInput = {
      ...(query.status
        ? { paymentStatus: this.toPaymentStatus(query.status) }
        : {}),
      ...(query.method
        ? { paymentMethod: this.toPaymentMethod(query.method) }
        : {}),
      ...(query.fromDate || query.toDate
        ? {
            createdAt: {
              ...(query.fromDate ? { gte: new Date(query.fromDate) } : {}),
              ...(query.toDate ? { lte: new Date(query.toDate) } : {}),
            },
          }
        : {}),
    };

    return this.paginate(
      query,
      () =>
        this.prisma.payment
          .findMany({
            where,
            include: this.paymentInclude(),
            orderBy: { createdAt: 'desc' },
            skip: this.skip(query),
            take: this.take(query),
          })
          .then((payments) =>
            payments.map((payment) => this.toPayment(payment)),
          ),
      () => this.prisma.payment.count({ where }),
    );
  }

  async revenue() {
    const payments = await this.prisma.payment.findMany({
      where: {
        paymentStatus: { in: [PaymentStatus.PAID, PaymentStatus.CASH] },
      },
    });

    return {
      totalRevenue: payments.reduce((sum, row) => sum + Number(row.amount), 0),
      platformCommission: payments.reduce(
        (sum, row) => sum + Number(row.platformCommission),
        0,
      ),
      providerPayouts: payments.reduce(
        (sum, row) => sum + Number(row.providerAmount),
        0,
      ),
      cashPayments: payments.filter(
        (row) => row.paymentMethod === PaymentMethod.CASH,
      ).length,
      onlinePayments: payments.filter(
        (row) => row.paymentMethod !== PaymentMethod.CASH,
      ).length,
      chart: await this.revenueChart(),
    };
  }

  async reviews(query: AdminQueryDto) {
    const where: Prisma.ReviewWhereInput = {
      ...(query.status === 'hidden' ? { isHidden: true } : {}),
      ...(query.status === 'visible' ? { isHidden: false } : {}),
    };

    return this.paginate(
      query,
      () =>
        this.prisma.review.findMany({
          where,
          include: {
            user: { select: this.safeUserSelect() },
            booking: { include: this.bookingInclude() },
          },
          orderBy: { createdAt: 'desc' },
          skip: this.skip(query),
          take: this.take(query),
        }),
      () => this.prisma.review.count({ where }),
    );
  }

  async hideReview(id: string) {
    return this.prisma.review.update({
      where: { id },
      data: { isHidden: true },
    });
  }

  async deleteReview(id: string) {
    await this.prisma.review.delete({ where: { id } });
    return { deleted: true };
  }

  async complaints(query: AdminQueryDto) {
    const where: Prisma.ComplaintWhereInput = {
      ...(query.status ? { status: this.toComplaintStatus(query.status) } : {}),
      ...(query.search
        ? {
            OR: [
              { reason: { contains: query.search, mode: 'insensitive' } },
              { description: { contains: query.search, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    return this.paginate(
      query,
      () =>
        this.prisma.complaint
          .findMany({
            where,
            include: this.complaintInclude(),
            orderBy: { createdAt: 'desc' },
            skip: this.skip(query),
            take: this.take(query),
          })
          .then((items) =>
            items.map((complaint) => this.toComplaint(complaint)),
          ),
      () => this.prisma.complaint.count({ where }),
    );
  }

  async complaintById(id: string) {
    const complaint = await this.prisma.complaint.findUnique({
      where: { id },
      include: this.complaintInclude(),
    });
    if (!complaint) throw new NotFoundException('Complaint not found.');
    return this.toComplaint(complaint);
  }

  async resolveComplaint(id: string, dto: ComplaintActionDto) {
    await this.complaintById(id);
    const status = this.toComplaintStatus(dto.status ?? 'resolved');
    const complaint = await this.prisma.complaint.update({
      where: { id },
      data: {
        status,
        adminResponse: dto.adminResponse?.trim(),
        resolvedAt:
          status === ComplaintStatus.RESOLVED ||
          status === ComplaintStatus.REJECTED
            ? new Date()
            : null,
      },
      include: this.complaintInclude(),
    });
    return this.toComplaint(complaint);
  }

  async featuredProviders(query: AdminQueryDto) {
    const where: Prisma.ProviderProfileWhereInput = {
      OR: [
        { isFeatured: true },
        {
          boosts: {
            some: {
              status: BoostStatus.ACTIVE,
              endsAt: { gte: new Date() },
            },
          },
        },
      ],
    };

    return this.paginate(
      query,
      () =>
        this.prisma.providerProfile.findMany({
          where,
          include: {
            ...this.providerInclude(),
            boosts: { orderBy: { createdAt: 'desc' }, take: 3 },
          },
          orderBy: { createdAt: 'desc' },
          skip: this.skip(query),
          take: this.take(query),
        }),
      () => this.prisma.providerProfile.count({ where }),
    );
  }

  async subscriptions(query: AdminQueryDto) {
    const where: Prisma.ProviderSubscriptionWhereInput = {
      ...(query.status
        ? { status: this.toSubscriptionStatus(query.status) }
        : {}),
    };

    return this.paginate(
      query,
      () =>
        this.prisma.providerSubscription.findMany({
          where,
          include: {
            provider: {
              select: {
                id: true,
                businessName: true,
                user: { select: this.safeUserSelect() },
              },
            },
            payment: true,
          },
          orderBy: { createdAt: 'desc' },
          skip: this.skip(query),
          take: this.take(query),
        }),
      () => this.prisma.providerSubscription.count({ where }),
    );
  }

  private async bookingStatusChart() {
    const rows = await this.prisma.booking.groupBy({
      by: ['status'],
      _count: { status: true },
    });
    return rows.map((row) => ({
      name: row.status.toLowerCase(),
      value: row._count.status,
    }));
  }

  private async providerApprovalChart() {
    const rows = await this.prisma.providerProfile.groupBy({
      by: ['approvalStatus'],
      _count: { approvalStatus: true },
    });
    return rows.map((row) => ({
      name: row.approvalStatus.toLowerCase(),
      value: row._count.approvalStatus,
    }));
  }

  private async userGrowthChart() {
    const users = await this.prisma.user.findMany({
      orderBy: { createdAt: 'asc' },
      select: { createdAt: true, role: true },
    });
    return this.groupByMonth(users, () => 1);
  }

  private async revenueChart() {
    const payments = await this.prisma.payment.findMany({
      where: {
        paymentStatus: { in: [PaymentStatus.PAID, PaymentStatus.CASH] },
      },
      orderBy: { createdAt: 'asc' },
    });
    return this.groupByMonth(payments, (payment) => Number(payment.amount));
  }

  private groupByMonth<T extends { createdAt: Date }>(
    rows: T[],
    value: (row: T) => number,
  ) {
    const grouped = new Map<string, number>();
    rows.forEach((row) => {
      const key = `${row.createdAt.getFullYear()}-${String(
        row.createdAt.getMonth() + 1,
      ).padStart(2, '0')}`;
      grouped.set(key, (grouped.get(key) ?? 0) + value(row));
    });
    return Array.from(grouped.entries()).map(([name, total]) => ({
      name,
      total,
    }));
  }

  private paginate<T>(
    query: AdminQueryDto,
    items: () => Promise<T[]>,
    count: () => Promise<number>,
  ) {
    return Promise.all([items(), count()]).then(([rows, total]) => ({
      items: rows,
      pagination: {
        page: query.page,
        limit: this.take(query),
        total,
        totalPages: Math.ceil(total / this.take(query)),
      },
    }));
  }

  private skip(query: AdminQueryDto) {
    return (query.page - 1) * this.take(query);
  }

  private take(query: AdminQueryDto) {
    return Math.min(query.limit, 100);
  }

  private safeUserSelect() {
    return {
      id: true,
      fullName: true,
      email: true,
      phone: true,
      role: true,
      profileImage: true,
      isActive: true,
      isVerified: true,
      createdAt: true,
      updatedAt: true,
    } satisfies Prisma.UserSelect;
  }

  private providerInclude() {
    return {
      user: { select: this.safeUserSelect() },
      categories: true,
    } satisfies Prisma.ProviderProfileInclude;
  }

  private bookingInclude() {
    return {
      customer: { select: this.safeUserSelect() },
      provider: {
        select: {
          id: true,
          businessName: true,
          user: { select: this.safeUserSelect() },
        },
      },
      category: true,
      payments: true,
      complaints: true,
    } satisfies Prisma.BookingInclude;
  }

  private paymentInclude() {
    return {
      booking: { select: { id: true, title: true, status: true } },
      customer: { select: this.safeUserSelect() },
      provider: {
        select: {
          id: true,
          businessName: true,
          user: { select: this.safeUserSelect() },
        },
      },
    } satisfies Prisma.PaymentInclude;
  }

  private complaintInclude() {
    return {
      reportedBy: { select: this.safeUserSelect() },
      reportedAgainst: { select: this.safeUserSelect() },
      booking: { select: { id: true, title: true, status: true } },
    } satisfies Prisma.ComplaintInclude;
  }

  private toProvider(
    provider: Prisma.ProviderProfileGetPayload<{
      include: ReturnType<AdminService['providerInclude']>;
    }>,
  ) {
    return provider;
  }

  private toBooking(
    booking: Prisma.BookingGetPayload<{
      include: ReturnType<AdminService['bookingInclude']>;
    }>,
  ) {
    return {
      ...booking,
      status: booking.status.toLowerCase(),
      paymentStatus: booking.paymentStatus.toLowerCase(),
    };
  }

  private toPayment(
    payment: Prisma.PaymentGetPayload<{
      include: ReturnType<AdminService['paymentInclude']>;
    }>,
  ) {
    return {
      ...payment,
      paymentMethod: payment.paymentMethod.toLowerCase(),
      paymentStatus: payment.paymentStatus.toLowerCase(),
    };
  }

  private toComplaint(
    complaint: Prisma.ComplaintGetPayload<{
      include: ReturnType<AdminService['complaintInclude']>;
    }>,
  ) {
    return {
      ...complaint,
      status: complaint.status.toLowerCase(),
    };
  }

  private toUserRole(role: string) {
    return role.toUpperCase() as UserRole;
  }

  private toPaymentStatus(status: string) {
    return status.toUpperCase() as PaymentStatus;
  }

  private toPaymentMethod(method: string) {
    return method.toUpperCase() as PaymentMethod;
  }

  private toComplaintStatus(status: string) {
    return status.toUpperCase() as ComplaintStatus;
  }

  private toSubscriptionStatus(status: string) {
    return status.toUpperCase() as SubscriptionStatus;
  }
}
