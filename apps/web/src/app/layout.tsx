import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: {
    default: "Customer Reliability Platform",
    template: "%s | Customer Reliability Platform",
  },
  description:
    "困っている顧客に早く気づき、原因の調査から再発防止までを1か所で進められる、CRE向けの業務支援ツール",
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="ja" className="h-full antialiased">
      <body className="min-h-full font-sans">{children}</body>
    </html>
  );
}
