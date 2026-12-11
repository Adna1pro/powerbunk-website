import type { Metadata, Viewport } from "next";
import { Archivo, Anek_Tamil } from "next/font/google";
import { Navbar } from "@/components/Navbar";
import { Footer } from "@/components/Footer";
import { RegisterDialog } from "@/components/RegisterDialog";
import "./globals.css";

const archivo = Archivo({
  subsets: ["latin"],
  axes: ["wdth"],
  variable: "--font-archivo",
  display: "swap",
});

const tamil = Anek_Tamil({
  subsets: ["tamil"],
  weight: ["800"],
  variable: "--font-tamil",
  display: "swap",
});

// Share images need an absolute URL. On Vercel, fall back to the project's own production address.
const siteUrl =
  process.env.NEXT_PUBLIC_SITE_URL ||
  (process.env.VERCEL_PROJECT_PRODUCTION_URL ? `https://${process.env.VERCEL_PROJECT_PRODUCTION_URL}` : "https://powerbunk.in");

const title = "PowerBunk: 10,000+ EV chargers in one app";
const description =
  "PowerBunk is India's EV charging aggregator: 10,000+ chargers on one map, verified in two steps. Find one that's free and fits your EV, or host your charger and earn. Made in Chennai.";

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl),
  title,
  description,
  keywords: [
    "EV charging app",
    "EV charger near me",
    "EV charging Chennai",
    "Tamil Nadu EV charging",
    "share EV charger",
    "host EV charger",
    "PowerBunk",
  ],
  icons: {
    icon: [
      { url: "/logo/icon-64.png", sizes: "64x64" },
      { url: "/logo/icon-512.png", sizes: "512x512" },
    ],
    apple: "/logo/apple-icon.png",
  },
  openGraph: {
    title,
    description,
    type: "website",
    locale: "en_IN",
    siteName: "PowerBunk",
    images: [{ url: "/og.png", width: 1200, height: 630, alt: "PowerBunk: 10,000+ chargers. One app." }],
  },
  twitter: {
    card: "summary_large_image",
    title,
    description,
    images: ["/og.png"],
  },
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  themeColor: "#FFFFFF",
  viewportFit: "cover",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en-IN" className={`${archivo.variable} ${tamil.variable}`}>
      <body>
        <Navbar />
        {children}
        <Footer />
        <RegisterDialog />
      </body>
    </html>
  );
}
