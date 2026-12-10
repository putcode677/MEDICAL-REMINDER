import { useState } from "react";
import { Link } from "react-router-dom";

const fieldClassName =
  "mt-2 min-h-11 w-full rounded-xl border border-slate-300 bg-white px-3 text-sm text-slate-900 outline-none transition placeholder:text-slate-400 focus:border-blue-600 focus:ring-2 focus:ring-blue-100";

export default function AuthPage({ mode }) {
  const isRegistration = mode === "register";
  const [message, setMessage] = useState("");

  function handleSubmit(event) {
    event.preventDefault();

    if (isRegistration) {
      const formData = new FormData(event.currentTarget);
      if (formData.get("password") !== formData.get("confirmPassword")) {
        setMessage("The passwords do not match.");
        return;
      }
    }

    setMessage(
      "Authentication is not connected yet. Your information was not submitted.",
    );
  }

  return (
    <section
      aria-labelledby="auth-heading"
      className="mx-auto max-w-md rounded-3xl border border-slate-200/80 bg-white p-6 shadow-sm sm:p-8"
    >
      <p className="text-sm font-medium text-blue-700">M-Health account</p>
      <h1
        className="mt-2 text-2xl font-semibold tracking-tight text-slate-950"
        id="auth-heading"
      >
        {isRegistration ? "Create your account" : "Sign in"}
      </h1>
      <p className="mt-2 text-sm leading-6 text-slate-600">
        {isRegistration
          ? "Create an account to begin the registration process."
          : "Sign in to your M-Health account."}
      </p>

      <form className="mt-6 space-y-5" onSubmit={handleSubmit}>
        <div>
          <label
            className="text-sm font-medium text-slate-800"
            htmlFor="account-email"
          >
            Email address
          </label>
          <input
            autoComplete="email"
            className={fieldClassName}
            id="account-email"
            name="email"
            required
            type="email"
          />
        </div>

        <div>
          <label
            className="text-sm font-medium text-slate-800"
            htmlFor="account-password"
          >
            Password
          </label>
          <input
            autoComplete={isRegistration ? "new-password" : "current-password"}
            className={fieldClassName}
            id="account-password"
            name="password"
            required
            type="password"
          />
        </div>

        {isRegistration && (
          <div>
            <label
              className="text-sm font-medium text-slate-800"
              htmlFor="confirm-password"
            >
              Confirm password
            </label>
            <input
              autoComplete="new-password"
              className={fieldClassName}
              id="confirm-password"
              name="confirmPassword"
              required
              type="password"
            />
          </div>
        )}

        <button
          className="min-h-11 w-full rounded-xl bg-blue-700 px-4 py-2.5 text-sm font-semibold text-white transition hover:bg-blue-800 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-blue-700"
          type="submit"
        >
          {isRegistration ? "Create account" : "Sign in"}
        </button>
      </form>

      {message && (
        <p
          aria-live="polite"
          className="mt-4 rounded-xl bg-amber-50 px-3 py-2 text-sm text-amber-900"
          role="status"
        >
          {message}
        </p>
      )}

      <p className="mt-6 text-center text-sm text-slate-600">
        {isRegistration ? "Already have an account?" : "New to M-Health?"}{" "}
        <Link
          className="font-semibold text-blue-700 underline-offset-4 hover:underline"
          to={isRegistration ? "/login" : "/register"}
        >
          {isRegistration ? "Sign in" : "Create an account"}
        </Link>
      </p>
    </section>
  );
}
