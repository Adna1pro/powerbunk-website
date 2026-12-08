import React from "react";

interface WaveDividerProps {
  flip?: boolean;
  className?: string;
}

export const WaveDivider: React.FC<WaveDividerProps> = ({
  flip = false,
  className = "",
}) => {
  return (
    <div
      className={`w-full overflow-hidden leading-none select-none pointer-events-none relative -mb-1 -mt-1 ${className}`}
      aria-hidden="true"
    >
      <svg
        viewBox="0 0 1440 90"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
        className={`w-full h-10 sm:h-12 lg:h-14 block ${flip ? "rotate-180" : ""}`}
        preserveAspectRatio="none"
      >
        <defs>
          <linearGradient id="pastelWaveGrad" x1="0%" y1="0%" x2="100%" y2="0%">
            <stop offset="0%" stopColor="#FF7900" stopOpacity="0.28" />
            <stop offset="30%" stopColor="#EC3299" stopOpacity="0.22" />
            <stop offset="65%" stopColor="#8522E8" stopOpacity="0.2" />
            <stop offset="100%" stopColor="#8522E8" stopOpacity="0.12" />
          </linearGradient>
          <linearGradient id="softWaveGrad" x1="0%" y1="0%" x2="100%" y2="0%">
            <stop offset="0%" stopColor="#FFF3E8" stopOpacity="0.9" />
            <stop offset="50%" stopColor="#FFF0F8" stopOpacity="0.85" />
            <stop offset="100%" stopColor="#F8F2FF" stopOpacity="0.9" />
          </linearGradient>
        </defs>
        {/* Ambient Gradient Wave Ribbon */}
        <path
          d="M0,35 C320,80 580,5 920,52 C1180,88 1360,20 1440,40 L1440,90 L0,90 Z"
          fill="url(#pastelWaveGrad)"
        />
        {/* Soft Foreground Curvature */}
        <path
          d="M0,50 C360,95 680,20 1020,65 C1240,92 1380,38 1440,55 L1440,90 L0,90 Z"
          fill="url(#softWaveGrad)"
        />
      </svg>
    </div>
  );
};
