import { fireEvent, render, screen } from "@testing-library/react";
import { expect, test, vi } from "vitest";
import type { MembersQuery } from "@/gql/graphql";
import { MemberTable } from "./member-table";

const members: MembersQuery["members"] = [
  {
    id: "1",
    name: "青木",
    emailAddress: "a@example.com",
    role: "ADMIN",
    active: true,
  },
  {
    id: "2",
    name: "上田",
    emailAddress: "u@example.com",
    role: "CS",
    active: true,
  },
];

test("shows roles as text to people who may not change them", () => {
  render(<MemberTable members={members} currentMemberId="2" />);

  expect(screen.queryByRole("combobox")).not.toBeInTheDocument();
  expect(screen.getByRole("row", { name: /上田/ })).toHaveTextContent("CS");
  expect(screen.getByRole("row", { name: /上田/ })).toHaveTextContent("自分");
});

test("sends the chosen role and shows why it was refused", async () => {
  const changeRole = vi.fn(async () => ({
    status: "error" as const,
    message: "管理者が1人もいなくなるため変更できません。",
  }));
  render(
    <MemberTable
      members={members}
      currentMemberId="1"
      changeRole={changeRole}
    />,
  );
  const button = screen.getByRole("button", { name: "青木さんの役割を変更" });
  expect(button).toBeDisabled();

  fireEvent.change(screen.getByLabelText("青木さんの役割"), {
    target: { value: "CS" },
  });
  fireEvent.click(button);

  expect(await screen.findByRole("alert")).toHaveTextContent("管理者が1人も");
  // React resets forms after an action, which would silently select another role.
  expect(screen.getByLabelText("青木さんの役割")).toHaveValue("CS");
  const [, form] = changeRole.mock.calls[0] as unknown as [unknown, FormData];
  expect(Object.fromEntries(form)).toEqual({ memberId: "1", role: "CS" });
});
