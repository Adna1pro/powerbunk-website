"use client";

import React from "react";
import { ArrowRight } from "lucide-react";

interface HeroProps {
  onExploreFeatures: () => void;
}

export const Hero: React.FC<HeroProps> = ({ onExploreFeatures }) => {
  return (
    <section
      id="home"
      className="relative min-h-[92vh] lg:min-h-screen w-full flex items-center justify-start overflow-hidden pt-28 pb-20"
      style={{
        backgroundImage: `url(/images/hero-ev.jpg)`,
        backgroundSize: "cover",
        backgroundPosition: "center right",
        backgroundRepeat: "no-repeat",
      }}
    >
      {/* Refined gradient overlay: dark navy on the left for maximum contrast and readability, softening toward the vehicle & charger on the right */}
      <div className="absolute inset-0 bg-gradient-to-r from-[#0B1F44]/95 via-[#0B1F44]/80 to-[#0B1F44]/35 sm:from-[#0B1F44]/95 sm:via-[#0B1F44]/75 sm:to-black/30 pointer-events-none" />

      {/* Hero Content Container */}
      <div className="relative z-10 max-w-7xl mx-auto px-6 sm:px-8 lg:px-12 w-full">
        <div className="max-w-3xl text-left animate-in fade-in slide-in-from-left-6 duration-700 fill-mode-forwards">
          {/* Status Badge */}
          <div className="inline-flex items-center gap-2.5 px-4 py-2 rounded-full bg-white/10 backdrop-blur-md border border-white/20 text-sm font-semibold text-white mb-6">
            <span className="w-2.5 h-2.5 rounded-full bg-[#10B981] animate-pulse" />
            <span>Android App Coming Soon · Launching in Tamil Nadu</span>
          </div>

          {/* SINGLE HERO HEADLINE SENTENCE — No separate subtitle */}
          <h1 className="text-[clamp(30px,4.2vw,56px)] font-extrabold font-heading text-white tracking-tight leading-[1.2] mb-8 sm:mb-10 text-balance drop-shadow-sm">
            Your next charge is{" "}
            <span className="text-[#0066FF]">closer than you think</span>, and your
            home charger could{" "}
            <span className="text-[#0066FF]">earn for you</span> while you relax.
          </h1>

          {/* ONE Primary Button: Explore Features → */}
          <div>
            <button
              onClick={onExploreFeatures}
              className="inline-flex items-center justify-center gap-3 px-8 sm:px-9 py-4 sm:py-4.5 rounded-full bg-[#0066FF] text-white text-base sm:text-lg font-semibold hover:bg-blue-600 active:scale-95 transition-all shadow-xl shadow-blue-600/30 group"
            >
              <span>Explore Features</span>
              <ArrowRight className="w-5 h-5 transition-transform group-hover:translate-x-1" />
            </button>
          </div>
        </div>
      </div>
    </section>
  );
};
