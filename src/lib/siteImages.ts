export interface ImageSlotMeta {
  slot: string;
  name: string;
  section: string;
  targetPath: string;
  defaultSrc: string;
  alt: string;
  aspectRatio: string;
}

export const SITE_IMAGE_SLOTS: Record<string, ImageSlotMeta> = {
  hero: {
    slot: "IMAGE 01",
    name: "Hero EV Background",
    section: "Hero",
    targetPath: "/images/hero/hero-bg.jpg",
    defaultSrc: "/images/hero/hero-bg.jpg",
    alt: "PowerBunk EV Charging in Tamil Nadu",
    aspectRatio: "16/9",
  },
  featureCharger: {
    slot: "IMAGE 02",
    name: "Find a Charger Card",
    section: "Core Features",
    targetPath: "/images/features/find-charger.jpg",
    defaultSrc: "/images/features/find-charger.jpg",
    alt: "Driver discovering nearby EV charger",
    aspectRatio: "16/10",
  },
  featureHost: {
    slot: "IMAGE 03",
    name: "Become a Host Card",
    section: "Core Features",
    targetPath: "/images/features/host-feature.jpg",
    defaultSrc: "/images/features/host-feature.jpg",
    alt: "Host sharing home EV charger with earnings",
    aspectRatio: "16/10",
  },
  whyHome: {
    slot: "IMAGE 04",
    name: "Charge Beyond Stations",
    section: "Why PowerBunk?",
    targetPath: "/images/why-powerbunk/why-home.jpg",
    defaultSrc: "/images/why-powerbunk/why-home.jpg",
    alt: "Residential or business charging point",
    aspectRatio: "16/10",
  },
  whyTrip: {
    slot: "IMAGE 05",
    name: "Plan Your Journey",
    section: "Why PowerBunk?",
    targetPath: "/images/why-powerbunk/why-trip.jpg",
    defaultSrc: "/images/why-powerbunk/why-trip.jpg",
    alt: "EV road journey with charging stops",
    aspectRatio: "16/10",
  },
  whyFilters: {
    slot: "IMAGE 06",
    name: "Find the Right Charger",
    section: "Why PowerBunk?",
    targetPath: "/images/why-powerbunk/why-filters.jpg",
    defaultSrc: "/images/why-powerbunk/why-filters.jpg",
    alt: "PowerBunk charging filters preview",
    aspectRatio: "16/10",
  },
  whyApp: {
    slot: "IMAGE 07",
    name: "Everything in One Place",
    section: "Why PowerBunk?",
    targetPath: "/images/why-powerbunk/why-app.jpg",
    defaultSrc: "/images/why-powerbunk/why-app.jpg",
    alt: "PowerBunk charging discovery map",
    aspectRatio: "16/10",
  },
  chargerDiscovery: {
    slot: "IMAGE 08",
    name: "Dedicated Charger Discovery",
    section: "Find a Charger Page",
    targetPath: "/images/find-charger/charger-discovery.jpg",
    defaultSrc: "/images/find-charger/charger-discovery.jpg",
    alt: "Navigating to EV charger on urban road in Tamil Nadu",
    aspectRatio: "16/10",
  },
  hostingBanner: {
    slot: "IMAGE 09",
    name: "Become a Host Showcase",
    section: "Become a Host",
    targetPath: "/images/hosting/hosting-banner.jpg",
    defaultSrc: "/images/hosting/hosting-banner.jpg",
    alt: "Host sharing EV socket with illustrative earnings",
    aspectRatio: "16/10",
  },
  appFilters: {
    slot: "IMAGE 10",
    name: "App Screen - Filters",
    section: "Discover PowerBunk App",
    targetPath: "/images/app/app-filters.png",
    defaultSrc: "/images/app/app-filters.png",
    alt: "PowerBunk Mobile App Filters Screen",
    aspectRatio: "1/2",
  },
  appDiscovery: {
    slot: "IMAGE 11",
    name: "App Screen - Charger Discovery",
    section: "Discover PowerBunk App",
    targetPath: "/images/app/app-discovery.png",
    defaultSrc: "/images/app/app-discovery.png",
    alt: "PowerBunk Mobile App Charger Discovery Map Screen",
    aspectRatio: "1/2",
  },
  appNavigation: {
    slot: "IMAGE 12",
    name: "App Screen - Navigation & Details",
    section: "Discover PowerBunk App",
    targetPath: "/images/app/app-navigation.png",
    defaultSrc: "/images/app/app-navigation.png",
    alt: "PowerBunk Mobile App Station Details & Navigation Screen",
    aspectRatio: "1/2",
  },
};
