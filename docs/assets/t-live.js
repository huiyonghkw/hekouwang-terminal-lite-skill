/* t-live.js — 「活终端」换装逻辑。
   圆点 switcher、擦除转场、自动巡展与画廊色卡试穿。
   纯渐进增强：任何一步失败都静默降级，不影响页面其余功能。 */
(function () {
  'use strict';

  var DISPLAY = {
    'catppuccin-mocha': 'Catppuccin Mocha',
    'tokyo-night': 'Tokyo Night',
    'gruvbox-dark': 'Gruvbox Dark',
    'ember': 'Ember 暖烬',
    'voltage': 'Voltage 霓虹电压',
    'parchment': 'Parchment 暖纸',
    'ledger': 'Ledger 账簿'
  };
  var DEMO_INTERVAL = 4200;
  var WIPE_DURATION = 900;

  function motionReduced() {
    try {
      return window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    } catch (e) {
      return false;
    }
  }

  function clearWipe(live) {
    if (live.__tlWipeTimer) window.clearTimeout(live.__tlWipeTimer);
    live.__tlWipeTimer = null;
    live.classList.remove('is-wiping', 'is-wiping-active');
    for (var i = live.children.length - 1; i >= 0; i--) {
      if (live.children[i].classList.contains('t-live--previous')) {
        live.removeChild(live.children[i]);
      }
    }
  }

  function applyTlive(live, name, display) {
    if (!live) return;
    var previousName = live.getAttribute('data-tlive');
    var title = live.querySelector('.tl-title');
    if (previousName === name) {
      if (title) title.textContent = 'zsh — ' + display;
      return;
    }

    clearWipe(live);
    var previous = null;
    if (previousName && !motionReduced() && window.CSS &&
        typeof window.CSS.supports === 'function' &&
        window.CSS.supports('clip-path', 'inset(0 0 0 0)')) {
      previous = document.createElement('div');
      previous.className = 't-live t-live--previous';
      previous.setAttribute('data-tlive', previousName);
      previous.setAttribute('aria-hidden', 'true');
      previous.innerHTML = live.innerHTML;
    }

    live.setAttribute('data-tlive', name);
    if (title) title.textContent = 'zsh — ' + display;
    if (!previous) return;

    live.classList.add('is-wiping');
    live.appendChild(previous);
    void live.offsetWidth;
    live.classList.add('is-wiping-active');
    live.__tlWipeTimer = window.setTimeout(function () {
      clearWipe(live);
    }, WIPE_DURATION + 80);
  }

  function markActive(sw, name) {
    if (!sw) return;
    var dots = sw.querySelectorAll('.t-dot');
    var active = null;
    for (var i = 0; i < dots.length; i++) {
      var selected = dots[i].getAttribute('data-theme') === name;
      dots[i].classList.toggle('is-active', selected);
      dots[i].setAttribute('aria-pressed', String(selected));
      if (selected) active = dots[i];
    }
    if (!active) return;

    var current = sw.querySelector('[data-tlive-current]');
    var tier = sw.querySelector('[data-tlive-tier]');
    var swatch = sw.querySelector('[data-tlive-swatch]');
    if (current) current.textContent = active.getAttribute('data-display') || DISPLAY[name];
    if (tier) tier.textContent = active.getAttribute('data-tier') || '';
    if (swatch) {
      try {
        swatch.style.backgroundColor = window.getComputedStyle(active).backgroundColor;
      } catch (e) { /* 保留默认色 */ }
    }
  }

  /* 约定：switcher 紧跟 .t-live 之后；不合约定就退回页面第一个 .t-live */
  function liveOf(sw) {
    var el = sw ? sw.previousElementSibling : null;
    if (el && el.classList && el.classList.contains('t-live')) return el;
    return document.querySelector('.t-live');
  }

  function switchTo(sw, name) {
    if (!DISPLAY[name]) return;
    applyTlive(liveOf(sw), name, DISPLAY[name]);
    markActive(sw, name);
  }

  function clearAutoTimer(sw) {
    if (sw.__tlTimer) window.clearTimeout(sw.__tlTimer);
    sw.__tlTimer = null;
  }

  function autoCanRun(sw) {
    return sw.__tlWanted && sw.__tlInView && !sw.__tlHovered &&
      !sw.__tlFocused && !document.hidden && !motionReduced();
  }

  function syncAuto(sw) {
    clearAutoTimer(sw);
    sw.classList.toggle('is-auto', !!sw.__tlWanted);
    var toggle = sw.querySelector('[data-tlive-toggle]');
    if (toggle) toggle.setAttribute('aria-pressed', String(!!sw.__tlWanted));
    if (!autoCanRun(sw)) return;

    sw.__tlTimer = window.setTimeout(function tick() {
      if (!autoCanRun(sw)) return;
      var live = liveOf(sw);
      var current = live ? live.getAttribute('data-tlive') : null;
      var dots = sw.querySelectorAll('.t-dot');
      var index = -1;
      for (var i = 0; i < dots.length; i++) {
        if (dots[i].getAttribute('data-theme') === current) index = i;
      }
      if (dots.length) {
        var next = dots[(index + 1 + dots.length) % dots.length];
        switchTo(sw, next.getAttribute('data-theme'));
      }
      syncAuto(sw);
    }, DEMO_INTERVAL);
  }

  function stopAuto(sw) {
    if (!sw || !sw.hasAttribute('data-auto')) return;
    sw.__tlWanted = false;
    syncAuto(sw);
  }

  document.addEventListener('click', function (ev) {
    try {
      var target = ev.target;
      if (!target || !target.closest) return;
      var dot = target.closest('.t-dot');
      if (!dot) return;
      var sw = dot.closest('[data-tlive-switcher]');
      if (!sw) return;
      stopAuto(sw);
      switchTo(sw, dot.getAttribute('data-theme'));
    } catch (e) { /* 静默降级 */ }
  });

  function initAuto() {
    try {
      var sws = document.querySelectorAll('[data-tlive-switcher][data-auto]');
      if (!sws.length) return;
      var reduced = motionReduced();
      var io = null;

      if (!reduced && typeof window.IntersectionObserver === 'function') {
        io = new IntersectionObserver(function (entries) {
          for (var i = 0; i < entries.length; i++) {
            var sw = entries[i].target;
            sw.__tlInView = entries[i].isIntersecting;
            syncAuto(sw);
          }
        }, { threshold: 0.35 });
      }

      for (var j = 0; j < sws.length; j++) {
        (function (sw) {
          var live = liveOf(sw);
          if (live) markActive(sw, live.getAttribute('data-tlive'));
          if (reduced) return;
          sw.classList.add('is-enhanced');

          sw.__tlWanted = true;
          sw.__tlInView = !io;
          sw.__tlHovered = false;
          sw.__tlFocused = false;
          var region = sw.parentElement || sw;
          var toggle = sw.querySelector('[data-tlive-toggle]');

          region.addEventListener('mouseenter', function () {
            sw.__tlHovered = true;
            syncAuto(sw);
          });
          region.addEventListener('mouseleave', function () {
            sw.__tlHovered = false;
            syncAuto(sw);
          });
          sw.addEventListener('focusin', function (ev) {
            try {
              sw.__tlFocused = ev.target.matches(':focus-visible');
            } catch (e) {
              sw.__tlFocused = true;
            }
            syncAuto(sw);
          });
          sw.addEventListener('focusout', function () {
            window.setTimeout(function () {
              try {
                sw.__tlFocused = sw.contains(document.activeElement) &&
                  document.activeElement.matches(':focus-visible');
              } catch (e) {
                sw.__tlFocused = sw.contains(document.activeElement);
              }
              syncAuto(sw);
            }, 0);
          });
          if (toggle) {
            toggle.addEventListener('click', function () {
              sw.__tlWanted = !sw.__tlWanted;
              sw.__tlFocused = false;
              syncAuto(sw);
            });
          }
          document.addEventListener('visibilitychange', function () { syncAuto(sw); });
          if (io) io.observe(sw);
          else syncAuto(sw);
        })(sws[j]);
      }
    } catch (e) { /* 静默降级 */ }
  }

  document.addEventListener('click', function (ev) {
    try {
      var target = ev.target;
      if (!target || !target.closest) return;
      var card = target.closest('article.tcard[id]');
      if (!card) return;
      var name = card.id;
      if (!DISPLAY[name]) return;
      applyTlive(document.querySelector('.t-live'), name, DISPLAY[name]);
      card.classList.add('is-trying');
      window.setTimeout(function () { card.classList.remove('is-trying'); }, 1000);
    } catch (e) { /* 静默降级 */ }
  });

  initAuto();
})();
