import { render, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { BrowserRouter } from "react-router-dom";
import { describe, expect, it } from "vitest";
import App from "./App.jsx";

function renderApp() {
  return render(
    <BrowserRouter>
      <App />
    </BrowserRouter>,
  );
}

describe("M-Health home", () => {
  it("shows the welcome page and starter information", () => {
    renderApp();

    expect(
      screen.getByRole("heading", { name: "Welcome to M-Health" }),
    ).toBeInTheDocument();
    expect(screen.getByText(/This milestone establishes/)).toHaveTextContent(
      /does not collect or store patient information/,
    );
  });

  it("navigates to registration and clearly reports that submission is not connected", async () => {
    const user = userEvent.setup();
    renderApp();

    await user.click(screen.getByRole("link", { name: "Create an account" }));

    expect(
      screen.getByRole("heading", { name: "Create your account" }),
    ).toBeInTheDocument();
    expect(screen.getByLabelText("Confirm password")).toBeRequired();

    await user.type(screen.getByLabelText("Email address"), "person@example.com");
    await user.type(screen.getByLabelText("Password"), "password-value");
    await user.type(screen.getByLabelText("Confirm password"), "password-value");
    await user.click(screen.getByRole("button", { name: "Create account" }));

    expect(screen.getByRole("status")).toHaveTextContent(
      "Authentication is not connected yet. Your information was not submitted.",
    );
  });

  it("shows sign-in and prevents registration with mismatched passwords", async () => {
    const user = userEvent.setup();
    renderApp();

    await user.click(screen.getByRole("link", { name: "Sign in" }));

    expect(screen.getByRole("heading", { name: "Sign in" })).toBeInTheDocument();
    expect(screen.queryByLabelText("Confirm password")).toBeNull();
    expect(screen.getByLabelText("Password")).toHaveAttribute(
      "autocomplete",
      "current-password",
    );

    await user.click(screen.getByRole("link", { name: "Create an account" }));
    await user.type(screen.getByLabelText("Email address"), "person@example.com");
    await user.type(screen.getByLabelText("Password"), "password-value");
    await user.type(screen.getByLabelText("Confirm password"), "different-value");
    await user.click(screen.getByRole("button", { name: "Create account" }));

    expect(screen.getByRole("status")).toHaveTextContent(
      "The passwords do not match.",
    );
  });

  it("opens mobile navigation and closes it after selecting a link", async () => {
    const user = userEvent.setup();
    renderApp();

    await user.click(screen.getByRole("button", { name: "Open navigation" }));

    const mobileNavigation = screen.getByRole("navigation", {
      name: "Mobile navigation",
    });
    expect(mobileNavigation).toBeInTheDocument();
    expect(
      screen.getByRole("button", { name: "Close navigation" }),
    ).toHaveAttribute("aria-expanded", "true");

    await user.click(within(mobileNavigation).getByRole("link", { name: "Overview" }));

    expect(screen.queryByRole("button", { name: "Close navigation" })).toBeNull();
    expect(screen.getByRole("button", { name: "Open navigation" })).toHaveAttribute(
      "aria-expanded",
      "false",
    );
  });
});
