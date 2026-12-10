# Database foundation

## Migration status

The Prisma schema is the source for the initial PostgreSQL structure. The
migrations in this directory are prepared for review and have not been
applied. The initial migration creates the current schema; the following
integrity migration adds PostgreSQL constraints that Prisma schema syntax
cannot represent. No database provisioning or migration execution is part of
this documentation change.

Review both migration files before applying them to a confirmed, empty,
non-production database. These migrations contain DDL only; they do not
create facility, patient, staff, medication, prescription, or other records.
The integrity migration does not rewrite existing account or contact values.
If existing rows violate a new unique index or check constraint, PostgreSQL
will reject the migration. Resolve such conflicts through an explicitly
reviewed data plan; never normalize or merge healthcare records silently.

Each migration file is wrapped in its own PostgreSQL transaction and commits
independently. If a statement fails before that migration's `COMMIT`, its
transaction is rolled back; a migration that committed earlier remains
applied. Prisma records a failed migration in `_prisma_migrations` and stops
later migrations. Inspect the migration record, error log, and database state
before recovery. Do not blindly retry, reset, or use `db push`; repair or
manually roll back only under an approved recovery plan, then mark the
migration state appropriately.

## Integrity constraints

The custom integrity migration enforces:

- Account-security and session token hashes contain exactly 64 lowercase
  hexadecimal characters.
- Token/session expiration follows creation, and token consumed/revoked
  timestamps cannot precede creation. A security token cannot be both
  consumed and revoked.
- At most one unconsumed and unrevoked security token exists for an account
  and purpose. Expired tokens still occupy this unique key until they are
  consumed or revoked; token replacement logic must revoke prior outstanding
  tokens in the same transaction that creates the replacement.
- Account email uniqueness is case-insensitive through
  `lower(btrim(email))`. PostgreSQL's one-argument `btrim` removes ordinary
  space characters at the ends; it does not trim tabs, newlines, or every
  Unicode whitespace character. The existing Prisma `email @unique` index
  remains for Prisma's unique lookup API.
- A patient can have at most one non-revoked primary contact point of each
  contact type. Revoked contacts remain preserved.
- Prescription revision dose amounts must be finite and positive, end dates
  cannot precede start dates, and revision numbers must be positive.
- Delivery attempt numbers must be positive.

The partial indexes and checks are maintained in SQL because Prisma schema
syntax cannot express these definitions. Keep them in migration history when
changing the corresponding models.

## Application and transaction requirements

- Normalize account email input with trimming and lowercase before account
  creation, email updates, and login lookup. The database index prevents
  case variants and ordinary-space-padded variants from being stored as
  distinct accounts; other whitespace must be rejected or normalized by the
  application. The index does not rewrite existing values. Registration and
  email-change operations must handle uniqueness conflicts explicitly.
- If an account email is changed, revoke its outstanding email-verification
  tokens and clear `emailVerifiedAt` in the same transaction. Verification
  must compare the token's email snapshot with the account's current email.
  The current schema has no pending-email-change request model; confirmation
  of a new address before switching the account address remains a design
  decision. Password-reset tokens must not change email-verification state.
- Enforce email-verification expiry in application logic: 24 hours for email
  verification and 1 hour for password reset. Check expiry, purpose, account,
  email snapshot, consumption, and revocation when consuming a token. Email
  verification must compare the token snapshot with the account's current
  email; password reset must not change email-verification state.
- Token replacement and consumption must be transactional. Serialize token
  issuance per account/purpose (for example, lock the account row), revoke
  outstanding tokens before inserting a replacement, and retain the unique
  index as a concurrent-request safeguard. A consumer must atomically change
  an eligible token to consumed and perform the associated account operation.
- Dose events have composite foreign keys to their dose occurrence and
  patient, and corrections are constrained to the same patient. When a dose
  report is recorded, authorize the reporter in the backend and insert the
  event and update `DoseOccurrence.status` in one transaction. Treat reports
  as history; do not overwrite or automatically convert an unanswered dose
  from `UNCONFIRMED` to `MISSED`.
- Patient verification and email verification are separate gates. The
  database does not grant authorization: the API must enforce account status,
  email verification, facility verification, and explicit staff capabilities
  on every protected operation.
- The database cannot currently prove that an identity-change requester or
  dose reporter is the patient account. A composite foreign key would
  implicitly disallow staff or proxy reporting. Keep that relationship rule
  pending until requester/proxy semantics are approved.
- Validate schedule JSON against an approved, versioned contract before
  generating occurrences. Recurrence, PRN/tapering behavior, timezone and
  daylight-saving policies remain undecided.

## Audit protection

Use separate database roles: the migration/owner role manages schema, while
the runtime application role receives only the permissions it needs. For
`AuditEvent`, the runtime role should have `SELECT` and `INSERT`, but not
`UPDATE`, `DELETE`, or `TRUNCATE`. Do not run the application as a database
owner or superuser. A database owner can still bypass table permissions, so
stronger tamper evidence requires a separately controlled append-only or
WORM audit destination.

No mutation-blocking trigger is installed here: retention, correction, and
legally required deletion rules have not been approved. Audit metadata must
remain minimal and must not contain patient identity, medication details,
passwords, tokens, or contact values. Audit access and retention require
facility policy.

## Decisions still required

Before production use, the facility must approve patient identity and
matching fields, provider credential verification, medication catalogue
standard and attributes, supported prescription/schedule types, timezone and
daylight-saving behavior, reminder timing and retry policy, notification
consent and opt-out rules, dose correction and proxy reporting, retention and
deletion, session/MFA policy, encryption/key management, and provisioning of
the single facility record. These are intentionally not inferred by the
current schema or migrations.
