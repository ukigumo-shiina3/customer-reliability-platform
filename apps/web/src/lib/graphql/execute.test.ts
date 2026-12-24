import { afterEach, expect, test, vi } from "vitest";
import { TypedDocumentString } from "@/gql/graphql";
import { execute, GraphQLRequestError } from "./execute";

vi.mock("server-only", () => ({}));

const document = new TypedDocumentString<
  { ok: boolean },
  Record<string, never>
>("{ ok }");

function respondWith(body: unknown, status = 200) {
  vi.stubGlobal(
    "fetch",
    vi.fn(async () => Response.json(body, { status })),
  );
}

afterEach(() => vi.unstubAllGlobals());

test("returns the data", async () => {
  respondWith({ data: { ok: true } });
  await expect(execute(document)).resolves.toEqual({ ok: true });
});

test("rejects partial data that comes with errors", async () => {
  respondWith({ data: { ok: true }, errors: [{ message: "broken field" }] });
  await expect(execute(document)).rejects.toThrow("broken field");
});

test("rejects an HTTP error", async () => {
  respondWith({}, 500);
  await expect(execute(document)).rejects.toThrow("API responded with 500");
});

test("wraps a connection failure", async () => {
  vi.stubGlobal("fetch", vi.fn().mockRejectedValue(new TypeError("refused")));
  await expect(execute(document)).rejects.toBeInstanceOf(GraphQLRequestError);
});
