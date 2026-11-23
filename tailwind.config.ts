import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./src/pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/components/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/app/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        pb: {
          orange: "#FF7900",
          purple: "#8522E8",
          pink: "#EC3299",
          navy: "#10143F",
          lavender: "#F8F2FF",
          peach: "#FFF3E8",
          slate: "#64748B",
        },
      },
      fontFamily: {
        sans: ["Inter", "-apple-system", "BlinkMacSystemFont", "Segoe UI", "Roboto", "sans-serif"],
        heading: ["Inter", "-apple-system", "BlinkMacSystemFont", "Segoe UI", "Roboto", "sans-serif"],
      },
      backgroundImage: {
        "gradient-orange-pink": "linear-gradient(135deg, #FF7900, #EC3299)",
        "gradient-purple-pink": "linear-gradient(135deg, #8522E8, #EC3299)",
        "gradient-light-bg": "linear-gradient(135deg, #FFF3E8, #F8F2FF)",
      },
      boxShadow: {
        "orange-glow": "0 10px 25px -5px rgba(255, 121, 0, 0.3)",
        "purple-glow": "0 10px 25px -5px rgba(133, 34, 232, 0.3)",
      },
    },
  },
  plugins: [],
};

export default config;
