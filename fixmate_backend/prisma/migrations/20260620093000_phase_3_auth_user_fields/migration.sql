ALTER TABLE "User"
  ADD COLUMN "profileImage" TEXT,
  ADD COLUMN "isVerified" BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN "refreshTokenHash" TEXT,
  ADD COLUMN "passwordResetTokenHash" TEXT,
  ADD COLUMN "passwordResetExpiresAt" TIMESTAMP(3);

UPDATE "User"
SET "phone" = CONCAT('missing-phone-', "id")
WHERE "phone" IS NULL;

ALTER TABLE "User"
  ALTER COLUMN "phone" SET NOT NULL;

CREATE INDEX "User_isVerified_idx" ON "User"("isVerified");
