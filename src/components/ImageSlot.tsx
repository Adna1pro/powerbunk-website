"use client";

import React from "react";
import { SITE_IMAGES } from "@/config/siteImages";
import { useImageSlots } from "@/context/ImageContext";

interface ImageSlotProps {
  id: string;
  className?: string;
  objectFit?: "cover" | "contain";
  alt?: string;
  children?: React.ReactNode;
}

export const ImageSlot: React.FC<ImageSlotProps> = ({
  id,
  className = "",
  objectFit = "cover",
  alt,
  children,
}) => {
  const config = SITE_IMAGES[id];
  const { images } = useImageSlots();

  const src = images[id] || config?.defaultSrc || "";

  if (!src) {
    return null;
  }

  return (
    <div
      className={`relative overflow-hidden rounded-2xl ${config?.aspectClass || ""} ${className}`}
    >
      <img
        src={src}
        alt={alt || config?.name || "PowerBunk EV"}
        className={`w-full h-full ${
          objectFit === "contain" ? "object-contain" : "object-cover"
        } transition-transform duration-500`}
        loading="lazy"
      />
      {children}
    </div>
  );
};
