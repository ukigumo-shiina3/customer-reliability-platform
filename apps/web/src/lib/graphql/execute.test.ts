import { afterEach, expect, test, vi } from "vitest";
import { TypedDocumentString } from "@/gql/graphql";
import { execute, GraphQLRequestError } from "./execute";

vi.mock("server-only", () => ({}));

const document = new TypedDocumentString<
  { ok: boolean },
  Record<string, never>
>("{ ok }");

function respondWith(body: unknown, status = 200) {
  const fetchMock = vi.fn<typeof fetch>(async () =>
    Response.json(body, { status }),
  );
  vi.stubGlobal("fetch", fetchMock);
  return fetchMock;
}

afterEach(() => vi.unstubAllGlobals());

test("returns the data, sending the token only when there is one", async () => {
  const fetchMock = respondWith({ data: { ok: true } });

  await expect(execute(document, {}, "abc")).resolves.toEqual({ ok: true });
  await execute(document, {});

  const headers = fetchMock.mock.calls.map(
    ([, init]) => new Headers(init?.headers),
  );
  expect(headers[0].get("Authorization")).toBe("Bearer abc");
  expect(headers[1].has("Authorization")).toBe(false);
});

test("rejects partial data that comes with errors, keeping the code", async () => {
  respondWith({
    data: { ok: true },
    errors: [
      { message: "権限がありません", extensions: { code: "FORBIDDEN" } },
    ],
  });

  await expect(execute(document, {})).rejects.toMatchObject({
    message: "権限がありません",
    code: "FORBIDDEN",
  });
});

test("rejects an HTTP error without a code", async () => {
  respondWith({}, 500);
  await expect(execute(document, {})).rejects.toMatchObject({
    message: "API responded with 500",
    code: undefined,
  });
});

test("wraps a connection failure", async () => {
  vi.stubGlobal("fetch", vi.fn().mockRejectedValue(new TypeError("refused")));
  await expect(execute(document, {})).rejects.toBeInstanceOf(
    GraphQLRequestError,
  );
});
