/* Xomacito — interacción del sitio: menú, entradas con desenfoque, marquesina con desenfoque
   según la velocidad del scroll, vitrina 3D, brillo en tarjetas, cifras y versión en vivo. */
(function () {
  'use strict';
  var reduce = window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };

  // filtro SVG de desenfoque horizontal (motion blur real) para la marquesina
  var NS = 'http://www.w3.org/2000/svg';
  var svg = document.createElementNS(NS, 'svg');
  svg.setAttribute('width', '0'); svg.setAttribute('height', '0'); svg.setAttribute('aria-hidden', 'true');
  svg.style.position = 'absolute';
  svg.innerHTML = '<filter id="mblur" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur id="mblurG" stdDeviation="0 0"/></filter>';
  document.body.appendChild(svg);
  var blurNode = document.getElementById('mblurG');

  // menú
  var nav = $('.nav');
  var toggle = $('.menu-toggle');
  if (toggle) toggle.addEventListener('click', function () {
    var open = nav.classList.toggle('open'); toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
  });
  $$('.links a').forEach(function (a) { a.addEventListener('click', function () { nav.classList.remove('open'); }); });

  // entradas
  if ('IntersectionObserver' in window && !reduce) {
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('in'); io.unobserve(e.target); } });
    }, { rootMargin: '0px 0px -8% 0px', threshold: .08 });
    $$('.rv').forEach(function (el) { io.observe(el); });
  } else { $$('.rv').forEach(function (el) { el.classList.add('in'); }); }

  // scroll: barra, marquesina, vitrina
  var frame = $('.frame');
  var lastY = scrollY, vel = 0, ticking = false;
  function onScroll() {
    nav && nav.classList.toggle('scrolled', scrollY > 30);
    if (frame) {
      var r = frame.getBoundingClientRect();
      var k = Math.max(0, Math.min(1, (innerHeight - r.top) / (innerHeight * .9)));
      frame.style.setProperty('--rx', (10 * (1 - k)).toFixed(2) + 'deg');
      frame.style.setProperty('--shine', (100 - k * 100).toFixed(1) + '%');
    }
  }
  function tick() {
    var y = scrollY; vel += ((y - lastY) - vel) * .25; lastY = y;
    if (blurNode) { var b = Math.min(14, Math.abs(vel) * .55); blurNode.setAttribute('stdDeviation', b.toFixed(2) + ' 0'); }
    if (Math.abs(vel) > .05) requestAnimationFrame(tick); else { ticking = false; if (blurNode) blurNode.setAttribute('stdDeviation', '0 0'); }
  }
  addEventListener('scroll', function () {
    onScroll();
    if (!ticking && !reduce) { ticking = true; requestAnimationFrame(tick); }
  }, { passive: true });
  onScroll();

  // vitrina: inclinación con el cursor y alternancia de capturas
  if (frame && !reduce && matchMedia('(pointer: fine)').matches) {
    frame.addEventListener('pointermove', function (e) {
      var r = frame.getBoundingClientRect();
      var x = (e.clientX - r.left) / r.width - .5, y = (e.clientY - r.top) / r.height - .5;
      frame.style.setProperty('--ry', (x * 6).toFixed(2) + 'deg');
      frame.style.setProperty('--ty', (y * -6).toFixed(1) + 'px');
    });
    frame.addEventListener('pointerleave', function () { frame.style.setProperty('--ry', '0deg'); frame.style.setProperty('--ty', '0'); });
  }
  var swap = $('.swap');
  if (swap && !reduce) setInterval(function () { swap.classList.toggle('alt'); }, 4200);

  // brillo que sigue al cursor en las tarjetas
  $$('.card').forEach(function (c) {
    c.addEventListener('pointermove', function (e) {
      var r = c.getBoundingClientRect();
      c.style.setProperty('--mx', (e.clientX - r.left) + 'px'); c.style.setProperty('--my', (e.clientY - r.top) + 'px');
    });
  });

  // cifras que ruedan
  function roll(el) {
    var to = parseFloat(el.getAttribute('data-to')), suf = el.getAttribute('data-suffix') || '', dec = (el.getAttribute('data-to').split('.')[1] || '').length;
    if (reduce) { el.textContent = to.toFixed(dec) + suf; return; }
    var t0 = performance.now(), D = 1400;
    (function step(t) {
      var k = Math.min(1, (t - t0) / D), e = 1 - Math.pow(1 - k, 4);
      el.textContent = (to * e).toFixed(dec) + suf;
      el.style.filter = 'blur(' + ((1 - e) * 6).toFixed(2) + 'px)';
      if (k < 1) requestAnimationFrame(step); else el.style.filter = '';
    })(t0);
  }
  if ('IntersectionObserver' in window) {
    var io2 = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { roll(e.target); io2.unobserve(e.target); } });
    }, { threshold: .6 });
    $$('[data-to]').forEach(function (el) { io2.observe(el); });
  }

  // versión de Windows en vivo desde GitHub (si falla, se queda lo escrito en la página)
  var winLinks = $$('[data-win]');
  if (winLinks.length && window.fetch) {
    fetch('https://api.github.com/repos/Strike2911/Xomacito/releases/latest', { headers: { Accept: 'application/vnd.github+json' } })
      .then(function (r) { return r.ok ? r.json() : null; })
      .then(function (rel) {
        if (!rel || rel.draft || rel.prerelease) return;
        var asset = (rel.assets || []).filter(function (a) { return /^xomacito-[0-9.]+-setup\.exe$/i.test(a.name); })[0];
        if (!asset) return;
        var ver = asset.name.replace(/^xomacito-/i, '').replace(/-setup\.exe$/i, '');
        var mb = Math.round(asset.size / 1048576);
        winLinks.forEach(function (a) { a.href = asset.browser_download_url; });
        $$('[data-win-ver]').forEach(function (el) { el.textContent = ver; });
        $$('[data-win-size]').forEach(function (el) { el.textContent = mb + ' MB'; });
      }).catch(function () {});
  }
})();
