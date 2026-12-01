-- DropForeignKey
ALTER TABLE "scans" DROP CONSTRAINT "scans_qr_id_fkey";

-- AddForeignKey
ALTER TABLE "scans" ADD CONSTRAINT "scans_qr_id_fkey" FOREIGN KEY ("qr_id") REFERENCES "qr_codes"("id") ON DELETE CASCADE ON UPDATE CASCADE;
