import "./globals.css";

export const metadata = {
  title: "JamKu",
  description: "Personal hour tracker with Supabase multi-user database",
  manifest: "/manifest.json",
};

export default function RootLayout({ children }) {
  return (
    <html lang="id">
      <body>{children}</body>
    </html>
  );
}
