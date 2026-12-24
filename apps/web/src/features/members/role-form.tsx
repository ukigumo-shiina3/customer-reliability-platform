"use client";

import { useState } from "react";
import type { MemberRole } from "@/gql/graphql";
import { type FormAction, useActionForm } from "@/lib/use-action-form";
import { ROLE_ORDER, ROLES } from "./roles";

type Props = {
  member: { id: string; name: string; role: MemberRole };
  action: FormAction;
};

export function RoleForm({ member, action }: Props) {
  const { state, pending, formProps } = useActionForm(action);
  const [role, setRole] = useState(member.role);

  return (
    <form {...formProps} className="flex flex-col gap-2">
      <input type="hidden" name="memberId" value={member.id} />
      <div className="flex items-center gap-2">
        <select
          name="role"
          aria-label={`${member.name}さんの役割`}
          value={role}
          onChange={(event) => setRole(event.target.value as MemberRole)}
          disabled={pending}
          className="h-9 rounded-lg border border-slate-300 bg-white px-2 text-base outline-none focus-visible:border-blue-600 focus-visible:ring-3 focus-visible:ring-blue-600/20 sm:text-sm"
        >
          {ROLE_ORDER.map((value) => (
            <option key={value} value={value}>
              {ROLES[value].label}
            </option>
          ))}
        </select>
        <button
          type="submit"
          disabled={pending || role === member.role}
          aria-label={`${member.name}さんの役割を変更`}
          className="h-9 shrink-0 rounded-lg border border-slate-300 bg-white px-3 text-sm outline-none hover:bg-slate-50 focus-visible:ring-3 focus-visible:ring-blue-600/40 disabled:opacity-50"
        >
          {pending ? "変更中…" : "変更"}
        </button>
      </div>
      {state.status === "error" && (
        <p role="alert" className="max-w-xs text-sm leading-6 text-red-700">
          {state.message}
        </p>
      )}
    </form>
  );
}
