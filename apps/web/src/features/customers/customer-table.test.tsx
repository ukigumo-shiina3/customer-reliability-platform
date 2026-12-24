import { render, screen } from "@testing-library/react";
import { expect, test } from "vitest";
import type { CustomersQuery } from "@/gql/graphql";
import { CustomerTable } from "./customer-table";

const customer: CustomersQuery["customers"]["nodes"][number] = {
  id: "1",
  name: "架空商店",
  externalId: "c-1",
  planLabel: null,
  dataStatus: "FRESH",
  lastLoginOn: "2026-01-02",
  loginCount: 0,
  previousLoginCount: 12,
  errorCount: 0,
  onboardingDone: 2,
  onboardingTotal: 5,
  issues: [],
};

test("shows zero as a fact when the data is current", () => {
  render(<CustomerTable customers={[customer]} />);

  const row = screen.getByRole("row", { name: /架空商店/ });
  expect(row).toHaveTextContent("0回");
  expect(row).toHaveTextContent("0件");
  expect(row).not.toHaveTextContent("判定不能");
});

test("does not claim zero when the data has stopped arriving", () => {
  render(
    <CustomerTable customers={[{ ...customer, dataStatus: "STOPPED" }]} />,
  );

  const row = screen.getByRole("row", { name: /架空商店/ });
  expect(row).not.toHaveTextContent("0回");
  expect(row).not.toHaveTextContent("0件");
  expect(row).toHaveTextContent("判定不能");
  expect(row).toHaveTextContent("2026/1/2");
});
