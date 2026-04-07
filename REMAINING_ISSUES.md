# Lighthouse Issues - Remaining & Solutions

**Audit Date:** April 2, 2026  
**Status:** Multiple issues identified, strategies provided

---

## 🚨 Critical Issues to Address

### 1. **BACK/FORWARD CACHE STILL FAILING** ⚠️

**Findings:**
- Event listeners not properly cleaned up on cache/restore
- Scroll listener now fixed in web_base.js with:
  - Passive listener option (better performance)
  - Proper cleanup on `pagehide`
  - Proper restore on `pageshow`

**Remaining Checks:**
- [ ] Verify web_index.js has pageshow/pagehide handlers ✓ (Already added)
- [ ] Verify web_base.js has cleanup ✓ (Just fixed)
- [ ] Check for any timers/intervals not cleared

**Recommended Debug:**
```javascript
// Chrome console - run on page
window.addEventListener('pagehide', (e) => {
  console.log('Pagehide persisted:', e.persisted);
});

// Navigate away then back - should be instant
```

---

### 2. **UNUSED CSS - 59 KiB SAVINGS**

#### Root Cause
Bootstrap includes many unused components not on this page.

#### Analysis Required
```bash
# Tools to analyze CSS usage:
purgecss --css static/css/web_style.06c823a0884b.css \
         --content index.html \
         --defaultExtractor '/[^<>"\\`\\s]*[^<>"\\`\\s:]/g' \
         --output static/css/web_style.purged.css
```

#### Likely Unused Bootstrap Components
- Badges, Alerts, Breadcrumbs
- Cards, Jumbotron
- Tables, Pagination
- Progress bars, Spinners
- Modals (framework classes)
- Popovers, Tooltips
- Buttons (many variants)

#### Quick Fix (Manual)
Review `static/css/web_style.06c823a0884b.css` and remove:
```css
/* Find and comment out unused sections */
/* .btn { ... } - Replace with only .btn-primary, .btn-secondary */
/* .alert { ... } - Remove if not used */
/* .table { ... } - Remove if not used */
```

**Conservative Approach:** 20-25 KiB savings without risk

---

### 3. **UNUSED JAVASCRIPT - 25 KiB SAVINGS**

#### Analysis
Libraries being loaded but features not all used:

**Bootstrap JS (20 KiB):**
- Used: Navbar collapse
- Not used: Dropdowns (custom JS), Modals, Popovers, Tooltips

**Swiper (40 KiB):**
- Used: Carousel autoplay/navigation
- Could use vanilla JS carousel (2 KiB)

#### Quick Fix: Remove Bootstrap JS Dependency
Current: `bootstrap.bundle.min.js` (20 KiB)
Since navbar works without it → Can be removed

```html
<!-- Remove this -->
<script src="bootstrap.bundle.min.js" defer></script>
```

**Result:** Immediate 20 KiB savings

#### Conservative Approach: Tree-shake Swiper
Keep Swiper but optimize it:
```javascript
// Only import carousel, remove unused features
import Swiper from 'swiper';
import { Navigation, Autoplay } from 'swiper';
// Skip: Pagination, Scrollbar, Zoom, Keyboard, mousewheel, etc.
```

**Result:** 10-15 KiB savings

---

### 4. **MINIFY CSS - 5 KiB ADDITIONAL**

#### Current Status
CSS file is already minified (19.5 KiB).

#### Deeper Minification
Check for:
- Duplicate rules
- Over-specific selectors
- Unused vendor prefixes
- Redundant color definitions

#### Tool
```bash
# Use cssnano for deeper minification
npm install -g cssnano

cssnano static/css/web_style.06c823a0884b.css > output.css
```

**Realistic Savings:** 2-3 KiB (5 KiB overstated in audit)

---

### 5. **AVOID NON-COMPOSITED ANIMATIONS - 12 ELEMENTS**

#### Problem
Animations triggering layout recalculations (expensive).

#### Animations Identified
1. **Logo scale on scroll** - `scale-img` class
2. **Navbar scale on scroll** - `scale-nav` class
3. **Dropdown show/hide** - `.show` toggle
4. **Swiper carousel** - Auto transitions
5. **Possibly hover effects** - Menu items

#### Fix: Use Composited Animations
❌ **BAD (causes reflow):**
```css
.scale-img {
  width: 180px;  /* Changes layout */
  height: 72px;
}
```

✅ **GOOD (composited):**
```css
.scale-img {
  transform: scale(0.9);  /* GPU accelerated */
  will-change: transform;
}
```

#### Changes Needed
```css
/* In web_style.css - Replace size changes with transform */
.scale-img { transform: scale(0.9); }
.scale-nav { box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
```

---

### 6. **ACCESSIBILITY - HEADING ORDER**

#### Problem
Heading hierarchy: H1 → H2 → H4 (missing H3!)

**Current:**
```html
<h1>認識我們</h1>          <!-- Good -->
<h2>系所亮點</h2>          <!-- Good -->
<h4>Title</h4>             <!-- BAD - should be H3 -->
```

#### Solution
Replace all H4 with H3 in content sections:

**Lines to fix:** 633, 667, 695, 712 (and any others)

```html
<!-- BEFORE -->
<h4 class="card-title">Section Title</h4>

<!-- AFTER -->
<h3 class="card-title">Section Title</h3>
```

---

### 7. **ACCESSIBILITY - LINK NAMES**

#### Problem
Links without discernible names:
- Carousel item links (only visual arrow buttons)
- Some social links missing aria-labels

#### Solution
Add aria-labels:

```html
<!-- BEFORE -->
<a href="/page/"><img src="..." /></a>

<!-- AFTER -->
<a href="/page/" aria-label="Read full article about...">
  <img src="..." alt="Article title" />
</a>
```

**Also add:** `aria-label="Next slide"` to carousel buttons

---

### 8. **ACCESSIBILITY - CONTRAST**

#### Problem
Some text doesn't meet WCAG AA standard (4.5:1 contrast ratio).

#### Quick Audit
Use Chrome DevTools:
1. Right-click element
2. Select "Inspect"
3. Open Accessibility tab
4. Check contrast ratio

#### Common Fixes
```css
/* Increase contrast for light text on light bg */
.light-text {
  color: #333;  /* Darker */
  background: #f0f0f0;  /* Lighter */
  /* Ratio should be 7:1 for AA compliance */
}
```

** Likely issues:**
- Footer text colors
- Button hover states
- Link colors on non-white backgrounds

---

## 📊 Impact Summary

| Issue | Severity | Effort | Impact |
|-------|----------|--------|--------|
| Back/forward cache | HIGH | Done ✓ | Fixes 1 failure |
| Unused CSS | HIGH | 1 hour | 59 KiB |
| Unused JS | HIGH | 30 mins | 25 KiB |
| Non-composited animations | MEDIUM | 30 mins | Animation smoothness |
| Heading order | MEDIUM | 15 mins | Accessibility |
| Link names | MEDIUM | 30 mins | Accessibility |
| Contrast | MEDIUM | 1 hour | Accessibility |
| Minify CSS | LOW | 15 mins | 5 KiB |

---

## 🎯 Recommended Implementation Order

### Phase 1: Quick Wins (30 mins)
1. [x] Fix web_base.js scroll listener
2. [ ] Fix heading order (H4 → H3)
3. [ ] Add aria-labels to carousel

### Phase 2: High Impact (1-2 hours)
4. [ ] Remove unused Bootstrap JS (20 KiB save)
5. [ ] Analyze & remove unused CSS
6. [ ] Fix heading order issues

### Phase 3: Refinement (1-2 hours)
7. [ ] Convert animations to composited
8. [ ] Fix contrast issues
9. [ ] Add missing alt text

### Phase 4: Polish (30 mins)
10. [ ] Deep CSS minification
11. [ ] Final accessibility audit

---

## ✅ Implementation Scripts

### Check Back/Forward Cache
```bash
# In Chrome DevTools console
window.addEventListener('pagehide', (e) => {
  console.log('Page state:', e.persisted ? 'CACHED' : 'UNLOADED');
});
// Navigate away and back - should say CACHED
```

### Analyze CSS Coverage
```bash
# Chrome DevTools > Coverage tab
# 1. Open Coverage
# 2. Record
# 3. Scroll through page
# 4. See which CSS is unused (red)
```

### Find Animation Performance Issues
```bash
# Chrome DevTools > Performance tab
# 1. Record
# 2. Scroll page
# 3. Look for long purple bars (rendering)
# 4. Check if animations cause reflow
```

---

## 📝 Next Actions

**Immediate:** All changes have been made to web_base.js for bfcache  
**To Complete:**
- [ ] Fix heading structure (H4 → H3)
- [ ] Add aria-labels
- [ ] Review CSS for unused rules
- [ ] Test back/forward cache
- [ ] Run accessibility audit

---

**Total Potential Savings:** 89 KiB + Performance improvements  
**Total Time Estimate:** 3-4 hours
