BEGIN;

-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "AccountStatus" AS ENUM ('ACTIVE', 'SUSPENDED', 'DISABLED');

-- CreateEnum
CREATE TYPE "AccountSecurityTokenPurpose" AS ENUM ('EMAIL_VERIFICATION', 'PASSWORD_RESET');

-- CreateEnum
CREATE TYPE "StaffRole" AS ENUM ('ADMINISTRATOR', 'HEALTHCARE_PROVIDER');

-- CreateEnum
CREATE TYPE "StaffCapability" AS ENUM ('APPROVE_VERIFICATION', 'APPROVE_IDENTITY_CHANGE', 'PRESCRIBE');

-- CreateEnum
CREATE TYPE "ContactPointType" AS ENUM ('EMAIL', 'PHONE');

-- CreateEnum
CREATE TYPE "VerificationCaseStatus" AS ENUM ('PENDING', 'NEEDS_INFORMATION', 'APPROVED', 'REJECTED', 'WITHDRAWN');

-- CreateEnum
CREATE TYPE "VerificationDecisionOutcome" AS ENUM ('NEEDS_INFORMATION', 'APPROVED', 'REJECTED');

-- CreateEnum
CREATE TYPE "IdentityChangeStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED', 'WITHDRAWN');

-- CreateEnum
CREATE TYPE "MedicationCatalogStatus" AS ENUM ('ACTIVE', 'INACTIVE');

