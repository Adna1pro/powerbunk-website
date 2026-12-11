const TEAM = [
  { name: "Adithiya Natarajan", role: "Strategy", photo: "adithiya" },
  { name: "Renitto James Aallen", role: "Team lead", photo: "renitto" },
  { name: "Theerthasri R", role: "Customer relations", photo: "theerthasri" },
  { name: "Deepavarshini A", role: "QA", photo: "deepavarshini" },
  { name: "Eniya R", role: "Market and revenue", photo: "eniya" },
];

export function Team() {
  return (
    <section id="team" className="relative overflow-hidden border-t border-line py-24 lg:py-36">
      <p
        aria-hidden
        className="pointer-events-none absolute -right-4 top-6 select-none whitespace-nowrap font-tamil text-[clamp(5rem,17vw,15rem)] font-extrabold leading-none text-mist"
      >
        நம்ம சென்னை
      </p>

      <div className="wrap relative">
        <h2 className="display h-display max-w-[11ch]">Namma Chennai pasanga.</h2>
        <p className="mt-6 max-w-[46ch] text-xl leading-snug text-graphite">
          PowerBunk is built by five co-founders, all college students from Chennai. We know these roads, and we&apos;re building the
          charging app Tamil Nadu deserves.
        </p>

        <ul className="mt-16 grid grid-cols-2 gap-x-5 gap-y-10 sm:grid-cols-3 lg:grid-cols-5">
          {TEAM.map((m) => (
            <li key={m.name}>
              <img
                src={`/team/${m.photo}.webp`}
                alt={m.name}
                width={189}
                height={238}
                loading="lazy"
                className="aspect-[189/238] w-full rounded-[20px] bg-mist object-cover"
              />
              <p className="mt-4 font-semibold leading-tight">{m.name}</p>
              <p className="mt-1 text-sm text-graphite">{m.role}</p>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
