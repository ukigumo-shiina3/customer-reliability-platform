import type { CodegenConfig } from "@graphql-codegen/cli";

// bin/check generates into a temporary directory to compare with the committed files.
const output = process.env.CODEGEN_OUT ?? "src/gql/";

const config: CodegenConfig = {
  schema: "../api/schema.graphql",
  documents: ["src/**/*.{ts,tsx}", "!src/gql/**"],
  generates: {
    [output]: {
      preset: "client",
      presetConfig: { fragmentMasking: false },
      config: {
        documentMode: "string",
        useTypeImports: true,
        scalars: { ISO8601Date: "string", ISO8601DateTime: "string" },
      },
    },
  },
};

export default config;
