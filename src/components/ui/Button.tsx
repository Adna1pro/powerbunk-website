"use client";

import React from "react";

interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: "orange" | "purple" | "outline" | "white" | "ghost";
  size?: "sm" | "md" | "lg";
  children: React.ReactNode;
}

export const Button: React.FC<ButtonProps> = ({
  variant = "orange",
  size = "md",
  className = "",
  children,
  ...props
}) => {
  const base =
    "inline-flex items-center justify-center font-semibold rounded-full transition-all duration-200 active:scale-95 disabled:opacity-50 disabled:pointer-events-none select-none";

  const sizeClasses = {
    sm: "px-4 py-2 text-sm",
    md: "px-6 py-3 text-base",
    lg: "px-8 py-4 text-base sm:text-lg",
  };

  const variantClasses = {
    orange:
      "bg-[#FF7900] text-white hover:bg-[#E56D00] shadow-md shadow-[#FF7900]/25 hover:shadow-lg hover:shadow-[#FF7900]/30",
    purple:
      "bg-[#8522E8] text-white hover:bg-[#741BD0] shadow-md shadow-[#8522E8]/25 hover:shadow-lg hover:shadow-[#8522E8]/30",
    outline:
      "bg-transparent text-[#10143F] border-2 border-gray-200 hover:border-[#FF7900] hover:text-[#FF7900]",
    white:
      "bg-white text-[#10143F] hover:bg-gray-50 shadow-md",
    ghost:
      "bg-transparent text-gray-700 hover:text-[#10143F] hover:bg-gray-100",
  };

  return (
    <button
      className={`${base} ${sizeClasses[size]} ${variantClasses[variant]} ${className}`}
      {...props}
    >
      {children}
    </button>
  );
};
