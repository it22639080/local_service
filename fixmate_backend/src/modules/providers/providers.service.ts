import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import {
  Prisma,
  ProviderProfile,
  ProviderApprovalStatus,
  UserRole,
} from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { JwtUser } from '../auth/types/jwt-user.type';
import { FeaturedProviderQueryDto } from '../monetization/dto/featured-provider-query.dto';
import { PaymentsService } from '../payments/payments.service';
import {
  ProviderProfileDto,
  UpdateProviderProfileDto,
} from './dto/provider-profile.dto';
import { NearbyProvidersQueryDto } from './dto/nearby-providers-query.dto';

export interface NearbyProviderRow {
  id: string;
  businessName: string;
  bio: string | null;
  ratingAverage: number;
  totalReviews: number;
  priceMin: number | null;
  priceMax: number | null;
  distanceKm: number;
  categories: unknown[];
  user: {
    fullName: string;
    profileImage: string | null;
  };
}

interface CountRow {
  total: bigint | number | string;
}

export interface NearbyProvidersResult {
  items: NearbyProviderRow[];
  pagination: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
}

@Injectable()
export class ProvidersService {
  private readonly providerInclude = {
    user: {
      select: {
        id: true,
        fullName: true,
        email: true,
        phone: true,
        profileImage: true,
      },
    },
    categories: true,
  } satisfies Prisma.ProviderProfileInclude;

  constructor(
    private readonly prisma: PrismaService,
    private readonly paymentsService: PaymentsService,
  ) {}

  async apply(user: JwtUser, dto: ProviderProfileDto) {
    this.assertProviderRole(user);
    this.assertValidPriceRange(dto.priceMin, dto.priceMax);
    await this.assertCategoriesAreActive(dto.categoryIds);

    const existingProfile = await this.prisma.providerProfile.findUnique({
      where: { userId: user.id },
    });

    if (existingProfile) {
      throw new BadRequestException('Provider profile already exists.');
    }

    const profile = await this.prisma.providerProfile.create({
      data: {
        businessName: dto.businessName.trim(),
        address: dto.address.trim(),
        ...this.toProviderData(dto),
        user: { connect: { id: user.id } },
        categories: {
          connect: dto.categoryIds.map((id) => ({ id })),
        },
      },
      include: this.providerInclude,
    });

    return this.toProviderResponse(profile);
  }

  async getOwnProfile(user: JwtUser) {
    this.assertProviderRole(user);
    const profile = await this.prisma.providerProfile.findUnique({
      where: { userId: user.id },
      include: this.providerInclude,
    });

    if (!profile) {
      throw new NotFoundException('Provider profile not found.');
    }

    return this.toProviderResponse(profile);
  }

  async updateOwnProfile(user: JwtUser, dto: UpdateProviderProfileDto) {
    this.assertProviderRole(user);
    this.assertValidPriceRange(dto.priceMin, dto.priceMax);

    const existingProfile = await this.prisma.providerProfile.findUnique({
      where: { userId: user.id },
    });

    if (!existingProfile) {
      throw new NotFoundException('Provider profile not found.');
    }

    if (dto.categoryIds) {
      await this.assertCategoriesAreActive(dto.categoryIds);
    }

    const profile = await this.prisma.providerProfile.update({
      where: { userId: user.id },
      data: {
        ...this.toProviderData(dto),
        ...(dto.categoryIds
          ? { categories: { set: dto.categoryIds.map((id) => ({ id })) } }
          : {}),
      },
      include: this.providerInclude,
    });

    return this.toProviderResponse(profile);
  }

  async findPublicById(id: string) {
    const profile = await this.prisma.providerProfile.findFirst({
      where: { id, approvalStatus: ProviderApprovalStatus.APPROVED },
      include: this.providerInclude,
    });

    if (!profile) {
      throw new NotFoundException('Provider not found.');
    }

    return this.toProviderResponse(profile);
  }

  async getDashboard(user: JwtUser) {
    const profile = await this.getOwnProfile(user);

    return {
      profile,
      metrics: {
        completedJobs: profile.completedJobs,
        ratingAverage: profile.ratingAverage,
        totalReviews: profile.totalReviews,
        approvalStatus: profile.approvalStatus,
      },
    };
  }

  async getBookings(user: JwtUser) {
    this.assertProviderRole(user);
    const profile = await this.prisma.providerProfile.findUnique({
      where: { userId: user.id },
    });

    if (!profile) {
      throw new NotFoundException('Provider profile not found.');
    }

    return this.prisma.booking.findMany({
      where: { providerId: profile.id },
      orderBy: { createdAt: 'desc' },
      include: { category: true },
    });
  }

  async getEarnings(user: JwtUser) {
    return this.paymentsService.providerEarningsSummary(user);
  }

