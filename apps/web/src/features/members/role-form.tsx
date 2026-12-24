"use client";

import { useState } from "react";
import { Button } from "@/components/ui/button";
import {
  NativeSelect,
  NativeSelectOption,
} from "@/components/ui/native-select";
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
        <NativeSelect
          name="role"
          aria-label={`${member.name}さんの役割`}
          value={role}
          onChange={(event) => setRole(event.target.value as MemberRole)}
          disabled={pending}
        >
          {ROLE_ORDER.map((value) => (
            <NativeSelectOption key={value} value={value}>
              {ROLES[value].label}
            </NativeSelectOption>
          ))}
        </NativeSelect>
        <Button
          type="submit"
          disabled={pending || role === member.role}
          aria-label={`${member.name}さんの役割を変更`}
          variant="outline"
        >
          {pending ? "変更中…" : "変更"}
        </Button>
      </div>
      {state.status === "error" && (
        <p role="alert" className="max-w-xs text-sm leading-6 text-red-700">
          {state.message}
        </p>
      )}
    </form>
  );
}
