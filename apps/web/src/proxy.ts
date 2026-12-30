import { type NextRequest, NextResponse } from "next/server";
import { SESSION_COOKIE } from "@/lib/session-cookie";

// The login page, the videos and the guide, the check whether the API is awake, and the requesters' pages need
// no session.
// Only saves a visitor without a cookie from seeing the page skeleton first.
// Whether the session is valid is always decided by the API.
export function proxy(request: NextRequest) {
  if (request.cookies.has(SESSION_COOKIE)) return NextResponse.next();
  return NextResponse.redirect(new URL("/login", request.url));
}

export const config = {
  matcher: [
    "/((?!login|api/ready|r/|(?:tour|guide)(?:/|$)|_next/|favicon.ico).*)",
  ],
};
