/* eslint-disable no-console */
const { PrismaClient } = require('@prisma/client');
const { PrismaPg } = require('@prisma/adapter-pg');
require("dotenv").config();
const databaseUrl = process.env.DATABASE_URL;

if (!databaseUrl) {
  console.error('DATABASE_URL is required.');
  process.exit(1);
}

const prisma = new PrismaClient({
  adapter: new PrismaPg({ connectionString: databaseUrl }),
});

const categories = [
  ['Plumbing', 'plumbing', 'Leaks, pipes, faucets, and bathroom repairs.'],
  ['Electrical', 'electrical', 'Wiring, switches, lighting, and electrical faults.'],
  ['Cleaning', 'cleaning', 'Home cleaning, deep cleaning, and recurring cleaning.'],
  ['AC Repair', 'ac-repair', 'Air conditioner servicing, repairs, and installation.'],
  ['Mechanics', 'mechanics', 'Vehicle inspection, repair, and maintenance support.'],
  ['Tutoring', 'tutoring', 'Home tutoring and skill-based learning support.'],
  ['Painting', 'painting', 'Interior and exterior painting services.'],
  ['Home Salon', 'home-salon', 'At-home salon, grooming, and beauty services.'],
  ['IT Support', 'it-support', 'Computer, network, software, and device support.'],
];

function slugify(name) {
  return name
    .trim()
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

async function main() {
  for (const [name, icon, description] of categories) {
    await prisma.category.upsert({
      where: { slug: slugify(name) },
      update: {
        name,
        icon,
        description,
        isActive: true,
      },
      create: {
        name,
        slug: slugify(name),
        icon,
        description,
        isActive: true,
      },
    });
  }

  console.log(`Seeded ${categories.length} categories.`);
}

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