-- CreateEnum
CREATE TYPE "PrescriptionStatus" AS ENUM ('ACTIVE', 'DISCONTINUED', 'COMPLETED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "DoseStatus" AS ENUM ('UNCONFIRMED', 'TAKEN', 'MISSED', 'SKIPPED');

-- CreateEnum
CREATE TYPE "DoseReportStatus" AS ENUM ('TAKEN', 'MISSED', 'SKIPPED');

-- CreateEnum
CREATE TYPE "NotificationChannel" AS ENUM ('IN_APP', 'SMS', 'EMAIL');

-- CreateEnum
CREATE TYPE "DeliveryStatus" AS ENUM ('PENDING', 'PROCESSING', 'SENT', 'FAILED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "DeliveryAttemptStatus" AS ENUM ('SUCCEEDED', 'FAILED');

-- CreateTable
CREATE TABLE "Facility" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "Facility_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Account" (
    "id" UUID NOT NULL,
    "email" TEXT NOT NULL,
    "emailVerifiedAt" TIMESTAMPTZ(6),
    "passwordHash" TEXT NOT NULL,
    "status" "AccountStatus" NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "Account_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AccountSecurityToken" (
    "id" UUID NOT NULL,
    "accountId" UUID NOT NULL,
    "purpose" "AccountSecurityTokenPurpose" NOT NULL,
    "tokenHash" CHAR(64) NOT NULL,
    "emailSnapshot" TEXT NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMPTZ(6) NOT NULL,
    "consumedAt" TIMESTAMPTZ(6),
    "revokedAt" TIMESTAMPTZ(6),

    CONSTRAINT "AccountSecurityToken_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AccountSession" (
    "id" UUID NOT NULL,
    "accountId" UUID NOT NULL,
    "tokenHash" CHAR(64) NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMPTZ(6) NOT NULL,
    "lastUsedAt" TIMESTAMPTZ(6),
    "revokedAt" TIMESTAMPTZ(6),

    CONSTRAINT "AccountSession_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PatientProfile" (
    "id" UUID NOT NULL,
    "accountId" UUID NOT NULL,
    "timeZoneId" TEXT,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "PatientProfile_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PatientContactPoint" (
    "id" UUID NOT NULL,
    "patientId" UUID NOT NULL,
    "type" "ContactPointType" NOT NULL,
    "value" TEXT NOT NULL,
    "normalizedValue" TEXT NOT NULL,
    "isPrimary" BOOLEAN NOT NULL DEFAULT false,
    "verifiedAt" TIMESTAMPTZ(6),
    "consentAt" TIMESTAMPTZ(6),
    "revokedAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "PatientContactPoint_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StaffProfile" (
    "id" UUID NOT NULL,
    "accountId" UUID NOT NULL,
    "facilityId" UUID NOT NULL,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "StaffProfile_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StaffRoleAssignment" (
    "id" UUID NOT NULL,
    "staffId" UUID NOT NULL,
    "role" "StaffRole" NOT NULL,
    "assignedByAccountId" UUID,
    "assignedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revokedAt" TIMESTAMPTZ(6),

    CONSTRAINT "StaffRoleAssignment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StaffCapabilityGrant" (
    "id" UUID NOT NULL,
    "staffId" UUID NOT NULL,
    "capability" "StaffCapability" NOT NULL,
    "grantedByAccountId" UUID,
    "grantedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMPTZ(6),
    "revokedAt" TIMESTAMPTZ(6),

    CONSTRAINT "StaffCapabilityGrant_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PatientVerificationCase" (
    "id" UUID NOT NULL,
    "patientId" UUID NOT NULL,
    "status" "VerificationCaseStatus" NOT NULL DEFAULT 'PENDING',
    "submittedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "PatientVerificationCase_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PatientVerificationDecision" (
    "id" UUID NOT NULL,
    "caseId" UUID NOT NULL,
    "reviewerStaffId" UUID NOT NULL,
    "reviewerAccountId" UUID NOT NULL,
    "outcome" "VerificationDecisionOutcome" NOT NULL,
    "reasonCode" TEXT,
    "decidedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PatientVerificationDecision_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PatientIdentityChangeRequest" (
    "id" UUID NOT NULL,
    "patientId" UUID NOT NULL,
    "requestedById" UUID NOT NULL,
    "proposedIdentity" JSONB NOT NULL,
    "status" "IdentityChangeStatus" NOT NULL DEFAULT 'PENDING',
    "requestedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "PatientIdentityChangeRequest_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PatientIdentityChangeDecision" (
    "id" UUID NOT NULL,
    "requestId" UUID NOT NULL,
    "reviewerStaffId" UUID NOT NULL,
    "reviewerAccountId" UUID NOT NULL,
    "approved" BOOLEAN NOT NULL,
    "reasonCode" TEXT,
    "decidedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PatientIdentityChangeDecision_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "MedicationCatalogItem" (
    "id" UUID NOT NULL,
    "facilityId" UUID NOT NULL,
    "displayName" TEXT NOT NULL,
    "catalogCode" TEXT,
    "status" "MedicationCatalogStatus" NOT NULL DEFAULT 'ACTIVE',
    "createdByStaffId" UUID NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "MedicationCatalogItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Prescription" (
    "id" UUID NOT NULL,
    "patientId" UUID NOT NULL,
    "status" "PrescriptionStatus" NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "Prescription_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PrescriptionRevision" (
    "id" UUID NOT NULL,
    "prescriptionId" UUID NOT NULL,
    "patientId" UUID NOT NULL,
    "revisionNumber" INTEGER NOT NULL,
    "medicationCatalogItemId" UUID NOT NULL,
    "authorizedByStaffId" UUID NOT NULL,
    "doseAmount" DECIMAL(65,30) NOT NULL,
    "doseUnit" TEXT NOT NULL,
    "startsOn" DATE NOT NULL,
    "endsOn" DATE,
    "recordedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PrescriptionRevision_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PrescriptionSchedule" (
    "id" UUID NOT NULL,
    "prescriptionRevisionId" UUID NOT NULL,
    "patientId" UUID NOT NULL,
    "timeZoneId" TEXT NOT NULL,
    "definition" JSONB NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PrescriptionSchedule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DoseOccurrence" (
    "id" UUID NOT NULL,
    "prescriptionScheduleId" UUID NOT NULL,
    "patientId" UUID NOT NULL,
    "occurrenceKey" TEXT NOT NULL,
    "scheduledAt" TIMESTAMPTZ(6) NOT NULL,
    "localDate" DATE NOT NULL,
    "localTime" TIME(0) NOT NULL,
    "timeZoneId" TEXT NOT NULL,
    "status" "DoseStatus" NOT NULL DEFAULT 'UNCONFIRMED',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "DoseOccurrence_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DoseStatusEvent" (
    "id" UUID NOT NULL,
    "occurrenceId" UUID NOT NULL,
    "patientId" UUID NOT NULL,
    "reportedByAccountId" UUID NOT NULL,
    "status" "DoseReportStatus" NOT NULL,
    "reportedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "correctsEventId" UUID,

    CONSTRAINT "DoseStatusEvent_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "NotificationPreference" (
    "id" UUID NOT NULL,
    "patientId" UUID NOT NULL,
    "channel" "NotificationChannel" NOT NULL,
    "enabled" BOOLEAN NOT NULL DEFAULT false,
    "consentAt" TIMESTAMPTZ(6),
    "revokedAt" TIMESTAMPTZ(6),
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "NotificationPreference_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ReminderDelivery" (
    "id" UUID NOT NULL,
    "occurrenceId" UUID NOT NULL,
    "patientId" UUID NOT NULL,
    "channel" "NotificationChannel" NOT NULL,
    "status" "DeliveryStatus" NOT NULL DEFAULT 'PENDING',
    "scheduledFor" TIMESTAMPTZ(6) NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "providerMessageId" TEXT,
    "lastErrorCode" TEXT,
    "sentAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "ReminderDelivery_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DeliveryAttempt" (
    "id" UUID NOT NULL,
    "deliveryId" UUID NOT NULL,
    "patientId" UUID NOT NULL,
    "attemptNumber" INTEGER NOT NULL,
    "status" "DeliveryAttemptStatus" NOT NULL,
    "startedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completedAt" TIMESTAMPTZ(6),
    "errorCode" TEXT,
    "providerMessageId" TEXT,

    CONSTRAINT "DeliveryAttempt_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AuditEvent" (
    "id" UUID NOT NULL,
    "actorId" UUID,
    "patientId" UUID,
    "action" TEXT NOT NULL,
    "targetType" TEXT NOT NULL,
    "targetId" TEXT,
    "occurredAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "requestId" TEXT,
    "metadata" JSONB,

    CONSTRAINT "AuditEvent_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Account_email_key" ON "Account"("email");

-- CreateIndex
CREATE INDEX "Account_status_idx" ON "Account"("status");

-- CreateIndex
CREATE UNIQUE INDEX "AccountSecurityToken_tokenHash_key" ON "AccountSecurityToken"("tokenHash");

-- CreateIndex
CREATE INDEX "AccountSecurityToken_accountId_purpose_consumedAt_revokedAt_idx" ON "AccountSecurityToken"("accountId", "purpose", "consumedAt", "revokedAt");

-- CreateIndex
CREATE INDEX "AccountSecurityToken_expiresAt_idx" ON "AccountSecurityToken"("expiresAt");

-- CreateIndex
CREATE UNIQUE INDEX "AccountSession_tokenHash_key" ON "AccountSession"("tokenHash");

-- CreateIndex
CREATE INDEX "AccountSession_accountId_revokedAt_expiresAt_idx" ON "AccountSession"("accountId", "revokedAt", "expiresAt");

-- CreateIndex
CREATE INDEX "AccountSession_expiresAt_idx" ON "AccountSession"("expiresAt");

-- CreateIndex
CREATE UNIQUE INDEX "PatientProfile_accountId_key" ON "PatientProfile"("accountId");

-- CreateIndex
CREATE INDEX "PatientProfile_createdAt_idx" ON "PatientProfile"("createdAt");

-- CreateIndex
CREATE INDEX "PatientContactPoint_patientId_type_isPrimary_idx" ON "PatientContactPoint"("patientId", "type", "isPrimary");

-- CreateIndex
CREATE UNIQUE INDEX "PatientContactPoint_patientId_type_normalizedValue_key" ON "PatientContactPoint"("patientId", "type", "normalizedValue");

-- CreateIndex
CREATE UNIQUE INDEX "StaffProfile_accountId_key" ON "StaffProfile"("accountId");

-- CreateIndex
CREATE INDEX "StaffProfile_facilityId_isActive_idx" ON "StaffProfile"("facilityId", "isActive");

-- CreateIndex
CREATE UNIQUE INDEX "StaffProfile_id_accountId_key" ON "StaffProfile"("id", "accountId");

-- CreateIndex
CREATE INDEX "StaffRoleAssignment_staffId_role_revokedAt_idx" ON "StaffRoleAssignment"("staffId", "role", "revokedAt");

-- CreateIndex
CREATE INDEX "StaffCapabilityGrant_staffId_capability_revokedAt_idx" ON "StaffCapabilityGrant"("staffId", "capability", "revokedAt");

-- CreateIndex
CREATE INDEX "PatientVerificationCase_patientId_status_idx" ON "PatientVerificationCase"("patientId", "status");

-- CreateIndex
CREATE INDEX "PatientVerificationCase_status_submittedAt_idx" ON "PatientVerificationCase"("status", "submittedAt");

-- CreateIndex
CREATE INDEX "PatientVerificationDecision_caseId_decidedAt_idx" ON "PatientVerificationDecision"("caseId", "decidedAt");

-- CreateIndex
CREATE INDEX "PatientVerificationDecision_reviewerStaffId_decidedAt_idx" ON "PatientVerificationDecision"("reviewerStaffId", "decidedAt");

-- CreateIndex
CREATE INDEX "PatientIdentityChangeRequest_patientId_status_idx" ON "PatientIdentityChangeRequest"("patientId", "status");

-- CreateIndex
CREATE INDEX "PatientIdentityChangeRequest_status_requestedAt_idx" ON "PatientIdentityChangeRequest"("status", "requestedAt");

-- CreateIndex
CREATE INDEX "PatientIdentityChangeDecision_requestId_decidedAt_idx" ON "PatientIdentityChangeDecision"("requestId", "decidedAt");

-- CreateIndex
CREATE INDEX "PatientIdentityChangeDecision_reviewerStaffId_decidedAt_idx" ON "PatientIdentityChangeDecision"("reviewerStaffId", "decidedAt");

-- CreateIndex
CREATE INDEX "MedicationCatalogItem_facilityId_status_displayName_idx" ON "MedicationCatalogItem"("facilityId", "status", "displayName");

-- CreateIndex
CREATE UNIQUE INDEX "MedicationCatalogItem_facilityId_catalogCode_key" ON "MedicationCatalogItem"("facilityId", "catalogCode");

-- CreateIndex
CREATE INDEX "Prescription_patientId_status_idx" ON "Prescription"("patientId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "Prescription_id_patientId_key" ON "Prescription"("id", "patientId");

-- CreateIndex
CREATE INDEX "PrescriptionRevision_patientId_startsOn_idx" ON "PrescriptionRevision"("patientId", "startsOn");

-- CreateIndex
CREATE UNIQUE INDEX "PrescriptionRevision_id_patientId_key" ON "PrescriptionRevision"("id", "patientId");

-- CreateIndex
CREATE UNIQUE INDEX "PrescriptionRevision_prescriptionId_revisionNumber_key" ON "PrescriptionRevision"("prescriptionId", "revisionNumber");

-- CreateIndex
CREATE UNIQUE INDEX "PrescriptionSchedule_prescriptionRevisionId_key" ON "PrescriptionSchedule"("prescriptionRevisionId");

-- CreateIndex
CREATE INDEX "PrescriptionSchedule_patientId_timeZoneId_idx" ON "PrescriptionSchedule"("patientId", "timeZoneId");

-- CreateIndex
CREATE UNIQUE INDEX "PrescriptionSchedule_prescriptionRevisionId_patientId_key" ON "PrescriptionSchedule"("prescriptionRevisionId", "patientId");

-- CreateIndex
CREATE UNIQUE INDEX "PrescriptionSchedule_id_patientId_key" ON "PrescriptionSchedule"("id", "patientId");

-- CreateIndex
CREATE INDEX "DoseOccurrence_patientId_scheduledAt_status_idx" ON "DoseOccurrence"("patientId", "scheduledAt", "status");

-- CreateIndex
CREATE UNIQUE INDEX "DoseOccurrence_id_patientId_key" ON "DoseOccurrence"("id", "patientId");

-- CreateIndex
CREATE UNIQUE INDEX "DoseOccurrence_prescriptionScheduleId_occurrenceKey_key" ON "DoseOccurrence"("prescriptionScheduleId", "occurrenceKey");

-- CreateIndex
CREATE INDEX "DoseStatusEvent_occurrenceId_reportedAt_idx" ON "DoseStatusEvent"("occurrenceId", "reportedAt");

-- CreateIndex
CREATE INDEX "DoseStatusEvent_patientId_reportedAt_idx" ON "DoseStatusEvent"("patientId", "reportedAt");

-- CreateIndex
CREATE UNIQUE INDEX "DoseStatusEvent_id_patientId_key" ON "DoseStatusEvent"("id", "patientId");

-- CreateIndex
CREATE UNIQUE INDEX "NotificationPreference_patientId_channel_key" ON "NotificationPreference"("patientId", "channel");

-- CreateIndex
CREATE UNIQUE INDEX "ReminderDelivery_idempotencyKey_key" ON "ReminderDelivery"("idempotencyKey");

-- CreateIndex
CREATE INDEX "ReminderDelivery_status_scheduledFor_idx" ON "ReminderDelivery"("status", "scheduledFor");

-- CreateIndex
CREATE INDEX "ReminderDelivery_patientId_scheduledFor_idx" ON "ReminderDelivery"("patientId", "scheduledFor");

-- CreateIndex
CREATE UNIQUE INDEX "ReminderDelivery_occurrenceId_channel_key" ON "ReminderDelivery"("occurrenceId", "channel");

-- CreateIndex
CREATE UNIQUE INDEX "ReminderDelivery_id_patientId_key" ON "ReminderDelivery"("id", "patientId");

-- CreateIndex
CREATE INDEX "DeliveryAttempt_patientId_startedAt_idx" ON "DeliveryAttempt"("patientId", "startedAt");

-- CreateIndex
CREATE UNIQUE INDEX "DeliveryAttempt_deliveryId_attemptNumber_key" ON "DeliveryAttempt"("deliveryId", "attemptNumber");

-- CreateIndex
CREATE INDEX "AuditEvent_actorId_occurredAt_idx" ON "AuditEvent"("actorId", "occurredAt");

-- CreateIndex
CREATE INDEX "AuditEvent_patientId_occurredAt_idx" ON "AuditEvent"("patientId", "occurredAt");

-- CreateIndex
CREATE INDEX "AuditEvent_targetType_targetId_occurredAt_idx" ON "AuditEvent"("targetType", "targetId", "occurredAt");

-- AddForeignKey
ALTER TABLE "AccountSecurityToken" ADD CONSTRAINT "AccountSecurityToken_accountId_fkey" FOREIGN KEY ("accountId") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AccountSession" ADD CONSTRAINT "AccountSession_accountId_fkey" FOREIGN KEY ("accountId") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PatientProfile" ADD CONSTRAINT "PatientProfile_accountId_fkey" FOREIGN KEY ("accountId") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PatientContactPoint" ADD CONSTRAINT "PatientContactPoint_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES "PatientProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StaffProfile" ADD CONSTRAINT "StaffProfile_accountId_fkey" FOREIGN KEY ("accountId") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StaffProfile" ADD CONSTRAINT "StaffProfile_facilityId_fkey" FOREIGN KEY ("facilityId") REFERENCES "Facility"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StaffRoleAssignment" ADD CONSTRAINT "StaffRoleAssignment_staffId_fkey" FOREIGN KEY ("staffId") REFERENCES "StaffProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StaffRoleAssignment" ADD CONSTRAINT "StaffRoleAssignment_assignedByAccountId_fkey" FOREIGN KEY ("assignedByAccountId") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StaffCapabilityGrant" ADD CONSTRAINT "StaffCapabilityGrant_staffId_fkey" FOREIGN KEY ("staffId") REFERENCES "StaffProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StaffCapabilityGrant" ADD CONSTRAINT "StaffCapabilityGrant_grantedByAccountId_fkey" FOREIGN KEY ("grantedByAccountId") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PatientVerificationCase" ADD CONSTRAINT "PatientVerificationCase_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES "PatientProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PatientVerificationDecision" ADD CONSTRAINT "PatientVerificationDecision_caseId_fkey" FOREIGN KEY ("caseId") REFERENCES "PatientVerificationCase"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PatientVerificationDecision" ADD CONSTRAINT "PatientVerificationDecision_reviewerStaffId_reviewerAccoun_fkey" FOREIGN KEY ("reviewerStaffId", "reviewerAccountId") REFERENCES "StaffProfile"("id", "accountId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PatientIdentityChangeRequest" ADD CONSTRAINT "PatientIdentityChangeRequest_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES "PatientProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PatientIdentityChangeRequest" ADD CONSTRAINT "PatientIdentityChangeRequest_requestedById_fkey" FOREIGN KEY ("requestedById") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PatientIdentityChangeDecision" ADD CONSTRAINT "PatientIdentityChangeDecision_requestId_fkey" FOREIGN KEY ("requestId") REFERENCES "PatientIdentityChangeRequest"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PatientIdentityChangeDecision" ADD CONSTRAINT "PatientIdentityChangeDecision_reviewerStaffId_reviewerAcco_fkey" FOREIGN KEY ("reviewerStaffId", "reviewerAccountId") REFERENCES "StaffProfile"("id", "accountId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "MedicationCatalogItem" ADD CONSTRAINT "MedicationCatalogItem_facilityId_fkey" FOREIGN KEY ("facilityId") REFERENCES "Facility"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "MedicationCatalogItem" ADD CONSTRAINT "MedicationCatalogItem_createdByStaffId_fkey" FOREIGN KEY ("createdByStaffId") REFERENCES "StaffProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Prescription" ADD CONSTRAINT "Prescription_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES "PatientProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PrescriptionRevision" ADD CONSTRAINT "PrescriptionRevision_prescriptionId_patientId_fkey" FOREIGN KEY ("prescriptionId", "patientId") REFERENCES "Prescription"("id", "patientId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PrescriptionRevision" ADD CONSTRAINT "PrescriptionRevision_medicationCatalogItemId_fkey" FOREIGN KEY ("medicationCatalogItemId") REFERENCES "MedicationCatalogItem"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PrescriptionRevision" ADD CONSTRAINT "PrescriptionRevision_authorizedByStaffId_fkey" FOREIGN KEY ("authorizedByStaffId") REFERENCES "StaffProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PrescriptionSchedule" ADD CONSTRAINT "PrescriptionSchedule_prescriptionRevisionId_patientId_fkey" FOREIGN KEY ("prescriptionRevisionId", "patientId") REFERENCES "PrescriptionRevision"("id", "patientId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DoseOccurrence" ADD CONSTRAINT "DoseOccurrence_prescriptionScheduleId_patientId_fkey" FOREIGN KEY ("prescriptionScheduleId", "patientId") REFERENCES "PrescriptionSchedule"("id", "patientId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DoseOccurrence" ADD CONSTRAINT "DoseOccurrence_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES "PatientProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DoseStatusEvent" ADD CONSTRAINT "DoseStatusEvent_occurrenceId_patientId_fkey" FOREIGN KEY ("occurrenceId", "patientId") REFERENCES "DoseOccurrence"("id", "patientId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DoseStatusEvent" ADD CONSTRAINT "DoseStatusEvent_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES "PatientProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DoseStatusEvent" ADD CONSTRAINT "DoseStatusEvent_reportedByAccountId_fkey" FOREIGN KEY ("reportedByAccountId") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DoseStatusEvent" ADD CONSTRAINT "DoseStatusEvent_correctsEventId_patientId_fkey" FOREIGN KEY ("correctsEventId", "patientId") REFERENCES "DoseStatusEvent"("id", "patientId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "NotificationPreference" ADD CONSTRAINT "NotificationPreference_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES "PatientProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ReminderDelivery" ADD CONSTRAINT "ReminderDelivery_occurrenceId_patientId_fkey" FOREIGN KEY ("occurrenceId", "patientId") REFERENCES "DoseOccurrence"("id", "patientId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ReminderDelivery" ADD CONSTRAINT "ReminderDelivery_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES "PatientProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DeliveryAttempt" ADD CONSTRAINT "DeliveryAttempt_deliveryId_patientId_fkey" FOREIGN KEY ("deliveryId", "patientId") REFERENCES "ReminderDelivery"("id", "patientId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditEvent" ADD CONSTRAINT "AuditEvent_actorId_fkey" FOREIGN KEY ("actorId") REFERENCES "Account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditEvent" ADD CONSTRAINT "AuditEvent_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES "PatientProfile"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

COMMIT;
