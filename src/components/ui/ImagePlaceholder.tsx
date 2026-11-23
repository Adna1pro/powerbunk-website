"use client";

import React, { useState } from "react";
import Image from "next/image";
import { SITE_IMAGE_SLOTS } from "@/lib/siteImages";

interface ImagePlaceholderProps {
  slotKey: keyof typeof SITE_IMAGE_SLOTS;
  className?: string;
  priority?: boolean;
  fill?: boolean;
  altOverride?: string;
}

export const ImagePlaceholder: React.FC<ImagePlaceholderProps> = ({
  slotKey,
  className = "",
  priority = false,
  fill = true,
  altOverride,
}) => {
  const meta = SITE_IMAGE_SLOTS[slotKey];
  const [imgSrc, setImgSrc] = useState(meta ? meta.targetPath : "/images/hero/hero-bg.jpg");
  const [hasError, setHasError] = useState(false);

  if (!meta) {
    return (
      <div className={`w-full h-full bg-gradient-light-bg flex items-center justify-center text-xs text-pb-slate ${className}`}>
        Image slot missing
      </div>
    );
  }

  const handleImageError = () => {
    if (!hasError && meta.defaultSrc && meta.defaultSrc !== imgSrc) {
      setImgSrc(meta.defaultSrc);
      setHasError(true);
    }
  };

  return (
    <div className={`relative overflow-hidden ${className}`}>
      <img
        src={imgSrc}
        alt={altOverride || meta.alt}
        className="w-full h-full object-cover transition-transform duration-500 hover:scale-[1.02]"
        onError={handleImageError}
        loading={priority ? "eager" : "lazy"}
      />
    </div>
  );
};
