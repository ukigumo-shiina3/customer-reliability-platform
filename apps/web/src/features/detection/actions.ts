"use server";

import { refresh } from "next/cache";
import { graphql } from "@/gql";
import type { ChangeDetectionThresholdsMutationVariables } from "@/gql/graphql";
import { type ActionState, toErrorState } from "@/lib/action-state";
import { readField } from "@/lib/form-data";
import { executeAsViewer } from "@/lib/session";

const ChangeThresholdsMutation = graphql(`
  mutation ChangeDetectionThresholds(
    $noLoginDays: Int!
    $onboardingDays: Int!
    $usagePeriodDays: Int!
    $usageDropPercent: Int!
    $usageMinLogins: Int!
    $apiFailurePercent: Int!
    $apiMinFailures: Int!
    $repeatedInquiries: Int!
    $unresolvedDays: Int!
  ) {
    changeDetectionThresholds(
      noLoginDays: $noLoginDays
      onboardingDays: $onboardingDays
      usagePeriodDays: $usagePeriodDays
      usageDropPercent: $usageDropPercent
      usageMinLogins: $usageMinLogins
      apiFailurePercent: $apiFailurePercent
      apiMinFailures: $apiMinFailures
      repeatedInquiries: $repeatedInquiries
      unresolvedDays: $unresolvedDays
    ) {
      checkedAt
    }
  }
`);

/** The form's fields are named by the API's keys; the mutation's arguments are camelCase. */
const FIELDS: Record<keyof ChangeDetectionThresholdsMutationVariables, string> =
  {
    noLoginDays: "no_login_days",
    onboardingDays: "onboarding_days",
    usagePeriodDays: "usage_period_days",
    usageDropPercent: "usage_drop_percent",
    usageMinLogins: "usage_min_logins",
    apiFailurePercent: "api_failure_percent",
    apiMinFailures: "api_min_failures",
    repeatedInquiries: "repeated_inquiries",
    unresolvedDays: "unresolved_days",
  };

export async function changeThresholds(
  _previous: ActionState,
  form: FormData,
): Promise<ActionState> {
  const entries = Object.entries(FIELDS).map(([argument, field]) => {
    const text = readField(form, field);
    return [argument, text === "" ? NaN : Number(text)] as const;
  });
  if (entries.some(([, value]) => !Number.isInteger(value))) {
    return {
      status: "error",
      message: "すべての項目に整数を入力してください。",
    };
  }

  try {
    await executeAsViewer(
      ChangeThresholdsMutation,
      Object.fromEntries(entries) as ChangeDetectionThresholdsMutationVariables,
    );
  } catch (error) {
    return toErrorState(error);
  }
  refresh();
  return { status: "success" };
}
