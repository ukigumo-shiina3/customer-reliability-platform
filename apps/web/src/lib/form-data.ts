/** The text of a form field, or an empty string if it is missing or a file. */
export function readField(form: FormData, name: string) {
  const value = form.get(name);
  return typeof value === "string" ? value : "";
}
