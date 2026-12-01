/*
  Warnings:

  - You are about to drop the column `isUnique` on the `scans` table. All the data in the column will be lost.
  - You are about to drop the column `location` on the `scans` table. All the data in the column will be lost.
  - You are about to drop the column `qrId` on the `scans` table. All the data in the column will be lost.
  - You are about to drop the column `userAgent` on the `scans` table. All the data in the column will be lost.
  - Added the required column `qr_id` to the `scans` table without a default value. This is not possible if the table is not empty.

*/
-- DropForeignKey
ALTER TABLE "scans" DROP CONSTRAINT "scans_qrId_fkey";

-- AlterTable
ALTER TABLE "scans" DROP COLUMN "isUnique",
DROP COLUMN "location",
DROP COLUMN "qrId",
DROP COLUMN "userAgent",
ADD COLUMN     "browser" TEXT,
ADD COLUMN     "city" TEXT,
ADD COLUMN     "country" TEXT,
ADD COLUMN     "device_type" TEXT,
ADD COLUMN     "is_unique" BOOLEAN NOT NULL DEFAULT true,
ADD COLUMN     "latitude" DOUBLE PRECISION,
ADD COLUMN     "longitude" DOUBLE PRECISION,
ADD COLUMN     "os" TEXT,
ADD COLUMN     "qr_id" TEXT NOT NULL,
ADD COLUMN     "region" TEXT,
ADD COLUMN     "user_agent" TEXT,
ALTER COLUMN "ip" DROP NOT NULL;

-- CreateIndex
CREATE INDEX "scans_qr_id_idx" ON "scans"("qr_id");

-- CreateIndex
CREATE INDEX "scans_timestamp_idx" ON "scans"("timestamp");

-- CreateIndex
CREATE INDEX "scans_device_type_idx" ON "scans"("device_type");

-- CreateIndex
CREATE INDEX "scans_country_idx" ON "scans"("country");

-- AddForeignKey
ALTER TABLE "scans" ADD CONSTRAINT "scans_qr_id_fkey" FOREIGN KEY ("qr_id") REFERENCES "qr_codes"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