  async findNearby(
    query: NearbyProvidersQueryDto,
  ): Promise<NearbyProvidersResult> {
    this.assertValidPriceRange(query.priceMin, query.priceMax);

    const page = query.page ?? 1;
    const limit = Math.min(query.limit ?? 10, 50);
    const offset = (page - 1) * limit;
    const radiusMeters = (query.radius ?? 10) * 1000;
    const point = Prisma.sql`ST_SetSRID(ST_MakePoint(${query.longitude}, ${query.latitude}), 4326)::geography`;
    const providerPoint = Prisma.sql`ST_SetSRID(ST_MakePoint(p."longitude"::float, p."latitude"::float), 4326)::geography`;
    const where = this.buildNearbyWhere(query, point, radiusMeters);
    const whereSql = Prisma.join(where, ' AND ');

    const [items, countRows] = await Promise.all([
      this.prisma.$queryRaw<NearbyProviderRow[]>`
        SELECT
          p."id",
          p."businessName",
          p."bio",
          p."ratingAverage"::float AS "ratingAverage",
          p."totalReviews",
          p."priceMin"::float AS "priceMin",
          p."priceMax"::float AS "priceMax",
          ROUND((ST_Distance(${providerPoint}, ${point}) / 1000)::numeric, 2)::float AS "distanceKm",
          json_build_object(
            'fullName', u."fullName",
            'profileImage', u."profileImage"
          ) AS "user",
          COALESCE(
            json_agg(
              DISTINCT jsonb_build_object(
                'id', c."id",
                'name', c."name",
                'slug', c."slug",
                'icon', c."icon",
                'description', c."description"
              )
            ) FILTER (WHERE c."id" IS NOT NULL),
            '[]'::json
          ) AS "categories"
        FROM "ProviderProfile" p
        INNER JOIN "User" u ON u."id" = p."userId"
        LEFT JOIN "_ProviderProfileToServiceCategory" pc ON pc."B" = p."id"
        LEFT JOIN "ServiceCategory" c ON c."id" = pc."A"
        WHERE ${whereSql}
        GROUP BY p."id", u."id"
        ORDER BY
          CASE
            WHEN p."isFeatured" = true OR EXISTS (
              SELECT 1
              FROM "ProviderBoost" active_boost
              WHERE active_boost."providerId" = p."id"
                AND active_boost."status" = 'ACTIVE'::"BoostStatus"
                AND active_boost."startsAt" <= NOW()
                AND active_boost."endsAt" >= NOW()
            ) THEN 0
            ELSE 1
          END ASC,
          "distanceKm" ASC,
          p."ratingAverage" DESC
        LIMIT ${limit}
        OFFSET ${offset}
      `,
      this.prisma.$queryRaw<CountRow[]>`
        SELECT COUNT(DISTINCT p."id") AS "total"
        FROM "ProviderProfile" p
        INNER JOIN "User" u ON u."id" = p."userId"
        WHERE ${whereSql}
      `,
    ]);

    const total = Number(countRows[0]?.total ?? 0);

    return {
      items,
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async findFeatured(query: FeaturedProviderQueryDto) {
    const page = query.page ?? 1;
    const limit = Math.min(query.limit ?? 10, 50);
    const now = new Date();
    const where: Prisma.ProviderProfileWhereInput = {
      approvalStatus: ProviderApprovalStatus.APPROVED,
      user: { isActive: true },
      OR: [
        { isFeatured: true },
        {
          boosts: {
            some: {
              status: 'ACTIVE',
              startsAt: { lte: now },
              endsAt: { gte: now },
            },
          },
        },
      ],
    };

    const [items, total] = await Promise.all([
      this.prisma.providerProfile.findMany({
        where,
        include: this.providerInclude,
        orderBy: [
          { ratingAverage: 'desc' },
          { completedJobs: 'desc' },
          { createdAt: 'desc' },
        ],
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.providerProfile.count({ where }),
    ]);

    return {
      items: items.map((profile) => this.toProviderResponse(profile)),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  findAllForAdmin() {
    return this.prisma.providerProfile
      .findMany({
        orderBy: { createdAt: 'desc' },
        include: this.providerInclude,
      })
      .then((profiles) =>
        profiles.map((profile) => this.toProviderResponse(profile)),
      );
  }

  findPendingForAdmin() {
    return this.prisma.providerProfile
      .findMany({
        where: { approvalStatus: ProviderApprovalStatus.PENDING },
        orderBy: { createdAt: 'asc' },
        include: this.providerInclude,
      })
      .then((profiles) =>
        profiles.map((profile) => this.toProviderResponse(profile)),
      );
  }

  async findOneForAdmin(id: string) {
    const profile = await this.prisma.providerProfile.findUnique({
      where: { id },
      include: this.providerInclude,
    });

    if (!profile) {
      throw new NotFoundException('Provider profile not found.');
    }

    return this.toProviderResponse(profile);
  }

  updateStatusForAdmin(id: string, approvalStatus: ProviderApprovalStatus) {
    return this.updateProviderForAdmin(id, { approvalStatus });
  }

  featureForAdmin(id: string, isFeatured: boolean) {
    return this.updateProviderForAdmin(id, { isFeatured });
  }

  private async updateProviderForAdmin(
    id: string,
    data: Prisma.ProviderProfileUpdateInput,
  ) {
    await this.ensureProviderExists(id);
    const profile = await this.prisma.providerProfile.update({
      where: { id },
      data,
      include: this.providerInclude,
    });

    return this.toProviderResponse(profile);
  }

  private async ensureProviderExists(id: string) {
    const profile = await this.prisma.providerProfile.findUnique({
      where: { id },
    });

    if (!profile) {
      throw new NotFoundException('Provider profile not found.');
    }

    return profile;
  }

  private assertProviderRole(user: JwtUser) {
    if (user.role !== UserRole.PROVIDER) {
      throw new ForbiddenException(
        'Only provider accounts can access this resource.',
      );
    }
  }

  private assertValidPriceRange(priceMin?: number, priceMax?: number) {
    if (
      priceMin !== undefined &&
      priceMax !== undefined &&
      priceMin > priceMax
    ) {
      throw new BadRequestException(
        'Minimum price cannot be greater than maximum price.',
      );
    }
  }

  private buildNearbyWhere(
    query: NearbyProvidersQueryDto,
    point: Prisma.Sql,
    radiusMeters: number,
  ) {
    const where = [
      Prisma.sql`p."status" = 'APPROVED'::"ProviderStatus"`,
      Prisma.sql`u."isActive" = true`,
      Prisma.sql`p."latitude" IS NOT NULL`,
      Prisma.sql`p."longitude" IS NOT NULL`,
      Prisma.sql`ST_DWithin(ST_SetSRID(ST_MakePoint(p."longitude"::float, p."latitude"::float), 4326)::geography, ${point}, ${radiusMeters})`,
    ];

    if (query.categoryId) {
      where.push(Prisma.sql`
        EXISTS (
          SELECT 1
          FROM "_ProviderProfileToServiceCategory" category_filter
          INNER JOIN "ServiceCategory" filtered_category
            ON filtered_category."id" = category_filter."A"
          WHERE category_filter."B" = p."id"
            AND category_filter."A" = ${query.categoryId}
            AND filtered_category."isActive" = true
        )
      `);
    }

    if (query.minRating !== undefined) {
      where.push(Prisma.sql`p."ratingAverage" >= ${query.minRating}`);
    }

    if (query.availability !== undefined) {
      where.push(Prisma.sql`p."isAvailable" = ${query.availability}`);
    }

    if (query.priceMin !== undefined) {
      where.push(
        Prisma.sql`(p."priceMax" IS NULL OR p."priceMax" >= ${query.priceMin})`,
      );
    }

    if (query.priceMax !== undefined) {
      where.push(
        Prisma.sql`(p."priceMin" IS NULL OR p."priceMin" <= ${query.priceMax})`,
      );
    }

    return where;
  }

  private async assertCategoriesAreActive(categoryIds: string[]) {
    const categories = await this.prisma.category.findMany({
      where: {
        id: { in: categoryIds },
        isActive: true,
      },
      select: { id: true },
    });

    if (categories.length !== new Set(categoryIds).size) {
      throw new BadRequestException(
        'One or more categories are invalid or inactive.',
      );
    }
  }

  private toProviderData(dto: Partial<ProviderProfileDto>) {
    return {
      ...(dto.businessName !== undefined
        ? { businessName: dto.businessName.trim() }
        : {}),
      ...(dto.bio !== undefined ? { bio: dto.bio?.trim() } : {}),
      ...(dto.experienceYears !== undefined
        ? { experienceYears: dto.experienceYears }
        : {}),
      ...(dto.priceMin !== undefined ? { priceMin: dto.priceMin } : {}),
      ...(dto.priceMax !== undefined ? { priceMax: dto.priceMax } : {}),
      ...(dto.address !== undefined ? { address: dto.address.trim() } : {}),
      ...(dto.latitude !== undefined ? { latitude: dto.latitude } : {}),
      ...(dto.longitude !== undefined ? { longitude: dto.longitude } : {}),
      ...(dto.serviceRadius !== undefined
        ? { serviceRadius: dto.serviceRadius }
        : {}),
    };
  }

  private toProviderResponse(
    profile: ProviderProfile & {
      user: {
        id: string;
        fullName: string;
        email: string;
        phone: string;
        profileImage: string | null;
      };
      categories: Array<{
        id: string;
        name: string;
        slug: string;
        icon: string | null;
        description: string | null;
        isActive: boolean;
        createdAt: Date;
        updatedAt: Date;
      }>;
    },
  ) {
    return {
      id: profile.id,
      userId: profile.userId,
      user: profile.user,
      businessName: profile.businessName,
      bio: profile.bio,
      experienceYears: profile.experienceYears,
      priceMin: profile.priceMin,
      priceMax: profile.priceMax,
      address: profile.address,
      latitude: profile.latitude,
      longitude: profile.longitude,
      serviceRadius: profile.serviceRadius,
      ratingAverage: profile.ratingAverage,
      totalReviews: profile.totalReviews,
      completedJobs: profile.completedJobs,
      approvalStatus: profile.approvalStatus,
      isFeatured: profile.isFeatured,
      categories: profile.categories,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
    };
  }
}
