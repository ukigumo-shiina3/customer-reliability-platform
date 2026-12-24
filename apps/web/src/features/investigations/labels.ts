import type {
  InvestigationEntryKind,
  RecordableEntryKind,
} from "@/gql/graphql";

export const ENTRY_KINDS: Record<
  InvestigationEntryKind,
  { label: string; tone: string }
> = {
  FACT: {
    label: "事実",
    tone: "border-emerald-300 bg-emerald-50 text-emerald-800",
  },
  HYPOTHESIS: {
    label: "仮説（未確認）",
    tone: "border-amber-300 bg-amber-50 text-amber-900",
  },
  CHECK: {
    label: "確認したこと",
    tone: "border-blue-300 bg-blue-50 text-blue-800",
  },
  HANDOVER: { label: "引き継ぎ", tone: "border-slate-400 bg-slate-100" },
  CONCLUSION: { label: "結論", tone: "border-slate-400 bg-slate-100" },
  REOPENING: { label: "再開", tone: "border-slate-400 bg-slate-100" },
};

export const RECORDABLE_KINDS: Record<
  RecordableEntryKind,
  { label: string; hint: string }
> = {
  FACT: { label: "事実", hint: "記録やデータで確かめられたこと" },
  HYPOTHESIS: {
    label: "仮説",
    hint: "まだ確かめていない考え。何を見れば確かめられるかも書きます",
  },
  CHECK: { label: "確認したこと", hint: "何をどう調べ、どうだったか" },
};
