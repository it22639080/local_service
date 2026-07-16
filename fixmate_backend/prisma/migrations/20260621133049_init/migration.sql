/*
  Warnings:

  - The values [REQUESTED] on the enum `BookingStatus` will be removed. If these variants are still used in the database, this will fail.
  - The values [AUTHORIZED] on the enum `PaymentStatus` will be removed. If these variants are still used in the database, this will fail.
  - You are about to drop the column `location` on the `ProviderProfile` table. All the data in the column will be lost.

*/
-- AlterEnum
BEGIN;
CREATE TYPE "BookingStatus_new" AS ENUM ('PENDING', 'ACCEPTED', 'REJECTED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED', 'DISPUTED');
ALTER TABLE "public"."Booking" ALTER COLUMN "status" DROP DEFAULT;
ALTER TABLE "Booking" ALTER COLUMN "status" TYPE "BookingStatus_new" USING ("status"::text::"BookingStatus_new");
ALTER TYPE "BookingStatus" RENAME TO "BookingStatus_old";
ALTER TYPE "BookingStatus_new" RENAME TO "BookingStatus";
DROP TYPE "public"."BookingStatus_old";
ALTER TABLE "Booking" ALTER COLUMN "status" SET DEFAULT 'PENDING';
COMMIT;

-- AlterEnum
BEGIN;
CREATE TYPE "PaymentStatus_new" AS ENUM ('PENDING', 'CASH', 'PAID', 'FAILED', 'REFUNDED');
ALTER TABLE "public"."Booking" ALTER COLUMN "paymentStatus" DROP DEFAULT;
ALTER TABLE "Booking" ALTER COLUMN "paymentStatus" TYPE "PaymentStatus_new" USING ("paymentStatus"::text::"PaymentStatus_new");
ALTER TYPE "PaymentStatus" RENAME TO "PaymentStatus_old";
ALTER TYPE "PaymentStatus_new" RENAME TO "PaymentStatus";
DROP TYPE "public"."PaymentStatus_old";
ALTER TABLE "Booking" ALTER COLUMN "paymentStatus" SET DEFAULT 'PENDING';
COMMIT;

-- DropForeignKey
ALTER TABLE "Booking" DROP CONSTRAINT "Booking_providerId_fkey";

-- DropForeignKey
ALTER TABLE "_ProviderProfileToServiceCategory" DROP CONSTRAINT "_ProviderProfileToServiceCategory_A_fkey";

-- DropForeignKey
ALTER TABLE "_ProviderProfileToServiceCategory" DROP CONSTRAINT "_ProviderProfileToServiceCategory_B_fkey";

-- DropIndex
DROP INDEX "ProviderProfile_location_gist_idx";

-- AlterTable
ALTER TABLE "ProviderProfile" DROP COLUMN "location",
ALTER COLUMN "address" DROP DEFAULT;

-- AlterTable
ALTER TABLE "_ProviderProfileToServiceCategory" ADD CONSTRAINT "_ProviderProfileToServiceCategory_AB_pkey" PRIMARY KEY ("A", "B");

-- DropIndex
DROP INDEX "_ProviderProfileToServiceCategory_AB_unique";

-- AddForeignKey
ALTER TABLE "Booking" ADD CONSTRAINT "Booking_providerId_fkey" FOREIGN KEY ("providerId") REFERENCES "ProviderProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_ProviderProfileToServiceCategory" ADD CONSTRAINT "_ProviderProfileToServiceCategory_A_fkey" FOREIGN KEY ("A") REFERENCES "ServiceCategory"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_ProviderProfileToServiceCategory" ADD CONSTRAINT "_ProviderProfileToServiceCategory_B_fkey" FOREIGN KEY ("B") REFERENCES "ProviderProfile"("id") ON DELETE CASCADE ON UPDATE CASCADE;
