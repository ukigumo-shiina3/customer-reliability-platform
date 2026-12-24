import { logout } from "@/features/auth/actions";
import { ROLES } from "@/features/members/roles";
import { GraphQLRequestError } from "@/lib/graphql/execute";
import { getViewer } from "./viewer";

export async function Account() {
  const viewer = await loadViewer();

  return (
    <div className="flex items-center justify-between gap-3 text-sm md:flex-col md:items-stretch">
      <div className="min-w-0">
        {viewer ? (
          <>
            <p className="truncate text-slate-600">{viewer.organizationName}</p>
            <p className="truncate font-medium">
              {viewer.member.name}
              <span className="ml-2 font-normal text-slate-600">
                {ROLES[viewer.member.role].label}
              </span>
            </p>
          </>
        ) : (
          <p className="text-slate-600">利用者の情報を確認できません</p>
        )}
      </div>
      <form action={logout} className="shrink-0">
        <button
          type="submit"
          className="h-9 rounded-lg border border-slate-300 bg-white px-3 text-sm outline-none hover:bg-slate-50 focus-visible:ring-3 focus-visible:ring-blue-600/40 md:w-full"
        >
          ログアウト
        </button>
      </form>
    </div>
  );
}

// The layout is outside error.tsx, so a failure here would replace the whole screen.
async function loadViewer() {
  try {
    return await getViewer();
  } catch (error) {
    if (!(error instanceof GraphQLRequestError)) throw error;
    console.error("could not load the viewer:", error.message);
    return null;
  }
}
