/* eslint-disable no-console */
const { PrismaClient, UserRole } = require('@prisma/client');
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

async function main() {
  const email = process.env.ADMIN_EMAIL ?? 'admin@fixmate.local';
  const password = process.env.ADMIN_PASSWORD ?? 'AdminPass123!';
  const fullName = process.env.ADMIN_FULL_NAME ?? 'FixMate Admin';
  const phone = process.env.ADMIN_PHONE ?? '+10000000000';

  const passwordHash = await bcrypt.hash(password, 12);

  const admin = await prisma.user.upsert({
    where: { email },
    update: {
      fullName,
      phone,
      passwordHash,
      role: UserRole.ADMIN,
      isActive: true,
      isVerified: true,
    },
    create: {
      email,
      fullName,
      phone,
      passwordHash,
      role: UserRole.ADMIN,
      isActive: true,
      isVerified: true,
    },
  });

  console.log(`Admin ready: ${admin.email}`);
}

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
