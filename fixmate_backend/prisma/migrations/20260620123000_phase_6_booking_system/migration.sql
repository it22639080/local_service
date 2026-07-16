ALTER TABLE "Booking"
  ADD COLUMN "scheduledDate" TIMESTAMP(3),
  ADD COLUMN "scheduledTime" TEXT,
  ADD COLUMN "estimatedPrice" DECIMAL(10,2),
  ADD COLUMN "finalPrice" DECIMAL(10,2),
  ADD COLUMN "cancellationReason" TEXT,
  ADD COLUMN "rejectionReason" TEXT,
  ADD COLUMN "startedAt" TIMESTAMP(3),
  ADD COLUMN "cancelledAt" TIMESTAMP(3);

UPDATE "Booking"
SET
  "scheduledDate" = COALESCE("scheduledAt", CURRENT_TIMESTAMP),
  "scheduledTime" = COALESCE(TO_CHAR("scheduledAt", 'HH24:MI'), '09:00'),
  "description" = COALESCE("description", ''),
  "latitude" = COALESCE("latitude", 0),
  "longitude" = COALESCE("longitude", 0),
  "status" = CASE
    WHEN "status" = 'REQUESTED' THEN 'PENDING'::"BookingStatus"
    ELSE "status"
  END
WHERE "scheduledDate" IS NULL OR "scheduledTime" IS NULL OR "status" = 'REQUESTED';

ALTER TABLE "Booking"
  ALTER COLUMN "providerId" SET NOT NULL,
  ALTER COLUMN "description" SET NOT NULL,
  ALTER COLUMN "latitude" SET NOT NULL,
  ALTER COLUMN "longitude" SET NOT NULL,
  ALTER COLUMN "scheduledDate" SET NOT NULL,
  ALTER COLUMN "scheduledTime" SET NOT NULL,
  ALTER COLUMN "status" SET DEFAULT 'PENDING';

ALTER TABLE "Booking"
  DROP COLUMN IF EXISTS "scheduledAt";

CREATE INDEX IF NOT EXISTS "Booking_scheduledDate_idx" ON "Booking"("scheduledDate");
CREATE INDEX IF NOT EXISTS "Booking_createdAt_idx" ON "Booking"("createdAt");
