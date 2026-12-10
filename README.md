# M-Health Medication Reminder System

A full-stack medication reminder system built with React, Vite, JavaScript,
Tailwind CSS, React Router, Node.js, Express, PostgreSQL, and Prisma.

This repository is being developed in milestones. The current foundation
includes a React frontend shell, an Express health endpoint with a test, and
a Prisma 7 PostgreSQL data model. It has no database migrations and contains
no patient or medication seed data.

## Planned project structure

```text
apps/
├── web/
│   └── src/
│       ├── components/
│       ├── features/
│       └── pages/
└── api/
    ├── prisma/
    ├── prisma/
    │   └── schema.prisma
    ├── prisma7.config.ts
    ├── src/
    │   ├── middleware/
    │   ├── routes/
    │   └── services/
    └── tests/
```

The web app will contain the React/Vite user interface and frontend tests
alongside the code they cover. The API app will contain the Express REST API,
Prisma schema and migrations, and API tests.

## Design and security goals

- Keep each patient's records private: patient-owned database rows will be
  associated with a patient identity, with PostgreSQL row-level security and
  server-side ownership checks planned as defense in depth. The API will derive
  the patient's identity from the authenticated session, not a client-supplied
  patient ID.
- Use explicit patient and administrator roles, enforced by the API on every
  protected operation. Administrative access will be limited to necessary
  functions.
- Store medication schedule time zones as IANA time-zone identifiers and
  account for daylight-saving transitions when calculating occurrences.
- Run reminder scheduling and delivery from a server-side background worker
  with durable job state, so reminders do not depend on a browser being open.
- Record important security events in an audit log with minimal metadata.
  Audit entries must not contain passwords, tokens, medication details, or
  other sensitive patient information.
- Do not create mock, demo, fabricated, or seeded patient or medication
  records.

## Planned milestones

1. Establish this repository structure and project guidance.
2. Build the React app shell, Tailwind styling, and routed pages.
3. Set up the Express API and verify a REST endpoint with Supertest.
4. Define the PostgreSQL/Prisma data model and migrations, including patient
   data isolation. The initial data model is defined; database policies and
   migrations remain unimplemented.
5. Add secure registration and login, password hashing, patient/admin roles,
   and security-event auditing.
6. Add medication management and timezone-aware reminders, scheduled by a
   server-side background worker.
7. Add focused frontend and API tests, including authentication,
   authorization, and patient data isolation; document local setup.

## Dependencies

Dependencies are recorded in the app package manifests and lockfiles. Any
dependency changes require prior approval.
