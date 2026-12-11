# PowerBunk website

The marketing site for PowerBunk, at powerbunk.in. Built with Next.js 14 and Tailwind CSS. Sign-ups are saved to Firebase Firestore.

## Run it on your computer

You need Node.js 18.17 or newer. Check with `node -v`.

```bash
npm install
cp .env.example .env.local   # then fill in the Firebase values
npm run dev                  # open http://localhost:3333
```

The site works without Firebase values, except that the sign-up forms show an error when submitted.

Other commands:

```bash
npm run build   # production build; run this before pushing
npm start       # serve the production build on port 3333
npm test        # form validation checks (needs Node 22.18+)
```

## Deploy

Vercel builds every push. A push to any branch gives a private preview link; a merge into `main` goes live.
Set the Firebase variables in Vercel for both **Production** and **Preview**.

## Where things live

| To change | Edit |
| --- | --- |
| Hero headline and buttons | `src/components/Hero.tsx` |
| Plug types row | `src/components/Plugs.tsx` |
| Driver features and app screenshots | `src/components/Drivers.tsx`, images in `public/app/` |
| Host steps and earnings estimator | `src/components/Hosts.tsx` |
| FAQ | `src/components/Faq.tsx` |
| Team names, roles and photos | `src/components/Team.tsx`, photos in `public/team/` |
| Footer and closing line | `src/components/Footer.tsx` |
| Sign-up forms | `src/components/RegisterDialog.tsx` (API in `src/app/api/register/route.ts`) |
| Privacy and Terms | `src/app/privacy/page.tsx`, `src/app/terms/page.tsx` |
| Colours, fonts | `tailwind.config.ts`, `src/app/globals.css`, `src/app/layout.tsx` |

Any link to `#early-access` or `#list-your-charger` opens the matching sign-up form, on any page.

App screenshots and team photos keep their colour; everything else is black and white, with green only for "free now". To swap a screenshot, replace the file in `public/app/` with a phone screenshot that has the status bar cropped off.
