import { Phone, type Shot } from "./Phone";
import { Watermark } from "./Watermark";

const STEPS: (Shot & { title: string; body: string })[] = [
  {
    title: "Search any place.",
    body: "Type an area, a landmark or a charger's name. See free ports, speed, plug and distance at a glance.",
    src: "/app/search.webp",
    alt: "Search for Adyar showing chargers near Adyar with their speed, plug and distance",
    fit: "contain",
  },
  {
    title: "Sort by what matters now.",
    body: "Nearest, fastest, cheapest or most free. Show only DC fast chargers that are open now, in two taps.",
    src: "/app/filters.webp",
    alt: "Filters sheet with sort options, plug types and charger speed",
  },
  {
    title: "Set your EV once.",
    body: "Car, bike, scooter, auto or bus. Add your vehicle and the map only shows chargers that fit it.",
    src: "/app/vehicles.webp",
    alt: "Profile screen with My vehicles, charging requests, green impact and host dashboard",
  },
];

/** Three app screens: side by side on laptops, a swipeable row on phones and tablets. */
export function Drivers() {
  return (
    <section id="find-a-charger" className="relative overflow-x-clip py-20 lg:py-32">
      <Watermark className="display -right-6 top-6 text-[clamp(5rem,15vw,13.5rem)] text-mist line-through decoration-[0.07em]">
        range anxiety
      </Watermark>
      <div className="wrap relative">
        <h2 className="display h-display max-w-[13ch]">Charging, minus the guesswork.</h2>

        <ul className="-mx-5 mt-14 flex snap-x snap-mandatory scroll-px-5 gap-6 overflow-x-auto px-5 pb-2 [scrollbar-width:none] sm:-mx-10 sm:scroll-px-10 sm:px-10 lg:mx-0 lg:mt-20 lg:grid lg:grid-cols-3 lg:gap-12 lg:overflow-visible lg:px-0 [&::-webkit-scrollbar]:hidden">
          {STEPS.map((s) => (
            <li key={s.src} className="w-[74vw] max-w-[320px] shrink-0 snap-start lg:w-auto lg:max-w-none">
              <div className="w-[88%] max-w-[270px]">
                <Phone shots={[s]} />
              </div>
              <h3 className="mt-9 text-[clamp(1.4rem,2vw,1.75rem)] font-extrabold leading-tight tracking-tight wide">{s.title}</h3>
              <p className="mt-3 max-w-[34ch] text-graphite">{s.body}</p>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
