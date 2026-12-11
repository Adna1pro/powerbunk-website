export function Footer() {
  return (
    <footer className="bg-ink text-paper">
      <div className="wrap py-24 lg:py-36">
        <p className="display text-[clamp(3rem,9vw,8.5rem)]">
          Vaanga,
          <br />
          charge pannalam.
        </p>
        <div className="mt-10 flex flex-wrap items-center gap-x-6 gap-y-4">
          <a href="#early-access" className="btn bg-paper text-ink hover:bg-mist">
            Get early access
          </a>
          <p className="text-ash">Come, let&apos;s charge. Be first in line when we launch.</p>
        </div>
      </div>

      <div className="border-t border-coal">
        <div className="wrap flex flex-col gap-6 py-10 text-sm text-ash md:flex-row md:items-center md:justify-between">
          <img src="/logo/wordmark-white.png" alt="PowerBunk" width={68} height={30} className="h-[30px] w-auto self-start md:self-auto" />
          <ul className="flex flex-wrap gap-x-6 gap-y-2">
            <li>
              <a href="mailto:powerbunk.connect@gmail.com" className="hover:text-paper">
                powerbunk.connect@gmail.com
              </a>
            </li>
            <li>
              <a href="/privacy" className="hover:text-paper">
                Privacy
              </a>
            </li>
            <li>
              <a href="/terms" className="hover:text-paper">
                Terms
              </a>
            </li>
          </ul>
          <p>© 2026 PowerBunk. Made in Chennai.</p>
        </div>
      </div>
    </footer>
  );
}
