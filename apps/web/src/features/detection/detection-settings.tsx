import { Section } from "@/components/section";
import { getViewer } from "@/features/shell/viewer";
import { graphql } from "@/gql";
import { executeAsViewer } from "@/lib/session";
import { changeThresholds } from "./actions";
import { ThresholdsForm } from "./thresholds-form";

const DetectionQuery = graphql(`
  query Detection {
    detection {
      conditions {
        kind
        title
        condition
      }
      thresholds {
        key
        label
        unit
        value
        default
        min
        max
      }
    }
  }
`);

export async function DetectionSettings() {
  const [{ detection }, viewer] = await Promise.all([
    executeAsViewer(DetectionQuery, {}),
    getViewer(),
  ]);

  return (
    <div className="flex max-w-3xl flex-col gap-5">
      <Section
        title="いまの条件"
        note="利用データが届いていない顧客は、当てはまらないとはせず「判定不能」とします。"
      >
        <dl className="divide-y text-sm">
          {detection.conditions.map(({ kind, title, condition }) => (
            <div key={kind} className="py-3 first:pt-0 last:pb-0">
              <dt className="font-medium">{title}</dt>
              <dd className="mt-0.5 leading-6 text-muted-foreground">
                {condition}
              </dd>
            </div>
          ))}
        </dl>
      </Section>
      {viewer.canManageDetection ? (
        <Section title="基準の変更">
          <ThresholdsForm
            thresholds={detection.thresholds}
            action={changeThresholds}
          />
        </Section>
      ) : (
        <p className="text-sm text-muted-foreground">
          {viewer.member.role === "ADMIN"
            ? "公開デモでは、基準を変更できません。"
            : "基準を変更できるのは管理者です。"}
        </p>
      )}
    </div>
  );
}
