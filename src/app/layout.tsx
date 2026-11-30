import type { Metadata, Viewport } from "next";
import "./globals.css";
import { ImageProvider } from "@/context/ImageContext";

export const metadata: Metadata = {
  metadataBase: new URL(
    process.env.NEXT_PUBLIC_SITE_URL || "https://powerbunk.in"
  ),
  title: "PowerBunk | EV Charging Discovery & Charger Sharing",
  description:
    "Discover EV charging locations and explore charger-sharing opportunities with PowerBunk, starting in Tamil Nadu.",
  keywords: [
    "EV charging",
    "Tamil Nadu EV charging",
    "Host EV charger",
    "Electric vehicle charging station",
    "Home socket charging",
    "PowerBunk",
    "Clean mobility",
  ],
  icons: {
    icon: "/logo/pb-mark.png",
    shortcut: "/logo/pb-mark.png",
    apple: "/logo/pb-mark.png",
  },
  openGraph: {
    title: "PowerBunk | EV Charging Discovery & Charger Sharing",
    description:
      "Discover EV charging locations and explore charger-sharing opportunities with PowerBunk, starting in Tamil Nadu.",
    type: "website",
    locale: "en_IN",
    siteName: "PowerBunk",
    images: [
      {
        url: "/logo/pb-logo.png",
        width: 800,
        height: 800,
        alt: "PowerBunk Official Logo",
      },
    ],
  },
  twitter: {
    card: "summary_large_image",
    title: "PowerBunk | EV Charging Discovery & Charger Sharing",
    description:
      "Discover EV charging locations and explore charger-sharing opportunities with PowerBunk, starting in Tamil Nadu.",
    images: ["/logo/pb-logo.png"],
  },
};

export const viewport: Viewport = {
  width: "device-width",
  initialScale: 1,
  maximumScale: 5,
  userScalable: true,
  themeColor: "#FFFFFF",
  viewportFit: "cover",
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en" className="scroll-smooth">
      <body className="min-h-screen bg-white text-[#10143F] font-sans antialiased selection:bg-[#FF7900] selection:text-white">
        <ImageProvider>
          {children}
        </ImageProvider>
      </body>
    </html>
  );
}
