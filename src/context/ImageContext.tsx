"use client";

import React, { createContext, useContext, useState, useEffect } from "react";
import { SITE_IMAGES, ImageSlotConfig } from "@/config/siteImages";

interface ImageContextType {
  images: Record<string, string>;
  setSlotImage: (slotId: string, url: string) => void;
  clearSlotImage: (slotId: string) => void;
  resetAllImages: () => void;
  notice: string | null;
  clearNotice: () => void;
}

const ImageContext = createContext<ImageContextType | undefined>(undefined);

const STORAGE_KEY = "powerbunk_slot_images_v1";

export const ImageProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [images, setImages] = useState<Record<string, string>>({});
  const [notice, setNotice] = useState<string | null>(null);

  // Initialize from defaults and localStorage
  useEffect(() => {
    const initial: Record<string, string> = {};
    Object.values(SITE_IMAGES).forEach((slot) => {
      if (slot.defaultSrc) {
        initial[slot.id] = slot.defaultSrc;
      }
    });

    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (saved) {
        const parsed = JSON.parse(saved);
        setImages({ ...initial, ...parsed });
        return;
      }
    } catch (e) {
      console.warn("Could not load stored slot images", e);
    }
    setImages(initial);
  }, []);

  const setSlotImage = (slotId: string, url: string) => {
    setImages((prev) => {
      const updated = { ...prev, [slotId]: url };
      try {
        localStorage.setItem(STORAGE_KEY, JSON.stringify(updated));
      } catch (e) {
        console.warn("Storage quota exceeded", e);
      }
      return updated;
    });

    const slotConfig = SITE_IMAGES[slotId];
    if (slotConfig) {
      setNotice(
        `Preview updated for [${slotId}]. For permanent deployment, save this file to public/images/${slotConfig.suggestedFileName}`
      );
    }
  };

  const clearSlotImage = (slotId: string) => {
    setImages((prev) => {
      const updated = { ...prev };
      // If there's an original default, keep it or clear it
      delete updated[slotId];
      try {
        localStorage.setItem(STORAGE_KEY, JSON.stringify(updated));
      } catch (e) {}
      return updated;
    });
    setNotice(`Image cleared for [${slotId}]`);
  };

  const resetAllImages = () => {
    const defaults: Record<string, string> = {};
    Object.values(SITE_IMAGES).forEach((slot) => {
      if (slot.defaultSrc) defaults[slot.id] = slot.defaultSrc;
    });
    setImages(defaults);
    try {
      localStorage.removeItem(STORAGE_KEY);
    } catch (e) {}
    setNotice("All image slots have been reset to default state.");
  };

  const clearNotice = () => setNotice(null);

  return (
    <ImageContext.Provider
      value={{
        images,
        setSlotImage,
        clearSlotImage,
        resetAllImages,
        notice,
        clearNotice,
      }}
    >
      {children}
    </ImageContext.Provider>
  );
};

export const useImageSlots = () => {
  const context = useContext(ImageContext);
  if (!context) {
    throw new Error("useImageSlots must be used within an ImageProvider");
  }
  return context;
};

