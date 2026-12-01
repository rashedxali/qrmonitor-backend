/*
  Warnings:

  - You are about to drop the column `url` on the `qr_codes` table. All the data in the column will be lost.
  - Added the required column `target_url` to the `qr_codes` table without a default value. This is not possible if the table is not empty.

*/
-- AlterTable
ALTER TABLE "qr_codes" DROP COLUMN "url",
ADD COLUMN     "settings" JSONB,
ADD COLUMN     "target_url" TEXT NOT NULL,
ADD COLUMN     "total_edits" INTEGER NOT NULL DEFAULT 0,
ALTER COLUMN "description" DROP NOT NULL,
ALTER COLUMN "total_scans" SET DEFAULT 0,
ALTER COLUMN "unique_scans" SET DEFAULT 0,
ALTER COLUMN "last_scan" DROP NOT NULL;
