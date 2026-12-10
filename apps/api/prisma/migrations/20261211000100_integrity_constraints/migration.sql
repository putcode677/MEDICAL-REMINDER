BEGIN;

-- Constraints not representable in the Prisma schema.

ALTER TABLE "AccountSecurityToken"
    ADD CONSTRAINT "AccountSecurityToken_tokenHash_hex_ck"
        CHECK ("tokenHash"::text ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT "AccountSecurityToken_expiry_after_create_ck"
        CHECK ("expiresAt" > "createdAt"),
    ADD CONSTRAINT "AccountSecurityToken_consumed_after_create_ck"
        CHECK ("consumedAt" IS NULL OR "consumedAt" >= "createdAt"),
    ADD CONSTRAINT "AccountSecurityToken_revoked_after_create_ck"
        CHECK ("revokedAt" IS NULL OR "revokedAt" >= "createdAt"),
    ADD CONSTRAINT "AccountSecurityToken_single_terminal_state_ck"
        CHECK ("consumedAt" IS NULL OR "revokedAt" IS NULL);

CREATE UNIQUE INDEX "AccountSecurityToken_outstanding_account_purpose_uq"
    ON "AccountSecurityToken" ("accountId", "purpose")
    WHERE "consumedAt" IS NULL AND "revokedAt" IS NULL;

ALTER TABLE "AccountSession"
    ADD CONSTRAINT "AccountSession_tokenHash_hex_ck"
        CHECK ("tokenHash"::text ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT "AccountSession_expiry_after_create_ck"
        CHECK ("expiresAt" > "createdAt"),
    ADD CONSTRAINT "AccountSession_last_used_after_create_ck"
        CHECK ("lastUsedAt" IS NULL OR "lastUsedAt" >= "createdAt"),
    ADD CONSTRAINT "AccountSession_revoked_after_create_ck"
        CHECK ("revokedAt" IS NULL OR "revokedAt" >= "createdAt");

CREATE UNIQUE INDEX "Account_email_normalized_uq"
    ON "Account" (lower(btrim("email")));

CREATE UNIQUE INDEX "PatientContactPoint_active_primary_uq"
    ON "PatientContactPoint" ("patientId", "type")
    WHERE "isPrimary" AND "revokedAt" IS NULL;

ALTER TABLE "PrescriptionRevision"
    ADD CONSTRAINT "PrescriptionRevision_positive_dose_ck"
        CHECK ("doseAmount" > 0 AND "doseAmount" < 'Infinity'::numeric),
    ADD CONSTRAINT "PrescriptionRevision_valid_date_range_ck"
        CHECK ("endsOn" IS NULL OR "endsOn" >= "startsOn"),
    ADD CONSTRAINT "PrescriptionRevision_positive_revision_number_ck"
        CHECK ("revisionNumber" > 0);

ALTER TABLE "DeliveryAttempt"
    ADD CONSTRAINT "DeliveryAttempt_positive_attempt_number_ck"
        CHECK ("attemptNumber" > 0);

COMMIT;
