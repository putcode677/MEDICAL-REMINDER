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
