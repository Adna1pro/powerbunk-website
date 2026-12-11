import type { Config } from "tailwindcss";

const config: Config = {
  content: ["./src/**/*.{ts,tsx}"],
  theme: {
    extend: {
      colors: {
        ink: "#000000",
        paper: "#FFFFFF",
        graphite: "#525252",
        ash: "#B3B3B3",
        mist: "#F3F3F3",
        line: "#E3E3E3",
        coal: "#262626",
        // The one accent: "free now" status, as in the app.
        go: "#16A34A",
      },
      fontFamily: {
        sans: ["var(--font-archivo)", "system-ui", "sans-serif"],
        tamil: ["var(--font-tamil)", "var(--font-archivo)", "sans-serif"],
      },
    },
  },
  plugins: [],
};

export default config;
