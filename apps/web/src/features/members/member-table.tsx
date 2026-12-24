import type { MembersQuery } from "@/gql/graphql";
import type { FormAction } from "@/lib/use-action-form";
import { AccessForm } from "./access-form";
import { RoleForm } from "./role-form";
import { ROLE_ORDER, ROLES } from "./roles";

type Props = {
  members: MembersQuery["members"];
  currentMemberId: string;
  /** Given only to people who may change roles. The API checks again. */
  changeRole?: FormAction;
  changeAccess?: FormAction;
};

export function MemberTable({
  members,
  currentMemberId,
  changeRole,
  changeAccess,
}: Props) {
  return (
    <div className="flex flex-col gap-8">
      <div className="overflow-x-auto rounded-xl border border-slate-200 bg-white">
        <table className="w-full text-left text-sm">
          <thead className="border-b border-slate-200 text-slate-600">
            <tr>
              <th scope="col" className="px-4 py-3 font-medium">
                名前
              </th>
              <th scope="col" className="px-4 py-3 font-medium">
                役割
              </th>
              <th scope="col" className="px-4 py-3 font-medium">
                利用
              </th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {members.map((member) => (
              <tr key={member.id}>
                <th scope="row" className="px-4 py-3 font-normal">
                  <span className="font-medium">{member.name}</span>
                  {member.id === currentMemberId && (
                    <span className="ml-2 text-slate-600">（自分）</span>
                  )}
                  <span className="block break-all text-slate-600">
                    {member.emailAddress}
                  </span>
                </th>
                <td className="px-4 py-3">
                  {changeRole ? (
                    <RoleForm
                      // Starts over from the saved role after a change.
                      key={member.role}
                      member={member}
                      action={changeRole}
                    />
                  ) : (
                    ROLES[member.role].label
                  )}
                </td>
                <td className="px-4 py-3">
                  {!member.active && <p className="mb-2">停止中</p>}
                  {member.active && !changeAccess && "利用中"}
                  {changeAccess && member.id !== currentMemberId && (
                    <AccessForm member={member} action={changeAccess} />
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      <section aria-labelledby="roles-heading">
        <h2 id="roles-heading" className="font-semibold">
          役割でできること
        </h2>
        <dl className="mt-3 grid gap-x-4 gap-y-2 text-sm leading-6 sm:grid-cols-[auto_1fr]">
          {ROLE_ORDER.map((role) => (
            <div key={role} className="sm:contents">
              <dt className="font-medium">{ROLES[role].label}</dt>
              <dd className="text-slate-700">{ROLES[role].description}</dd>
            </div>
          ))}
        </dl>
      </section>
    </div>
  );
}
