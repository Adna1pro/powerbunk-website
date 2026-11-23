"use client";

import React from "react";

interface SectionHeadingProps {
  label?: string;
  heading: React.ReactNode;
  supporting?: React.ReactNode;
  align?: "left" | "center";
  className?: string;
}

export const SectionHeading: React.FC<SectionHeadingProps> = ({
  label,
  heading,
  supporting,
  align = "center",
  className = "",
}) => {
  const alignment = align === "center" ? "text-center mx-auto" : "text-left";

  return (
    <div className={`max-w-3xl mb-12 sm:mb-16 ${alignment} ${className}`}>
      {label && (
        <span className="inline-block text-xs sm:text-[13px] font-bold tracking-widest uppercase px-4 py-1.5 rounded-full bg-[#FFF3E8] text-[#FF7900] border border-[#FFE0C2] mb-3.5">
          {label}
        </span>
      )}
      <h2 className="text-3xl sm:text-4xl lg:text-[48px] font-extrabold font-heading text-[#10143F] tracking-tight leading-[1.15] mb-4">
        {heading}
      </h2>
      {supporting && (
        <p className="text-lg sm:text-[21px] text-[#64748B] font-normal leading-relaxed font-sans">
          {supporting}
        </p>
      )}
    </div>
  );
};
