import Link from "next/link";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import type { CustomersQuery } from "@/gql/graphql";
import { formatDate } from "@/lib/format";
import { DataStatusBadge } from "./data-status";

type Customer = CustomersQuery["customers"]["nodes"][number];

export function CustomerTable({ customers }: { customers: Customer[] }) {
  return (
    <div className="overflow-hidden rounded-xl border bg-card">
      <Table>
        <TableHeader>
          <TableRow>
            <TableHead scope="col">顧客</TableHead>
            <TableHead scope="col">支援が必要な理由</TableHead>
            <TableHead scope="col">最後のログイン</TableHead>
            <TableHead scope="col" className="text-right">
              28日間のログイン
            </TableHead>
            <TableHead scope="col" className="text-right">
              初期設定
            </TableHead>
            <TableHead scope="col" className="text-right">
              7日間のエラー
            </TableHead>
            <TableHead scope="col">利用データ</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {customers.map((customer) => (
            <CustomerRow key={customer.id} customer={customer} />
          ))}
        </TableBody>
      </Table>
    </div>
  );
}

function CustomerRow({ customer }: { customer: Customer }) {
  const known = customer.dataStatus === "FRESH";
  return (
    <TableRow>
      <th scope="row" className="min-w-40 p-2 text-left font-normal">
        <Link
          href={`/customers/${customer.id}`}
          className="font-medium text-primary underline-offset-4 hover:underline"
        >
          {customer.name}
        </Link>
        <span className="block text-muted-foreground">
          {[customer.externalId, customer.planLabel].filter(Boolean).join("・")}
        </span>
      </th>
      <TableCell className="min-w-44 whitespace-normal">
        {customer.issues.length > 0 ? (
          <ul className="flex flex-col gap-1">
            {customer.issues.map((issue) => (
              <li key={issue.id}>
                <Link
                  href={`/issues/${issue.id}`}
                  className="text-red-800 underline-offset-4 hover:underline"
                >
                  {issue.title}
                </Link>
              </li>
            ))}
          </ul>
        ) : (
          <span className="text-muted-foreground">
            {known ? "なし" : "判定不能"}
          </span>
        )}
      </TableCell>
      <TableCell>
        {customer.lastLoginOn ? formatDate(customer.lastLoginOn) : "記録なし"}
      </TableCell>
      <TableCell className="text-right tabular-nums">
        {known ? (
          <>
            {customer.loginCount}回
            <span className="block text-muted-foreground">
              その前は{customer.previousLoginCount}回
            </span>
          </>
        ) : (
          <Unknown />
        )}
      </TableCell>
      <TableCell className="text-right tabular-nums">
        {customer.onboardingDone} / {customer.onboardingTotal}
      </TableCell>
      <TableCell className="text-right tabular-nums">
        {known ? `${customer.errorCount}件` : <Unknown />}
      </TableCell>
      <TableCell>
        <DataStatusBadge status={customer.dataStatus} />
      </TableCell>
    </TableRow>
  );
}

function Unknown() {
  return <span className="text-muted-foreground">判定不能</span>;
}
