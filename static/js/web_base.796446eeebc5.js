const navItems = document.querySelectorAll('.top-nav');
const active = document.querySelector('.nav-item .nav-link.active');
const collapse = document.querySelector('#navbarSupportedContent');
const toggler = document.querySelector('.navbar-toggler');

const toggleMobileNav = () => {
    if (!collapse || !toggler) return;
    const isOpen = collapse.classList.toggle('show');
    toggler.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
};

toggler?.addEventListener('click', toggleMobileNav);

const dropdownHandlers = new Map();
document.querySelectorAll('.dropdown-btn').forEach((button) => {
    const handler = () => {
        button.parentElement.nextElementSibling?.classList.toggle('show');
    };
    dropdownHandlers.set(button, handler);
    button.addEventListener('click', handler);
});

const navItemHandlers = new Map();
navItems.forEach((item) => {
    if (window.innerWidth >= 992) {
        const hoverHandler = () => {
            item.querySelector('.dropdown-menu')?.classList.add('show');
            item.querySelector('.nav-link')?.classList.add('hover');
            active?.classList.remove('active');
        };
        const outHandler = () => {
            item.querySelector('.dropdown-menu')?.classList.remove('show');
            item.querySelector('.nav-link')?.classList.remove('hover');
            active?.classList.add('active');
        };
        navItemHandlers.set(item, { hover: hoverHandler, out: outHandler });
        item.addEventListener('mouseover', hoverHandler);
        item.addEventListener('mouseout', outHandler);
    }
});

let lastScrollY = window.scrollY;
let ticking = false;

const updateScroll = () => {
    const img = document.querySelector('#logo');
    const nav = document.querySelector('.navbar');
    const compact = lastScrollY > 30;

    if (img && !img.classList.contains('scale-img') && compact) {
        img.classList.add('scale-img');
    } else if (img && img.classList.contains('scale-img') && !compact) {
        img.classList.remove('scale-img');
    }
    if (nav && !nav.classList.contains('scale-nav') && compact) {
        nav.classList.add('scale-nav');
    } else if (nav && nav.classList.contains('scale-nav') && !compact) {
        nav.classList.remove('scale-nav');
    }
    ticking = false;
};

const handleScroll = () => {
    lastScrollY = window.scrollY;
    if (!ticking) {
        window.requestAnimationFrame(updateScroll);
        ticking = true;
    }
};

const ensureDiscernibleLinkNames = () => {
    document.querySelectorAll('a').forEach((link) => {
        if (link.hasAttribute('aria-label') || link.getAttribute('aria-labelledby')) return;

        const text = (link.textContent || '').replace(/\s+/g, ' ').trim();
        const imgAlt = (link.querySelector('img[alt]')?.getAttribute('alt') || '').replace(/\s+/g, ' ').trim();
        const title = (link.getAttribute('title') || '').replace(/\s+/g, ' ').trim();
        const href = link.getAttribute('href') || '';

        const fallback = text || imgAlt || title || (href ? `Link to ${href}` : 'Link');
        if (fallback) link.setAttribute('aria-label', fallback);
    });
};

window.addEventListener('scroll', handleScroll, { passive: true });
ensureDiscernibleLinkNames();

const cleanupForCache = () => {
    // Close all dropdowns
    document.querySelectorAll('.dropdown-menu').forEach(menu => menu.classList.remove('show'));
    // Close navbar  
    const collapse = document.querySelector('#navbarSupportedContent');
    if (collapse) collapse.classList.remove('show');
    // Close modals
    document.querySelectorAll('.modal').forEach(modal => modal.classList.remove('show'));
    // Remove scroll listener
    window.removeEventListener('scroll', handleScroll);
    // Remove dropdown listeners
    dropdownHandlers.forEach((handler, button) => {
        button.removeEventListener('click', handler);
    });
    // Remove nav item listeners
    navItemHandlers.forEach(({ hover, out }, item) => {
        item.removeEventListener('mouseover', hover);
        item.removeEventListener('mouseout', out);
    });
    // Remove nav toggler
    toggler?.removeEventListener('click', toggleMobileNav);
};

// Always cleanup on navigation (NEVER use beforeunload - it blocks bfcache!)
document.addEventListener('pagehide', cleanupForCache);

document.addEventListener('pageshow', (e) => {
    if (e.persisted) {
        // Re-add scroll listener on restoration
        window.addEventListener('scroll', handleScroll, { passive: true });
        // Ensure links restored from bfcache keep discernible labels
        ensureDiscernibleLinkNames();
        // Re-add dropdown listeners on restoration
        dropdownHandlers.forEach((handler, button) => {
            button.addEventListener('click', handler);
        });
        // Re-add nav item listeners
        navItemHandlers.forEach(({ hover, out }, item) => {
            item.addEventListener('mouseover', hover);
            item.addEventListener('mouseout', out);
        });
        // Re-add nav toggler
        toggler?.addEventListener('click', toggleMobileNav);
    }
});
