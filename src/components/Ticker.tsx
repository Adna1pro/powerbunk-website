const LINES = [
  "Low battery? Say less.",
  "Free charger, two streets away.",
  "Range anxiety? Cancelled.",
  "Your charger's side hustle.",
  "No more “all in use”.",
  "Made in namma Chennai.",
];

const Bolt = () => (
  <svg viewBox="0 0 24 24" className="mx-6 size-5 shrink-0 sm:mx-8" fill="currentColor" aria-hidden>
    <path d="M13.5 2 4 13.5h6.5L9.5 22 20 9.5h-6.6L13.5 2Z" />
  </svg>
);

/** Slow scrolling band of one-liners. Pauses on hover; static when reduced motion is on. */
export function Ticker() {
  return (
    <div className="overflow-hidden bg-ink py-5 text-paper">
      <div className="ticker flex w-max">
        {[0, 1].map((copy) => (
          <ul key={copy} className="flex shrink-0 items-center" aria-hidden={copy === 1}>
            {LINES.map((line) => (
              <li key={line} className="flex items-center text-[clamp(1.1rem,2vw,1.6rem)] font-extrabold tracking-tight wide">
                {line}
                <Bolt />
              </li>
            ))}
          </ul>
        ))}
      </div>
    </div>
  );
}
