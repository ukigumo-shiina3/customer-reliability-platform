"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useRef } from "react";

const ITEMS = [
  { href: "/", label: "ホーム" },
  { href: "/customers", label: "顧客" },
  { href: "/issues", label: "課題" },
  { href: "/inquiries", label: "問い合わせ" },
  { href: "/investigations", label: "調査" },
  { href: "/articles", label: "ナレッジ" },
  { href: "/errors", label: "エラー" },
  { href: "/improvements", label: "改善" },
  { href: "/ai", label: "AIの評価" },
  { href: "/search", label: "検索" },
  { href: "/settings/detection", label: "課題の条件" },
  { href: "/settings/members", label: "メンバー" },
];

export function Navigation() {
  const pathname = usePathname();
  const nav = useRef<HTMLElement>(null);

  // On a phone the menu scrolls sideways, and the current item can be out of sight.
  useEffect(() => {
    const menu = nav.current;
    const current = menu?.querySelector<HTMLElement>("[aria-current=page]");
    if (!menu || !current) return;
    const offset =
      current.getBoundingClientRect().left - menu.getBoundingClientRect().left;
    menu.scrollLeft += offset - (menu.clientWidth - current.offsetWidth) / 2;
  }, [pathname]);

  return (
    <nav
      ref={nav}
      aria-label="メインメニュー"
      className="flex gap-1 overflow-x-auto max-md:-mx-1 max-md:p-1 md:flex-col"
    >
      {ITEMS.map(({ href, label }) => (
        <Link
          key={href}
          href={href}
          aria-current={isCurrent(pathname, href) ? "page" : undefined}
          className="shrink-0 rounded-lg px-3 py-2 text-sm text-slate-700 outline-none hover:bg-slate-100 focus-visible:ring-3 focus-visible:ring-blue-600/40 aria-[current=page]:bg-blue-50 aria-[current=page]:font-medium aria-[current=page]:text-blue-800"
        >
          {label}
        </Link>
      ))}
    </nav>
  );
}

function isCurrent(pathname: string, href: string) {
  return pathname === href || (href !== "/" && pathname.startsWith(`${href}/`));
}
