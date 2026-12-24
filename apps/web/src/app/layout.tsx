import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: {
    default: "Customer Reliability Platform",
    template: "%s | Customer Reliability Platform",
  },
  description:
    "顧客のつまずきを根拠つきで見つけ、調査から再発防止までをつなぐCREの作業台",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="ja" className="h-full antialiased">
      <body className="min-h-full font-sans">{children}</body>
    </html>
  );
}
