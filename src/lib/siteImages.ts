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
};
