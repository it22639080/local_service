/* eslint-disable no-console */
const {
  PrismaClient,
  ProviderApprovalStatus,
  UserRole,
} = require('@prisma/client');
const { PrismaPg } = require('@prisma/adapter-pg');
const bcrypt = require('bcrypt');
require("dotenv").config();
const databaseUrl = process.env.DATABASE_URL;

if (!databaseUrl) {
  console.error('DATABASE_URL is required.');
  process.exit(1);
}

const prisma = new PrismaClient({
  adapter: new PrismaPg({ connectionString: databaseUrl }),
});

const providers = [
  {
    fullName: 'Nimal Perera',
    email: 'nimal.plumbing@fixmate.local',
    phone: '+94770000001',
    businessName: 'ABC Plumbing',
    categorySlug: 'plumbing',
    latitude: 6.9271,
    longitude: 79.8612,
    priceMin: 1000,
    priceMax: 5000,
    ratingAverage: 4.8,
    totalReviews: 42,
  },
  {
    fullName: 'Asha Fernando',
    email: 'asha.cleaning@fixmate.local',
    phone: '+94770000002',
    businessName: 'Spark Home Cleaning',
    categorySlug: 'cleaning',
    latitude: 6.902,
    longitude: 79.8618,
    priceMin: 2500,
    priceMax: 9000,
    ratingAverage: 4.6,
    totalReviews: 31,
  },
  {
    fullName: 'Ravi Silva',
    email: 'ravi.ac@fixmate.local',
    phone: '+94770000003',
    businessName: 'CoolAir AC Repair',
    categorySlug: 'ac-repair',
    latitude: 6.9344,
    longitude: 79.8428,
    priceMin: 3000,
    priceMax: 15000,
    ratingAverage: 4.9,
    totalReviews: 58,
  },
];

async function main() {
  const passwordHash = await bcrypt.hash('ProviderPass123!', 12);

  for (const provider of providers) {
    const category = await prisma.category.findUnique({
      where: { slug: provider.categorySlug },
    });

    if (!category) {
      console.warn(`Skipping ${provider.businessName}: category missing.`);
      continue;
    }

    const user = await prisma.user.upsert({
      where: { email: provider.email },
      update: {
        fullName: provider.fullName,
        phone: provider.phone,
        role: UserRole.PROVIDER,
        isActive: true,
        isVerified: true,
      },
      create: {
        fullName: provider.fullName,
        email: provider.email,
        phone: provider.phone,
        passwordHash,
        role: UserRole.PROVIDER,
        isActive: true,
        isVerified: true,
      },
    });

    await prisma.providerProfile.upsert({
      where: { userId: user.id },
      update: {
        businessName: provider.businessName,
        address: 'Colombo, Sri Lanka',
        latitude: provider.latitude,
        longitude: provider.longitude,
        priceMin: provider.priceMin,
        priceMax: provider.priceMax,
        ratingAverage: provider.ratingAverage,
        totalReviews: provider.totalReviews,
        approvalStatus: ProviderApprovalStatus.APPROVED,
        isAvailable: true,
        categories: { set: [{ id: category.id }] },
      },
      create: {
        userId: user.id,
        businessName: provider.businessName,
        address: 'Colombo, Sri Lanka',
        latitude: provider.latitude,
        longitude: provider.longitude,
        priceMin: provider.priceMin,
        priceMax: provider.priceMax,
        ratingAverage: provider.ratingAverage,
        totalReviews: provider.totalReviews,
        approvalStatus: ProviderApprovalStatus.APPROVED,
        isAvailable: true,
        categories: { connect: [{ id: category.id }] },
      },
    });
  }

  console.log('Seeded sample approved providers near Colombo.');
}

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
