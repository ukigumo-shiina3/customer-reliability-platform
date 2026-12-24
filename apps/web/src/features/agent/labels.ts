import type { AgentAction } from "@/gql/graphql";

export const ACTIONS: Record<AgentAction, string> = {
  ANSWER: "見つけた根拠で答えられそうです",
  ASK: "相手に、もう少し聞く必要があります",
  HAND_OVER: "担当者による対応が必要です",
};

export const SHORT_ACTIONS: Record<AgentAction, string> = {
  ANSWER: "答える",
  ASK: "聞き返す",
  HAND_OVER: "担当者へ",
};

/** "mock" is not a model, and must not look like one. */
export function modelName(model: string) {
  return model === "mock" ? "モック（AIではありません）" : model;
}
