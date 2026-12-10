import { ArrowUpRight, Compass, HeartPulse } from "lucide-react";
import { Link } from "react-router-dom";

const highlights = [
  {
    icon: Compass,
    title: "Made for clarity",
    description:
      "A calm, considered foundation that will grow one step at a time.",
  },
  {
    icon: HeartPulse,
    title: "A work in progress",
    description:
      "No patient accounts or medication data are part of this starter yet.",
  },
];

export default function HomePage() {
  return (
    <div className="space-y-8 sm:space-y-10">
      <section
        aria-labelledby="welcome-heading"
        className="scroll-mt-24"
        id="overview"
      >
        <div className="mb-7 flex flex-wrap items-center justify-between gap-3">
          <div>
            <p className="text-sm font-medium text-slate-500">Your care, at your pace</p>
            <h1
              className="mt-2 text-3xl font-semibold tracking-tight text-slate-950 sm:text-4xl"
              id="welcome-heading"
            >
              Welcome to M-Health
            </h1>
          </div>
          <span className="inline-flex items-center gap-2 rounded-full border border-blue-100 bg-white px-3 py-1.5 text-xs font-medium text-blue-700">
            <span aria-hidden="true" className="size-2 rounded-full bg-blue-500" />
            Frontend foundation
          </span>
        </div>
        <div className="mb-5 flex flex-wrap gap-3">
          <Link
            className="inline-flex min-h-11 items-center rounded-xl bg-blue-700 px-4 py-2.5 text-sm font-semibold text-white transition hover:bg-blue-800"
            to="/register"
          >
            Create an account
          </Link>
          <Link
            className="inline-flex min-h-11 items-center rounded-xl border border-slate-300 bg-white px-4 py-2.5 text-sm font-semibold text-slate-700 transition hover:bg-slate-50"
            to="/login"
          >
            Sign in
          </Link>
        </div>

        <div className="relative overflow-hidden rounded-3xl bg-gradient-to-br from-blue-700 via-blue-800 to-indigo-950 px-6 py-8 text-white shadow-xl shadow-blue-950/10 sm:px-9 sm:py-10">
          <div
            aria-hidden="true"
            className="pointer-events-none absolute -right-14 -top-20 size-64 rounded-full border-[36px] border-white/5 sm:size-80"
          />
          <div className="relative max-w-2xl">
            <p className="text-sm font-medium text-blue-100">A fresh beginning</p>
            <h2 className="mt-3 text-2xl font-semibold tracking-tight sm:text-3xl">
              A calm, clear starting point for your care.
            </h2>
            <p className="mt-3 max-w-xl text-sm leading-6 text-blue-100 sm:text-base sm:leading-7">
              This simple home page sets the foundation for the M-Health
              experience. More will be added in future milestones.
            </p>
            <a
              className="mt-6 inline-flex min-h-11 items-center gap-2 rounded-xl bg-white px-4 py-2.5 text-sm font-semibold text-blue-800 transition hover:bg-blue-50 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
              href="#about"
            >
              About this starter
              <ArrowUpRight aria-hidden="true" size={17} />
            </a>
          </div>
        </div>
      </section>

      <section aria-label="Getting started" className="grid gap-4 sm:grid-cols-2">
        {highlights.map(({ icon: Icon, title, description }) => (
          <article
            className="rounded-2xl border border-slate-200/80 bg-white p-5 shadow-sm shadow-slate-900/[0.02] sm:p-6"
            key={title}
          >
            <span className="flex size-11 items-center justify-center rounded-xl bg-blue-50 text-blue-700">
              <Icon aria-hidden="true" size={21} />
            </span>
            <h2 className="mt-4 text-base font-semibold text-slate-900">{title}</h2>
            <p className="mt-2 text-sm leading-6 text-slate-600">{description}</p>
          </article>
        ))}
      </section>

      <section
        aria-labelledby="about-heading"
        className="scroll-mt-24 rounded-2xl border border-slate-200/80 bg-white px-5 py-6 sm:px-7"
        id="about"
      >
        <h2 className="text-lg font-semibold text-slate-900" id="about-heading">
          A thoughtful foundation
        </h2>
        <p className="mt-2 max-w-3xl text-sm leading-6 text-slate-600">
          This milestone establishes the navigation, responsive layout, and
          visual language. It does not collect or store patient information.
        </p>
      </section>
    </div>
  );
}
