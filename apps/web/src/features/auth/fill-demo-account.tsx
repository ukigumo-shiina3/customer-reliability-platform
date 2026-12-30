"use client";

import { Button } from "@/components/ui/button";
import { LOGIN_FORM_ID } from "./login-form";

type Props = { emailAddress: string; password: string };

/** Spares visitors of the public demo from copying the account by hand. */
export function FillDemoAccount({ emailAddress, password }: Props) {
  function fill() {
    const form = document.getElementById(LOGIN_FORM_ID);
    if (!(form instanceof HTMLFormElement)) return;
    for (const [name, value] of Object.entries({ emailAddress, password })) {
      const field = form.elements.namedItem(name);
      if (field instanceof HTMLInputElement) field.value = value;
    }
    form.querySelector<HTMLButtonElement>("button[type=submit]")?.focus();
  }

  return (
    <Button type="button" variant="outline" onClick={fill}>
      デモ用アカウントを入力する
    </Button>
  );
}
