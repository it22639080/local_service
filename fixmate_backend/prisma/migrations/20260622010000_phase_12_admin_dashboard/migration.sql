DO $$ BEGIN
  CREATE TYPE "ComplaintStatus" AS ENUM ('OPEN', 'IN_REVIEW', 'RESOLVED', 'REJECTED');
EXCEPTION
  WHEN duplicate_object THEN null;
END $$;

ALTER TABLE "Review"
  ADD COLUMN IF NOT EXISTS "isHidden" BOOLEAN NOT NULL DEFAULT false;

CREATE TABLE IF NOT EXISTS "Complaint" (
  "id" TEXT NOT NULL,
  "reportedById" TEXT NOT NULL,
  "reportedAgainstId" TEXT,
  "bookingId" TEXT,
  "reason" TEXT NOT NULL,
  "description" TEXT,
  "status" "ComplaintStatus" NOT NULL DEFAULT 'OPEN',
  "adminResponse" TEXT,
  "resolvedAt" TIMESTAMP(3),
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updatedAt" TIMESTAMP(3) NOT NULL,
  CONSTRAINT "Complaint_pkey" PRIMARY KEY ("id")
);

CREATE INDEX IF NOT EXISTS "Review_isHidden_idx" ON "Review"("isHidden");
CREATE INDEX IF NOT EXISTS "Complaint_reportedById_idx" ON "Complaint"("reportedById");
CREATE INDEX IF NOT EXISTS "Complaint_reportedAgainstId_idx" ON "Complaint"("reportedAgainstId");
CREATE INDEX IF NOT EXISTS "Complaint_bookingId_idx" ON "Complaint"("bookingId");
CREATE INDEX IF NOT EXISTS "Complaint_status_idx" ON "Complaint"("status");
CREATE INDEX IF NOT EXISTS "Complaint_createdAt_idx" ON "Complaint"("createdAt");

ALTER TABLE "Complaint"
  ADD CONSTRAINT "Complaint_reportedById_fkey"
  FOREIGN KEY ("reportedById") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "Complaint"
  ADD CONSTRAINT "Complaint_reportedAgainstId_fkey"
  FOREIGN KEY ("reportedAgainstId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "Complaint"
  ADD CONSTRAINT "Complaint_bookingId_fkey"
  FOREIGN KEY ("bookingId") REFERENCES "Booking"("id") ON DELETE SET NULL ON UPDATE CASCADE;
