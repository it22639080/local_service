ALTER TYPE "PaymentStatus" ADD VALUE IF NOT EXISTS 'CANCELLED';

DO $$ BEGIN
  CREATE TYPE "PaymentMethod" AS ENUM ('CASH', 'STRIPE', 'PAYHERE');
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
  CREATE TYPE "BoostType" AS ENUM ('FEATURED', 'PRIORITY', 'TOP_SEARCH');
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
  CREATE TYPE "BoostStatus" AS ENUM ('PENDING', 'ACTIVE', 'EXPIRED', 'CANCELLED');
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
  CREATE TYPE "SubscriptionStatus" AS ENUM ('PENDING', 'ACTIVE', 'EXPIRED', 'CANCELLED');
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

CREATE TABLE IF NOT EXISTS "Payment" (
  "id" TEXT NOT NULL,
  "bookingId" TEXT NOT NULL,
  "customerId" TEXT NOT NULL,
  "providerId" TEXT NOT NULL,
  "amount" DECIMAL(10,2) NOT NULL,
  "platformCommission" DECIMAL(10,2) NOT NULL,
  "providerAmount" DECIMAL(10,2) NOT NULL,
  "paymentMethod" "PaymentMethod" NOT NULL,
  "paymentStatus" "PaymentStatus" NOT NULL DEFAULT 'PENDING',
  "transactionId" TEXT,
  "gatewayResponse" JSONB,
  "paidAt" TIMESTAMP(3),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "Payment_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "ProviderBoost" (
  "id" TEXT NOT NULL,
  "providerId" TEXT NOT NULL,
  "boostType" "BoostType" NOT NULL,
  "amount" DECIMAL(10,2) NOT NULL,
  "status" "BoostStatus" NOT NULL DEFAULT 'PENDING',
  "startsAt" TIMESTAMP(3) NOT NULL,
  "endsAt" TIMESTAMP(3) NOT NULL,
  "paymentId" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "ProviderBoost_pkey" PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "ProviderSubscription" (
  "id" TEXT NOT NULL,
  "providerId" TEXT NOT NULL,
  "planName" TEXT NOT NULL,
  "amount" DECIMAL(10,2) NOT NULL,
  "status" "SubscriptionStatus" NOT NULL DEFAULT 'PENDING',
  "startsAt" TIMESTAMP(3) NOT NULL,
  "endsAt" TIMESTAMP(3) NOT NULL,
  "paymentId" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "ProviderSubscription_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "Payment_bookingId_idx" ON "Payment"("bookingId");
CREATE INDEX IF NOT EXISTS "Payment_customerId_idx" ON "Payment"("customerId");
CREATE INDEX IF NOT EXISTS "Payment_providerId_idx" ON "Payment"("providerId");
CREATE INDEX IF NOT EXISTS "Payment_paymentStatus_idx" ON "Payment"("paymentStatus");
CREATE INDEX IF NOT EXISTS "Payment_createdAt_idx" ON "Payment"("createdAt");

CREATE INDEX IF NOT EXISTS "ProviderBoost_providerId_idx" ON "ProviderBoost"("providerId");
CREATE INDEX IF NOT EXISTS "ProviderBoost_status_idx" ON "ProviderBoost"("status");
CREATE INDEX IF NOT EXISTS "ProviderBoost_startsAt_idx" ON "ProviderBoost"("startsAt");
CREATE INDEX IF NOT EXISTS "ProviderBoost_endsAt_idx" ON "ProviderBoost"("endsAt");

CREATE INDEX IF NOT EXISTS "ProviderSubscription_providerId_idx" ON "ProviderSubscription"("providerId");
CREATE INDEX IF NOT EXISTS "ProviderSubscription_status_idx" ON "ProviderSubscription"("status");
CREATE INDEX IF NOT EXISTS "ProviderSubscription_endsAt_idx" ON "ProviderSubscription"("endsAt");

ALTER TABLE "Payment"
  ADD CONSTRAINT "Payment_bookingId_fkey"
  FOREIGN KEY ("bookingId") REFERENCES "Booking"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "Payment"
  ADD CONSTRAINT "Payment_customerId_fkey"
  FOREIGN KEY ("customerId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "Payment"
  ADD CONSTRAINT "Payment_providerId_fkey"
  FOREIGN KEY ("providerId") REFERENCES "ProviderProfile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "ProviderBoost"
  ADD CONSTRAINT "ProviderBoost_providerId_fkey"
  FOREIGN KEY ("providerId") REFERENCES "ProviderProfile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "ProviderBoost"
  ADD CONSTRAINT "ProviderBoost_paymentId_fkey"
  FOREIGN KEY ("paymentId") REFERENCES "Payment"("id") ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "ProviderSubscription"
  ADD CONSTRAINT "ProviderSubscription_providerId_fkey"
  FOREIGN KEY ("providerId") REFERENCES "ProviderProfile"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "ProviderSubscription"
  ADD CONSTRAINT "ProviderSubscription_paymentId_fkey"
  FOREIGN KEY ("paymentId") REFERENCES "Payment"("id") ON DELETE SET NULL ON UPDATE CASCADE;
