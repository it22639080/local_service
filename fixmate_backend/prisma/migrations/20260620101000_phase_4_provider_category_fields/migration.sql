ALTER TABLE "ServiceCategory"
  ADD COLUMN "icon" TEXT;

ALTER TABLE "ProviderProfile"
  ADD COLUMN "experienceYears" INTEGER NOT NULL DEFAULT 0,
  ADD COLUMN "priceMin" DECIMAL(10,2),
  ADD COLUMN "priceMax" DECIMAL(10,2),
  ADD COLUMN "address" TEXT NOT NULL DEFAULT '',
  ADD COLUMN "ratingAverage" DECIMAL(3,2) NOT NULL DEFAULT 0,
  ADD COLUMN "totalReviews" INTEGER NOT NULL DEFAULT 0,
  ADD COLUMN "completedJobs" INTEGER NOT NULL DEFAULT 0,
  ADD COLUMN "isFeatured" BOOLEAN NOT NULL DEFAULT false;

CREATE INDEX "ProviderProfile_isFeatured_idx" ON "ProviderProfile"("isFeatured");
