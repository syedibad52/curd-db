/* ============================================================
   app.js — Library Management System Dashboard
   ============================================================ */

// ── Navbar scroll effect ─────────────────────────────────────
window.addEventListener('scroll', () => {
  const navbar = document.getElementById('navbar');
  if (window.scrollY > 40) {
    navbar.classList.add('scrolled');
  } else {
    navbar.classList.remove('scrolled');
  }
});

// ── Active nav link on scroll ─────────────────────────────────
const sections = document.querySelectorAll('section[id], header[id]');
const navLinks  = document.querySelectorAll('.nav-link');

const observer = new IntersectionObserver((entries) => {
  entries.forEach(entry => {
    if (entry.isIntersecting) {
      navLinks.forEach(link => {
        link.classList.remove('active');
        if (link.dataset.section === entry.target.id) {
          link.classList.add('active');
        }
      });
    }
  });
}, { threshold: 0.35, rootMargin: '-60px 0px -40% 0px' });

sections.forEach(s => observer.observe(s));

// ── CRUD Tab Switcher ─────────────────────────────────────────
function switchTab(name) {
  // Deactivate all tabs and panels
  document.querySelectorAll('.crud-tab').forEach(t => t.classList.remove('active'));
  document.querySelectorAll('.crud-panel').forEach(p => p.classList.remove('active'));

  // Activate selected
  document.getElementById('tab-' + name).classList.add('active');
  document.getElementById('panel-' + name).classList.add('active');

  // Close any open SQL blocks
  document.querySelectorAll('.sql-block').forEach(b => {
    b.classList.remove('open');
    const btn = b.previousElementSibling?.querySelector('.show-sql-btn');
    if (btn) btn.textContent = 'Show SQL';
  });
}

// ── Toggle SQL blocks ─────────────────────────────────────────
function toggleSQL(btn) {
  // Find the next .sql-block sibling (after the .crud-item)
  const crudItem = btn.closest('.crud-item');
  const sqlBlock  = crudItem.nextElementSibling;

  if (!sqlBlock || !sqlBlock.classList.contains('sql-block')) return;

  const isOpen = sqlBlock.classList.toggle('open');
  btn.textContent = isOpen ? 'Hide SQL' : 'Show SQL';

  // Smooth scroll to keep it visible
  if (isOpen) {
    setTimeout(() => {
      sqlBlock.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    }, 50);
  }
}

// ── Smooth scroll for nav links ───────────────────────────────
document.querySelectorAll('.nav-link, .btn-primary, .btn-secondary').forEach(link => {
  link.addEventListener('click', (e) => {
    const href = link.getAttribute('href');
    if (href && href.startsWith('#')) {
      e.preventDefault();
      const target = document.querySelector(href);
      if (target) {
        target.scrollIntoView({ behavior: 'smooth', block: 'start' });
      }
    }
  });
});

// ── Schema card entry animation ───────────────────────────────
const schemaCards = document.querySelectorAll('.schema-card, .norm-card, .adv-card');
const cardObserver = new IntersectionObserver((entries) => {
  entries.forEach((entry, i) => {
    if (entry.isIntersecting) {
      entry.target.style.opacity = '0';
      entry.target.style.transform = 'translateY(24px)';
      setTimeout(() => {
        entry.target.style.transition = 'opacity 0.5s ease, transform 0.5s ease';
        entry.target.style.opacity   = '1';
        entry.target.style.transform = 'translateY(0)';
      }, i * 60);
      cardObserver.unobserve(entry.target);
    }
  });
}, { threshold: 0.1 });

schemaCards.forEach(card => {
  card.style.opacity = '0';
  cardObserver.observe(card);
});

// ── Stat counter animation ────────────────────────────────────
function animateCounter(el, target, suffix = '') {
  let start = 0;
  const duration = 1200;
  const step = Math.ceil(target / (duration / 16));
  const timer = setInterval(() => {
    start += step;
    if (start >= target) {
      start = target;
      clearInterval(timer);
    }
    el.textContent = start + suffix;
  }, 16);
}

const statObserver = new IntersectionObserver((entries) => {
  entries.forEach(entry => {
    if (entry.isIntersecting) {
      const nums = entry.target.querySelectorAll('.stat-num');
      nums.forEach(el => {
        const raw = el.textContent.trim();
        if (raw === '3NF') return; // skip non-numeric
        const num = parseInt(raw.replace(/\D/g, ''), 10);
        const suffix = raw.replace(/\d/g, '');
        animateCounter(el, num, suffix);
      });
      statObserver.unobserve(entry.target);
    }
  });
}, { threshold: 0.5 });

const heroStats = document.querySelector('.hero-stats');
if (heroStats) statObserver.observe(heroStats);

// ── ER Entity hover highlight ─────────────────────────────────
document.querySelectorAll('.er-entity').forEach(entity => {
  entity.style.cursor = 'pointer';
  entity.addEventListener('mouseenter', () => {
    entity.querySelectorAll('rect:first-child').forEach(rect => {
      rect.style.filter = 'brightness(1.2)';
    });
  });
  entity.addEventListener('mouseleave', () => {
    entity.querySelectorAll('rect:first-child').forEach(rect => {
      rect.style.filter = '';
    });
  });
});

// ── Console welcome ───────────────────────────────────────────
console.log('%c📚 LibraryDB — DBMS Project', 'font-size:18px;font-weight:bold;color:#818cf8;');
console.log('%cNormalized Library Management System (3NF)', 'color:#a5b4fc;');
console.log('%cTables: books, members, loans, fines, reservations, authors, publishers, categories, staff, book_authors', 'color:#6b7280;');
