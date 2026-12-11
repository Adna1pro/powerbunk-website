import { Hero } from "@/components/Hero";
import { Ticker } from "@/components/Ticker";
import { OneApp } from "@/components/OneApp";
import { Drivers } from "@/components/Drivers";
import { Hosts } from "@/components/Hosts";
import { Faq } from "@/components/Faq";
import { Team } from "@/components/Team";

export default function HomePage() {
  return (
    <main>
      <Hero />
      <Ticker />
      <OneApp />
      <Drivers />
      <Hosts />
      <Faq />
      <Team />
    </main>
  );
}
