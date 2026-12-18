/* Xomacito — fondo interactivo: aurora líquida en negro, con borde iridiscente. Basado en el fondo
   del portafolio de Strike. Las manchas viven en los bordes para que el centro quede limpio; una
   sigue al cursor y todo se desplaza suavemente con el scroll. */
(function () {
  'use strict';
  var reduce = window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;
  var LOW = (navigator.hardwareConcurrency || 8) <= 4 || (window.matchMedia && matchMedia('(pointer: coarse)').matches);
  var FRAME = 1000 / (LOW ? 24 : 30);
  var cv = document.createElement('canvas');
  cv.className = 'gx-bg';
  cv.setAttribute('aria-hidden', 'true');
  var gl = null;
  try { gl = cv.getContext('webgl', { antialias: false, alpha: false, depth: false, stencil: false, powerPreference: 'low-power' }); } catch (e) {}
  function mount() { document.body.insertBefore(cv, document.body.firstChild); }
  if (document.body) mount(); else document.addEventListener('DOMContentLoaded', mount);
  if (!gl) { document.documentElement.classList.add('gx-nogl'); return; }

  var VS = 'attribute vec2 p; void main(){ gl_Position = vec4(p,0.0,1.0); }';
  var FS = [
    'precision mediump float;',
    'uniform vec2 uRes; uniform float uTime, uScroll; uniform vec2 uMouse; uniform float uMouseOn;',
    'float h(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }',
    'float n(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);',
    '  return mix(mix(h(i),h(i+vec2(1,0)),f.x), mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x), f.y); }',
    'float fbm(vec2 p){ float s=0.0, a=0.5; for(int i=0;i<3;i++){ s+=a*n(p); p=p*2.02+vec2(3.1,7.7); a*=0.5; } return s*1.14; }',
    'float ball(vec2 p, vec2 c, float r){ vec2 d=p-c; return r*r/(dot(d,d)+0.0008); }',
    'void main(){',
    '  vec2 uv = gl_FragCoord.xy/uRes; float asp = uRes.x/uRes.y;',
    '  vec2 p = (uv-0.5)*vec2(asp,1.0); vec2 m = (uMouse-0.5)*vec2(asp,1.0);',
    '  float t = uTime*0.1; float sc = uScroll;',
    '  vec2 w = vec2(fbm(p*1.1+vec2(t*0.7,-t)), fbm(p*1.1+vec2(-t,t*0.6)+5.2)) - 0.5;',
    '  vec2 q = p + w*0.38; float hw = 0.5*asp;',
    '  vec2 c1 = vec2(-hw*1.05 + sin(t*1.1+sc*1.3)*0.12, 0.34 + cos(t*0.8+sc)*0.18);',
    '  vec2 c2 = vec2( hw*1.08 + cos(t*0.9-sc*1.1)*0.12, -0.30 + sin(t*1.2+sc*0.7)*0.2);',
    '  vec2 c3 = vec2( hw*0.50 + sin(t*0.7+sc*1.7)*0.25, 0.66 + cos(t*1.3)*0.06);',
    '  vec2 c4 = vec2(-hw*0.42 + cos(t*0.6-sc*1.4)*0.25, -0.68 + sin(t*0.9)*0.06);',
    '  vec2 cm = mix(vec2(hw*1.2, 0.0), m, uMouseOn);',
    '  float f = ball(q,c1,0.20) + ball(q,c2,0.22) + ball(q,c3,0.12) + ball(q,c4,0.12) + ball(q,cm,0.08)*uMouseOn;',
    '  float body = smoothstep(0.55, 1.6, f);',
    '  float rim = exp(-pow((f-1.0)*2.4, 2.0));',
    '  float halo = smoothstep(0.2, 1.0, f)*0.5;',
    '  float hue = fbm(q*2.2 + t*0.5) + f*0.08;',
    // aurora: lavanda, plata y un toque menta sobre negro
    '  vec3 cA = vec3(0.36,0.33,0.86), cB = vec3(0.72,0.70,1.0), cC = vec3(0.93,0.93,1.0), cD = vec3(0.72,0.66,1.0), cE = vec3(0.50,0.95,0.86);',
    '  vec3 fill = mix(cA, cB, smoothstep(0.25,0.55,hue)); fill = mix(fill, cC, smoothstep(0.58,0.85,hue));',
    '  vec3 rimc = mix(cD, cE, smoothstep(0.3,0.7,n(q*3.0-t)));',
    '  vec3 col = vec3(0.018,0.018,0.026);',
    '  col += cA*halo*0.05;',
    '  col = mix(col, fill*0.42, body*0.5);',
    '  col += rimc*rim*0.22;',
    '  float vig = smoothstep(1.25, 0.25, length(p*vec2(0.75,1.0)));',
    '  col *= mix(0.45, 1.0, vig);',
    '  gl_FragColor = vec4(col, 1.0);',
    '}'
  ].join('\n');
  function sh(t, s) { var o = gl.createShader(t); gl.shaderSource(o, s); gl.compileShader(o); if (!gl.getShaderParameter(o, gl.COMPILE_STATUS)) { console.warn(gl.getShaderInfoLog(o)); return null; } return o; }
  var pr = gl.createProgram(), v = sh(gl.VERTEX_SHADER, VS), f = sh(gl.FRAGMENT_SHADER, FS);
  if (!v || !f) { document.documentElement.classList.add('gx-nogl'); return; }
  gl.attachShader(pr, v); gl.attachShader(pr, f); gl.linkProgram(pr); gl.useProgram(pr);
  var b = gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER, b);
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
  var loc = gl.getAttribLocation(pr, 'p'); gl.enableVertexAttribArray(loc); gl.vertexAttribPointer(loc, 2, gl.FLOAT, false, 0, 0);
  var U = {}; ['uRes', 'uTime', 'uScroll', 'uMouse', 'uMouseOn'].forEach(function (k) { U[k] = gl.getUniformLocation(pr, k); });
  var S = { mx: .5, my: .5, tx: .5, ty: .5, on: 0, ton: 0, sc: 0, t: Math.random() * 100 };
  function resize() {
    var scale = LOW ? .28 : .36;
    cv.width = Math.max(2, Math.round(innerWidth * scale)); cv.height = Math.max(2, Math.round(innerHeight * scale));
    gl.viewport(0, 0, cv.width, cv.height); gl.uniform2f(U.uRes, cv.width, cv.height);
    if (reduce) draw();
  }
  addEventListener('resize', resize);
  addEventListener('pointermove', function (e) { S.tx = e.clientX / innerWidth; S.ty = 1 - e.clientY / innerHeight; if (e.pointerType !== 'touch') S.ton = 1; }, { passive: true });
  document.addEventListener('pointerleave', function () { S.ton = 0; });
  if (reduce) addEventListener('scroll', function () { requestAnimationFrame(draw); }, { passive: true });
  function draw() {
    var max = Math.max(1, document.documentElement.scrollHeight - innerHeight);
    S.sc += (scrollY / max * 3.2 - S.sc) * (reduce ? 1 : .06);
    gl.uniform1f(U.uTime, S.t); gl.uniform1f(U.uScroll, S.sc);
    gl.uniform2f(U.uMouse, S.mx, S.my); gl.uniform1f(U.uMouseOn, S.on);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }
  var last = performance.now();
  function loop(now) {
    requestAnimationFrame(loop);
    var el = now - last; if (el < FRAME - 1) return;
    var dt = Math.min(.08, el / 1000); last = now;
    if (!document.hidden) {
      S.t += dt;
      S.mx += (S.tx - S.mx) * Math.min(1, dt * 2.5); S.my += (S.ty - S.my) * Math.min(1, dt * 2.5);
      S.on += (S.ton - S.on) * Math.min(1, dt * 2);
      draw();
    }
  }
  resize();
  if (reduce) draw(); else requestAnimationFrame(loop);
})();
