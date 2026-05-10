// Shared UI primitives for Sharpening Sherpa screens — Tailwind edition.
// Loaded after React/Babel and after design/tailwind.config.js so the named
// tokens (bg-app, text-ink-2, shadow-good-halo, …) are available.
// Exports go on window so each screen's Babel script can use them.

// ── Iconography ─────────────────────────────────────────────────────────
// Stroke-based, 24×24 viewBox, default 1.6 stroke. Cool & precise.
const Icon = ({ children, size = 22, className = "", sw = 1.6 }) => (
  <svg
    width={size} height={size} viewBox="0 0 24 24"
    fill="none" stroke="currentColor"
    strokeWidth={sw} strokeLinecap="round" strokeLinejoin="round"
    className={className}
  >{children}</svg>
);

const IconBluetooth = (p) => (<Icon {...p}><path d="M7 7l10 10-5 4V3l5 4L7 17" /></Icon>);
const IconBattery   = (p) => (<Icon {...p}>
  <rect x="2.5" y="8" width="16" height="8" rx="2" />
  <rect x="4.5" y="10" width="11" height="4" rx="0.5" fill="currentColor" stroke="none" />
  <path d="M20.5 11v2" />
</Icon>);
const IconPlus     = (p) => (<Icon {...p}><path d="M12 5v14M5 12h14" /></Icon>);
const IconChevR    = (p) => (<Icon {...p}><path d="M9 6l6 6-6 6" /></Icon>);
const IconChevL    = (p) => (<Icon {...p}><path d="M15 6l-6 6 6 6" /></Icon>);
const IconSearch   = (p) => (<Icon {...p}><circle cx="11" cy="11" r="6.5" /><path d="M16 16l4 4" /></Icon>);
const IconHome     = (p) => (<Icon {...p}><path d="M4 11l8-7 8 7v9a1 1 0 01-1 1h-4v-7h-6v7H5a1 1 0 01-1-1z" /></Icon>);
const IconKnife    = (p) => (<Icon {...p}>
  <path d="M3 17l11-11 5 1 1 5L9 23l-3-3z" />
  <path d="M6 20l-3 1 1-3" />
</Icon>);
const IconClock    = (p) => (<Icon {...p}><circle cx="12" cy="12" r="8.5" /><path d="M12 7v5l3 2" /></Icon>);
const IconGear     = (p) => (<Icon {...p}>
  <circle cx="12" cy="12" r="3" />
  <path d="M12 2v3M12 19v3M2 12h3M19 12h3M4.6 4.6l2.1 2.1M17.3 17.3l2.1 2.1M4.6 19.4l2.1-2.1M17.3 6.7l2.1-2.1" />
</Icon>);
const IconMore = (p) => (<Icon {...p}>
  <circle cx="6" cy="12" r="1.4" fill="currentColor" stroke="none" />
  <circle cx="12" cy="12" r="1.4" fill="currentColor" stroke="none" />
  <circle cx="18" cy="12" r="1.4" fill="currentColor" stroke="none" />
</Icon>);
const IconPlay  = (p) => (<Icon {...p}><path d="M7 4l13 8-13 8z" fill="currentColor" stroke="none" /></Icon>);
const IconPause = (p) => (<Icon {...p}>
  <rect x="6"  y="5" width="4" height="14" rx="0.6" fill="currentColor" stroke="none" />
  <rect x="14" y="5" width="4" height="14" rx="0.6" fill="currentColor" stroke="none" />
</Icon>);
const IconStop = (p) => (<Icon {...p}><rect x="6" y="6" width="12" height="12" rx="1.4" fill="currentColor" stroke="none" /></Icon>);
const IconCheck   = (p) => (<Icon {...p}><path d="M4 12l5 5L20 6" /></Icon>);
const IconArrowDR = (p) => (<Icon {...p}><path d="M5 5l14 14M9 19h10V9" /></Icon>);

// ── Knife photo placeholder ────────────────────────────────────────────
// Diagonal-stripe panel with a quiet monospace label. Uses the
// `bg-stripes` background-image token + `shadow-photo-edge` inset border.
function KnifePhoto({ label = "PHOTO", height = 120, radius = "rounded-lg-2", tone = "default" }) {
  const bg = tone === "muted" ? "bg-canvas" : "bg-surface-sunk";
  return (
    <div
      className={`relative overflow-hidden bg-stripes shadow-photo-edge ${bg} ${radius}`}
      style={{ height }}
    >
      <div className="absolute left-2.5 bottom-2 font-mono text-meta uppercase text-ink-42 tracking-wider">
        {label}
      </div>
    </div>
  );
}

// ── Status pill ────────────────────────────────────────────────────────
function StatusPill({ children, tone = "neutral", className = "" }) {
  const palettes = {
    neutral: "bg-ink-05 text-ink-2",
    good:    "bg-good-tint text-good",
    steel:   "bg-steel-tint text-steel-deep",
    brass:   "bg-brass-tint text-brass",
  };
  return (
    <span className={`inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full
                       text-caption font-medium tracking-wide ${palettes[tone]} ${className}`}>
      {children}
    </span>
  );
}

// ── Tab bar (bottom nav) ───────────────────────────────────────────────
// Translucent parchment with a backdrop-blur. Active tab uses steel-deep.
function TabBar({ active = "home" }) {
  const items = [
    { id: "home",     label: "Home",     icon: IconHome,  href: "03-home.html"     },
    { id: "knives",   label: "Knives",   icon: IconKnife, href: "04-knives.html"   },
    { id: "history",  label: "History",  icon: IconClock, href: "11-history.html"  },
    { id: "settings", label: "Settings", icon: IconGear,  href: "12-settings.html" },
  ];
  return (
    <div className="absolute inset-x-0 bottom-0 z-10 flex justify-around
                    pt-2.5 pb-7 bg-app-glass border-t border-hairline
                    backdrop-blur-tab backdrop-saturate-150">
      {items.map(it => {
        const I = it.icon, on = it.id === active;
        return (
          <a key={it.id} href={it.href}
             className={`flex flex-col items-center gap-0.5 no-underline
                         ${on ? "text-steel-deep" : "text-ink-soft"}`}>
            <I size={22} sw={on ? 1.9 : 1.6} />
            <span className={`text-meta-lg tracking-wide ${on ? "font-semibold" : "font-medium"}`}>
              {it.label}
            </span>
          </a>
        );
      })}
    </div>
  );
}

Object.assign(window, {
  Icon,
  IconBluetooth, IconBattery, IconPlus, IconChevR, IconChevL, IconSearch,
  IconHome, IconKnife, IconClock, IconGear, IconMore,
  IconPlay, IconPause, IconStop, IconCheck, IconArrowDR,
  KnifePhoto, StatusPill, TabBar,
});
