export interface ImageSlotConfig {
  id: string;
  name: string;
  description: string;
  desktopRef: string;
  ratio: string;
  aspectClass: string;
  suggestedFileName: string;
  defaultSrc: string;
  section: string;
}

export const SITE_IMAGES: Record<string, ImageSlotConfig> = {
  LOGO: {
    id: "LOGO",
    name: "PowerBunk Official Logo",
    description: "Official PowerBunk brand mark and typography",
    desktopRef: "240 × 60",
    ratio: "4:1",
    aspectClass: "aspect-[4/1]",
    suggestedFileName: "pb-logo.png",
    defaultSrc: "/images/pb-logo.png",
    section: "Brand / Navigation",
  },
  "IMG-01": {
    id: "IMG-01",
    name: "Homepage Hero Background",
    description: "Dominant EV lifestyle shot for full-bleed homepage hero",
    desktopRef: "1920 × 900",
    ratio: "32:15",
    aspectClass: "aspect-[32/15]",
    suggestedFileName: "hero-ev.jpg",
    defaultSrc: "/images/hero-ev.jpg",
    section: "Hero",
  },
  "IMG-02": {
    id: "IMG-02",
    name: "Find a Charger Feature",
    description: "Driver discovering or approaching an EV charger",
    desktopRef: "760 × 520",
    ratio: "19:13",
    aspectClass: "aspect-[19/13]",
    suggestedFileName: "img-02-find-charger.jpg",
    defaultSrc: "/images/img-02-find-charger.jpg",
    section: "Features Overview",
  },
  "IMG-03": {
    id: "IMG-03",
    name: "Become a Host Feature",
    description: "Homeowner or business host sharing EV charging",
    desktopRef: "760 × 520",
    ratio: "19:13",
    aspectClass: "aspect-[19/13]",
    suggestedFileName: "img-03-become-host.jpg",
    defaultSrc: "/images/img-03-become-host.jpg",
    section: "Features Overview",
  },
  "IMG-05": {
    id: "IMG-05",
    name: "Charger Discovery Detail",
    description: "Atmospheric photograph of EV charging hub discovery",
    desktopRef: "1200 × 700",
    ratio: "12:7",
    aspectClass: "aspect-[12/7]",
    suggestedFileName: "find-charger-detail.jpg",
    defaultSrc: "/images/find-charger-detail.jpg",
    section: "Find Your Charge",
  },
  "IMG-06": {
    id: "IMG-06",
    name: "Mobile Map Screenshot",
    description: "App screenshot showing charger map discovery",
    desktopRef: "420 × 840",
    ratio: "1:2",
    aspectClass: "aspect-[1/2]",
    suggestedFileName: "driver-preview-1.png",
    defaultSrc: "/images/driver-preview-1.png",
    section: "Application Experience",
  },
  "IMG-07": {
    id: "IMG-07",
    name: "Mobile Filters Screenshot",
    description: "App screenshot showing search filters and preferences",
    desktopRef: "420 × 840",
    ratio: "1:2",
    aspectClass: "aspect-[1/2]",
    suggestedFileName: "app-filters.png",
    defaultSrc: "/images/app-filters.png",
    section: "Application Experience",
  },
  "IMG-08": {
    id: "IMG-08",
    name: "Mobile Charger Details Screenshot",
    description: "App screenshot showing host & charger details card",
    desktopRef: "420 × 840",
    ratio: "1:2",
    aspectClass: "aspect-[1/2]",
    suggestedFileName: "driver-preview-2.png",
    defaultSrc: "/images/driver-preview-2.png",
    section: "Application Experience",
  },
  "IMG-09": {
    id: "IMG-09",
    name: "Host Lifestyle Photograph",
    description: "Warm host welcoming an EV driver with home charging",
    desktopRef: "1200 × 700",
    ratio: "12:7",
    aspectClass: "aspect-[12/7]",
    suggestedFileName: "host-lifestyle.jpg",
    defaultSrc: "/images/host-lifestyle.jpg",
    section: "Hosting Community",
  },
  "IMG-10": {
    id: "IMG-10",
    name: "Socket or EV Charger Photograph",
    description: "Clean close-up of a high-power socket or AC wallbox",
    desktopRef: "760 × 520",
    ratio: "19:13",
    aspectClass: "aspect-[19/13]",
    suggestedFileName: "img-10-socket-charger.jpg",
    defaultSrc: "/images/img-10-socket-charger.jpg",
    section: "Hosting Community",
  },
};
