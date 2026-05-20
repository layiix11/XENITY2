/**
 * XENITY2 Clan Website
 * Personalizza CONFIG con i tuoi link e dati reali.
 */
const CONFIG = {
  discordInvite: "https://discord.gg/TUO-INVITO",
  twitch: "#",
  youtube: "#",
  social: "#",
};

// Header scroll effect
const header = document.getElementById("header");
window.addEventListener("scroll", () => {
  header.classList.toggle("header--scrolled", window.scrollY > 40);
});

// Mobile navigation
const navToggle = document.getElementById("navToggle");
const navLinks = document.getElementById("navLinks");

navToggle.addEventListener("click", () => {
  const open = navToggle.getAttribute("aria-expanded") === "true";
  navToggle.setAttribute("aria-expanded", String(!open));
  navLinks.classList.toggle("nav__links--open");
});

navLinks.querySelectorAll("a").forEach((link) => {
  link.addEventListener("click", () => {
    navToggle.setAttribute("aria-expanded", "false");
    navLinks.classList.remove("nav__links--open");
  });
});

// Animated counters
function animateCounter(el, target, duration = 1500) {
  const start = performance.now();
  const update = (now) => {
    const progress = Math.min((now - start) / duration, 1);
    const eased = 1 - Math.pow(1 - progress, 3);
    el.textContent = Math.floor(eased * target);
    if (progress < 1) requestAnimationFrame(update);
    else el.textContent = target;
  };
  requestAnimationFrame(update);
}

const statObserver = new IntersectionObserver(
  (entries) => {
    entries.forEach((entry) => {
      if (!entry.isIntersecting) return;
      const el = entry.target;
      const target = parseInt(el.dataset.count, 10);
      animateCounter(el, target);
      statObserver.unobserve(el);
    });
  },
  { threshold: 0.5 }
);

document.querySelectorAll(".stat__value[data-count]").forEach((el) => {
  statObserver.observe(el);
});

// Scroll reveal
const revealObserver = new IntersectionObserver(
  (entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        entry.target.classList.add("reveal--visible");
        revealObserver.unobserve(entry.target);
      }
    });
  },
  { threshold: 0.1, rootMargin: "0px 0px -40px 0px" }
);

document
  .querySelectorAll(
    ".section__header, .about__grid, .member-card, .event-card, .join__box, .contact-card"
  )
  .forEach((el) => {
    el.classList.add("reveal");
    revealObserver.observe(el);
  });

// Discord link
const discordLink = document.getElementById("discordLink");
if (discordLink) discordLink.href = CONFIG.discordInvite;

// Join form
const joinForm = document.getElementById("joinForm");
const toast = document.getElementById("toast");

function showToast(message) {
  toast.textContent = message;
  toast.classList.add("toast--visible");
  setTimeout(() => toast.classList.remove("toast--visible"), 4000);
}

joinForm.addEventListener("submit", (e) => {
  e.preventDefault();
  const data = new FormData(joinForm);
  const nickname = data.get("nickname");
  const age = data.get("age");
  const message = data.get("message");

  const text = `Candidatura XENITY2%0A%0ANick: ${encodeURIComponent(nickname)}%0AEtà: ${age}%0A%0A${encodeURIComponent(message)}`;

  if (CONFIG.discordInvite && !CONFIG.discordInvite.includes("TUO-INVITO")) {
    window.open(CONFIG.discordInvite, "_blank");
    showToast("Apertura Discord — invia la candidatura nel canale reclutamento!");
  } else {
    showToast(`Candidatura di ${nickname} registrata! Collega il link Discord in script.js.`);
  }

  joinForm.reset();
});

// Footer year
document.getElementById("year").textContent = new Date().getFullYear();
