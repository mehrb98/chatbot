import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { Message } from "@/components/chat/Message";

describe("Message", () => {
  it("renders user message content", () => {
    render(<Message message={{ role: "user", content: "Hello world" }} />);
    expect(screen.getByText("Hello world")).toBeInTheDocument();
    expect(screen.getByText("You")).toBeInTheDocument();
  });

  it("shows streaming cursor for assistant", () => {
    render(<Message message={{ role: "assistant", content: "Hi", streaming: true }} />);
    expect(screen.getByText("▍")).toBeInTheDocument();
  });
});
