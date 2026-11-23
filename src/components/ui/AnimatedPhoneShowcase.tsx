"use client";

import React, { useState, useEffect, useRef } from "react";
import { ChevronLeft, ChevronRight } from "lucide-react";
import { ImagePlaceholder } from "@/components/ui/ImagePlaceholder";

interface AnimatedPhoneShowcaseProps {
  onSelectPhone?: (index: number) => void;
}

export const AnimatedPhoneShowcase: React.FC<AnimatedPhoneShowcaseProps> = () => {
  // 0: Filters (Image 10), 1: Discovery (Image 11), 2: Navigation (Image 12)
  const [activeIndex, setActiveIndex] = useState(1);
  const [isPaused, setIsPaused] = useState(false);
  const [isVisible, setIsVisible] = useState(true);
  const touchStartX = useRef<number | null>(null);
  const containerRef = useRef<HTMLDivElement>(null);

  const phones = [
    { slotKey: "appFilters" as const, title: "Search & Filters" },
    { slotKey: "appDiscovery" as const, title: "Charger Discovery" },
    { slotKey: "appNavigation" as const, title: "Station & Route Navigation" },
  ];

  // Visibility and reduced-motion checks for power optimization
  useEffect(() => {
    if (typeof window !== "undefined") {
      const media = window.matchMedia("(prefers-reduced-motion: reduce)");
      if (media.matches) {
        setIsPaused(true);
      }
    }

    const observer = new IntersectionObserver(
      ([entry]) => {
        setIsVisible(entry.isIntersecting);
      },
      { threshold: 0.2 }
    );

    if (containerRef.current) {
      observer.observe(containerRef.current);
    }

    return () => observer.disconnect();
  }, []);

  // Automatic rotation every 3.8 seconds when visible and not paused
  useEffect(() => {
    if (isPaused || !isVisible) return;

    const interval = setInterval(() => {
      setActiveIndex((prev) => (prev + 1) % phones.length);
    }, 3800);

    return () => clearInterval(interval);
  }, [isPaused, isVisible, phones.length]);

  const handlePrev = () => {
    setActiveIndex((prev) => (prev - 1 + phones.length) % phones.length);
  };

  const handleNext = () => {
    setActiveIndex((prev) => (prev + 1) % phones.length);
  };

  const handleTouchStart = (e: React.TouchEvent) => {
    touchStartX.current = e.touches[0].clientX;
  };

  const handleTouchEnd = (e: React.TouchEvent) => {
    if (touchStartX.current === null) return;
    const touchEndX = e.changedTouches[0].clientX;
    const diff = touchStartX.current - touchEndX;
    if (diff > 50) {
      handleNext();
    } else if (diff < -50) {
      handlePrev();
    }
    touchStartX.current = null;
  };

  // Compute 3D arrangement based on activeIndex
  const getStyleForPhone = (index: number) => {
    const diff = (index - activeIndex + phones.length) % phones.length;

    if (diff === 0) {
      // Centre, frontmost, largest
      return "z-30 scale-[0.98] sm:scale-105 translate-x-0 rotate-0 shadow-[0_25px_60px_rgba(16,20,63,0.25)] opacity-100";
    }
    if (diff === 1 || (phones.length === 3 && diff === 1)) {
      // Right phone
      return "z-10 scale-[0.82] sm:scale-90 translate-x-14 sm:translate-x-28 md:translate-x-32 rotate-6 opacity-75 hover:opacity-100 shadow-xl";
    }
    // Left phone (diff === 2)
    return "z-10 scale-[0.82] sm:scale-90 -translate-x-14 sm:-translate-x-28 md:-translate-x-32 -rotate-6 opacity-75 hover:opacity-100 shadow-xl";
  };

  return (
    <div
      ref={containerRef}
      className="relative w-full h-[520px] sm:h-[620px] flex flex-col items-center justify-center select-none overflow-hidden"
      onMouseEnter={() => setIsPaused(true)}
      onMouseLeave={() => setIsPaused(false)}
      onTouchStart={handleTouchStart}
      onTouchEnd={handleTouchEnd}
    >
      {/* Soft ambient glow */}
      <div className="absolute w-80 h-80 rounded-full bg-[#FFF3E8]/80 blur-3xl pointer-events-none" />

      {/* Three Animated Phones Container */}
      <div className="relative w-full h-full flex items-center justify-center">
        {phones.map((phone, idx) => (
          <div
            key={idx}
            onClick={() => setActiveIndex(idx)}
            className={`absolute w-[205px] sm:w-[250px] md:w-[270px] aspect-[1/2] transition-all duration-700 ease-out cursor-pointer ${getStyleForPhone(
              idx
            )}`}
          >
            <div className="relative w-full h-full bg-[#10143F] p-2 sm:p-2.5 rounded-[40px] border-2 border-gray-700/80 overflow-hidden shadow-2xl">
              {/* Dynamic Island / Speaker */}
              <div className="absolute top-3 left-1/2 -translate-x-1/2 w-20 h-3.5 bg-black rounded-full z-20" />
              <div className="w-full h-full rounded-[32px] overflow-hidden bg-white">
                <ImagePlaceholder
                  slotKey={phone.slotKey}
                  className="w-full h-full object-cover"
                />
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Navigation Controls: Arrows & Indicators */}
      <div className="absolute bottom-2 flex items-center gap-4 z-40 bg-white/90 backdrop-blur-md px-4 py-2 rounded-full border border-gray-200/80 shadow-md">
        <button
          onClick={handlePrev}
          className="w-8 h-8 rounded-full bg-gray-100 hover:bg-[#FF7900] hover:text-white flex items-center justify-center text-gray-700 transition"
          aria-label="Previous phone"
        >
          <ChevronLeft className="w-4 h-4" />
        </button>

        {/* Pagination Dots */}
        <div className="flex items-center gap-1.5">
          {phones.map((_, i) => (
            <button
              key={i}
              onClick={() => setActiveIndex(i)}
              className={`h-2 rounded-full transition-all duration-300 ${
                activeIndex === i ? "w-6 bg-[#FF7900]" : "w-2 bg-gray-300 hover:bg-gray-400"
              }`}
              aria-label={`Go to slide ${i + 1}`}
            />
          ))}
        </div>

        <button
          onClick={handleNext}
          className="w-8 h-8 rounded-full bg-gray-100 hover:bg-[#FF7900] hover:text-white flex items-center justify-center text-gray-700 transition"
          aria-label="Next phone"
        >
          <ChevronRight className="w-4 h-4" />
        </button>
      </div>
    </div>
  );
};
