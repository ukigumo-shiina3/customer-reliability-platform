import {
  NativeSelect,
  NativeSelectOption,
} from "@/components/ui/native-select";

type Props = {
  label: string;
  name: string;
  options: Record<string, string>;
  defaultValue?: string;
  /** The choice for "none", with an empty value. */
  emptyLabel?: string;
};

export function SelectField({
  label,
  name,
  options,
  defaultValue = "",
  emptyLabel,
}: Props) {
  return (
    <label className="flex flex-col gap-1.5 text-sm font-medium">
      {label}
      <NativeSelect
        // An uncontrolled field shows a new value only when it starts over.
        key={defaultValue}
        name={name}
        defaultValue={defaultValue}
        className="bg-card"
      >
        {emptyLabel !== undefined && (
          <NativeSelectOption value="">{emptyLabel}</NativeSelectOption>
        )}
        {Object.entries(options).map(([value, text]) => (
          <NativeSelectOption key={value} value={value}>
            {text}
          </NativeSelectOption>
        ))}
      </NativeSelect>
    </label>
  );
}
