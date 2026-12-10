import { useState } from "react";
import { Info, LayoutDashboard, Menu, X } from "lucide-react";
import { Link, Route, Routes } from "react-router-dom";
import AuthPage from "./pages/AuthPage.jsx";
import HomePage from "./pages/HomePage.jsx";

function Brand() {
  return (
    <Link className="flex items-center gap-3" to="/" aria-label="M-Health home">
      <span className="flex size-10 items-center justify-center rounded-xl bg-blue-600 text-lg font-bold text-white shadow-sm shadow-blue-900/15">
        M
      </span>
      <span className="text-lg font-semibold tracking-tight text-slate-900">
        M-Health
      </span>
    </Link>
  );
}

function NavigationLinks({
  onNavigate,
  className = "",
  label = "Main navigation",
}) {
  return (
    <nav aria-label={label} className={className}>
      <Link
        className="flex items-center gap-3 rounded-xl bg-blue-50 px-3 py-2.5 text-sm font-semibold text-blue-700"
        to="/#overview"
        onClick={onNavigate}
      >
        <LayoutDashboard aria-hidden="true" size={18} />
        Overview
      </Link>
      <Link
        className="flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium text-slate-600 transition hover:bg-slate-100 hover:text-slate-900"
        to="/#about"
        onClick={onNavigate}
      >
        <Info aria-hidden="true" size={18} />
        About this starter
      </Link>
    </nav>
  );
}

function AppLayout() {
  const [isMobileNavOpen, setIsMobileNavOpen] = useState(false);

  return (
    <div className="min-h-screen bg-[#f5f8fc] text-slate-900">
      <aside className="fixed inset-y-0 left-0 z-20 hidden w-72 flex-col border-r border-slate-200/80 bg-white px-6 py-7 lg:flex">
        <Brand />
        <p className="mb-3 mt-12 px-3 text-xs font-semibold uppercase tracking-[0.16em] text-slate-400">
          Workspace
        </p>
        <NavigationLinks className="space-y-1" />
        <div className="mt-auto rounded-2xl bg-slate-50 p-4">
          <p className="text-sm font-semibold text-slate-800">A thoughtful start</p>
          <p className="mt-1 text-xs leading-5 text-slate-500">
            This frontend will grow step by step.
          </p>
        </div>
      </aside>

      <div className="lg:pl-72">
        <header className="sticky top-0 z-10 border-b border-slate-200/80 bg-white/95 px-5 py-4 backdrop-blur lg:hidden">
          <div className="flex items-center justify-between">
            <Brand />
            <button
              aria-controls="mobile-navigation"
              aria-expanded={isMobileNavOpen}
              aria-label={isMobileNavOpen ? "Close navigation" : "Open navigation"}
              className="flex size-10 items-center justify-center rounded-xl border border-slate-200 text-slate-700 transition hover:bg-slate-50"
              onClick={() => setIsMobileNavOpen((isOpen) => !isOpen)}
              type="button"
            >
              {isMobileNavOpen ? (
                <X aria-hidden="true" size={20} />
              ) : (
                <Menu aria-hidden="true" size={20} />
              )}
            </button>
          </div>
          {isMobileNavOpen && (
            <NavigationLinks
              className="mt-4 space-y-1 border-t border-slate-100 pt-4"
              label="Mobile navigation"
              onNavigate={() => setIsMobileNavOpen(false)}
            />
          )}
        </header>

        <main className="mx-auto max-w-6xl px-5 py-8 sm:px-8 sm:py-10 lg:px-12 lg:py-12">
          <Routes>
            <Route path="/" element={<HomePage />} />
            <Route
              path="/login"
              element={<AuthPage mode="login" key="login" />}
            />
            <Route
              path="/register"
              element={<AuthPage mode="register" key="register" />}
            />
          </Routes>
        </main>
      </div>
    </div>
  );
}

export default function App() {
  return <AppLayout />;
}
