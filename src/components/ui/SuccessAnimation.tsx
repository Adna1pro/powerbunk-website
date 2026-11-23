"use client";

import React from "react";

interface ParticleConfig {
  id: number;
  color: string;
  tx: string;
  ty: string;
  rot: string;
  size: number;
  shape: "circle" | "rect";
}

// Exactly 20 small particles using only PowerBunk brand palette: #FF7900, #8522E8, #EC3299
const PARTICLES: ParticleConfig[] = [
  { id: 1, color: "#FF7900", tx: "48px", ty: "-36px", rot: "45deg", size: 6, shape: "circle" },
  { id: 2, color: "#EC3299", tx: "62px", ty: "-12px", rot: "80deg", size: 5, shape: "rect" },
  { id: 3, color: "#8522E8", tx: "54px", ty: "28px", rot: "-30deg", size: 7, shape: "circle" },
  { id: 4, color: "#FF7900", tx: "32px", ty: "52px", rot: "60deg", size: 5, shape: "rect" },
  { id: 5, color: "#EC3299", tx: "-8px", ty: "64px", rot: "-45deg", size: 6, shape: "circle" },
  { id: 6, color: "#8522E8", tx: "-38px", ty: "48px", rot: "90deg", size: 5, shape: "rect" },
  { id: 7, color: "#FF7900", tx: "-58px", ty: "24px", rot: "-60deg", size: 6, shape: "circle" },
  { id: 8, color: "#EC3299", tx: "-64px", ty: "-16px", rot: "35deg", size: 5, shape: "rect" },
  { id: 9, color: "#8522E8", tx: "-44px", ty: "-48px", rot: "-75deg", size: 7, shape: "circle" },
  { id: 10, color: "#FF7900", tx: "-14px", ty: "-62px", rot: "50deg", size: 5, shape: "rect" },
  { id: 11, color: "#EC3299", tx: "22px", ty: "-58px", rot: "-40deg", size: 6, shape: "circle" },
  { id: 12, color: "#8522E8", tx: "72px", ty: "8px", rot: "110deg", size: 5, shape: "rect" },
  { id: 13, color: "#FF7900", tx: "52px", ty: "-52px", rot: "-20deg", size: 6, shape: "circle" },
  { id: 14, color: "#EC3299", tx: "-52px", ty: "-52px", rot: "65deg", size: 5, shape: "rect" },
  { id: 15, color: "#8522E8", tx: "-56px", ty: "38px", rot: "-50deg", size: 6, shape: "circle" },
  { id: 16, color: "#FF7900", tx: "14px", ty: "68px", rot: "30deg", size: 5, shape: "rect" },
  { id: 17, color: "#EC3299", tx: "-26px", ty: "60px", rot: "-85deg", size: 6, shape: "circle" },
  { id: 18, color: "#8522E8", tx: "60px", ty: "-32px", rot: "95deg", size: 5, shape: "rect" },
  { id: 19, color: "#FF7900", tx: "-68px", ty: "4px", rot: "-15deg", size: 6, shape: "circle" },
  { id: 20, color: "#EC3299", tx: "40px", ty: "44px", rot: "70deg", size: 5, shape: "rect" },
];

export interface SuccessAnimationProps {
  themeColor: "#FF7900" | "#8522E8";
  heading: string;
  message: string;
  onDone: () => void;
}

export const SuccessAnimation: React.FC<SuccessAnimationProps> = ({
  themeColor,
  heading,
  message,
  onDone,
}) => {
  return (
    <div className="text-center py-6 px-2 animate-in fade-in duration-300">
      {/* Stages 2 & 3: Animated SVG Checkmark + Confetti Burst */}
      <div className="relative w-24 h-24 mx-auto mb-6 flex items-center justify-center">
        {/* Soft background glow matching section theme */}
        <div
          className="absolute inset-1 rounded-full opacity-15"
          style={{ backgroundColor: themeColor }}
        />

        {/* Circular SVG + Animated Checkmark Outline */}
        <svg
          className="w-20 h-20 relative z-10"
          viewBox="0 0 72 72"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <circle
            cx="36"
            cy="36"
            r="32"
            stroke={themeColor}
            strokeWidth="4"
            strokeLinecap="round"
            className="animate-draw-circle"
          />
          <path
            d="M22 36.5L31.5 46L50 26.5"
            stroke={themeColor}
            strokeWidth="4.5"
            strokeLinecap="round"
            strokeLinejoin="round"
            className="animate-draw-check"
          />
        </svg>

        {/* Confetti Particles (Single-burst, 20 subtle particles) */}
        {PARTICLES.map((p) => (
          <span
            key={p.id}
            className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 pointer-events-none animate-confetti-particle"
            style={{
              width: `${p.size}px`,
              height: p.shape === "rect" ? `${p.size * 1.6}px` : `${p.size}px`,
              backgroundColor: p.color,
              borderRadius: p.shape === "circle" ? "9999px" : "2px",
              ["--tx" as string]: p.tx,
              ["--ty" as string]: p.ty,
              ["--rot" as string]: p.rot,
            }}
          />
        ))}
      </div>

      {/* Stage 4: Smooth Text Reveal */}
      <div className="space-y-3 animate-in fade-in slide-in-from-bottom-2 duration-500 fill-mode-both">
        <h3 className="text-2xl sm:text-3xl font-extrabold font-heading text-[#10143F] tracking-tight">
          {heading}
        </h3>
        <p className="text-base text-gray-600 leading-relaxed max-w-md mx-auto">
          {message}
        </p>
      </div>

      {/* Stage 5: Done Button */}
      <div className="pt-8 animate-in fade-in slide-in-from-bottom-2 duration-500 delay-150 fill-mode-both">
        <button
          type="button"
          onClick={onDone}
          style={{ backgroundColor: themeColor }}
          className="w-full py-3.5 px-6 rounded-full text-white font-semibold text-base transition-all duration-200 hover:opacity-95 active:scale-95 shadow-md shadow-black/10"
        >
          Done
        </button>
      </div>
    </div>
  );
};
