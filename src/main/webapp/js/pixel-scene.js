var PixelScene = (function () {

    function R(c, col, x, y, w, h) {
        c.fillStyle = col;
        c.fillRect(Math.round(x), Math.round(y), w || 1, h || 1);
    }
    function mk() { return {}; }
    function put(m, x, y, c, k) { m[x + ',' + y] = { c: c, k: k }; }
    function has(m, x, y) { return !!m[x + ',' + y]; }

    function outline(m, lc, tc) {
        var keys = Object.keys(m), out = [], i;
        for (i = 0; i < keys.length; i++) {
            var p = keys[i].split(','), px = +p[0], py = +p[1];
            if (!has(m, px + 1, py) || !has(m, px - 1, py) || !has(m, px, py + 1) || !has(m, px, py - 1)) {
                out.push([px, py, m[keys[i]].k === 'leaf' ? lc : tc]);
            }
        }
        for (i = 0; i < out.length; i++) {
            m[out[i][0] + ',' + out[i][1]] = { c: out[i][2], k: 'ol' };
        }
    }

    function blit(c, m, ox, oy) {
        for (var key in m) {
            var p = key.split(',');
            R(c, m[key].c, +p[0] + ox, +p[1] + oy);
        }
    }

    function mix(a, b, t) {
        var pa = [1, 3, 5].map(function (i) { return parseInt(a.substr(i, 2), 16); });
        var pb = [1, 3, 5].map(function (i) { return parseInt(b.substr(i, 2), 16); });
        return '#' + [0, 1, 2].map(function (i) {
            var v = Math.round(pa[i] * (1 - t) + pb[i] * t);
            return (v < 16 ? '0' : '') + v.toString(16);
        }).join('');
    }

    function stroke(m, sx, sy, qx, qy, ex, ey, wmax, cf, kind, notch) {
        var tt;
        for (tt = 0; tt <= 1.0001; tt += 0.015) {
            var a = (1 - tt) * (1 - tt), b = 2 * (1 - tt) * tt, c2 = tt * tt;
            var bx = a * sx + b * qx + c2 * ex, by = a * sy + b * qy + c2 * ey;
            var hw = Math.max(wmax * Math.pow(Math.sin(Math.PI * (0.12 + 0.88 * tt)), 0.8), 0.6);
            var cut = notch && notch(tt);
            for (var px = Math.floor(bx - hw - 1); px <= Math.ceil(bx + hw + 1); px++) {
                for (var py = Math.floor(by - hw - 1); py <= Math.ceil(by + hw + 1); py++) {
                    var dx = px + 0.5 - bx, dy = py + 0.5 - by;
                    if (Math.sqrt(dx * dx + dy * dy) <= hw) {
                        if (cut && dy > 0.2 * hw) { continue; }
                        put(m, px, py, cf(tt, dx, dy, hw), kind);
                    }
                }
            }
        }
    }

    function makeCanvas(parent, w, h, cls, style) {
        var cv = document.createElement('canvas');
        cv.width = w;
        cv.height = h;
        if (cls) { cv.className = cls; }
        cv.style.cssText = style;
        parent.appendChild(cv);
        return cv;
    }

    function drawBackground(bg) {
        var x, y, j;
        for (y = 0; y < 90; y++) {
            R(bg, y < 45 ? '#FFFFFF' : (y < 70 ? '#8FCBF0' : '#79BCE8'), 0, y, 160, 1);
        }
        function hill(cx, w, h, col) {
            for (var xx = cx - w; xx <= cx + w; xx++) {
                if (xx < 0 || xx > 159) { continue; }
                var tt = (xx - cx) / w, hh = Math.round(h * (1 - tt * tt));
                R(bg, col, xx, 45 - hh, 1, hh);
            }
        }
        hill(96, 30, 11, '#E3F1FA');
        hill(138, 22, 8, '#E3F1FA');

        function cloud(cx, cy, s) {
            var m = mk(), cs = [[0, 0, 5], [7, -3, 6.5], [15, -1, 5.5], [8, 2, 6]], i, px, py;
            for (i = 0; i < cs.length; i++) {
                for (px = Math.floor(cx + cs[i][0] * s - 8 * s); px <= Math.ceil(cx + cs[i][0] * s + 8 * s); px++) {
                    for (py = Math.floor(cy + cs[i][1] * s - 8 * s); py <= Math.ceil(cy + cs[i][1] * s + 8 * s); py++) {
                        var dx = px + 0.5 - (cx + cs[i][0] * s), dy = py + 0.5 - (cy + cs[i][1] * s);
                        if (Math.sqrt(dx * dx + dy * dy) <= cs[i][2] * s && py <= cy + 4 * s) { put(m, px, py, '#F4FAFE', 'b'); }
                    }
                }
            }
            outline(m, '#BFDDF0', '#BFDDF0');
            blit(bg, m, 0, 0);
        }
        cloud(70, 12, 1);
        cloud(122, 26, 0.8);
        cloud(8, 22, 0.7);

        for (x = 0; x <= 62; x++) {
            var tt2 = (x - 30) / 32;
            if (Math.abs(tt2) > 1) { continue; }
            var hh2 = Math.round(9 * (1 - tt2 * tt2));
            R(bg, '#F4C57A', x, 45 - hh2, 1, hh2);
            R(bg, '#E2A957', x, 45 - hh2, 1, 1);
            for (y = 45 - hh2 + 1; y < 45; y++) {
                if ((x * 13 + y * 7) % 11 === 0) { R(bg, '#E3A85A', x, y); }
            }
        }
        for (x = 0; x <= 64; x++) { R(bg, '#FFFFFF', x, 45 + ((x >> 2) & 1), 1, 1); }

        function palm(h, lean, s) {
            var m = mk(), i, L, cx = Math.round(lean), cy = -h;
            for (i = 0; i <= h; i++) {
                var xx = Math.round(lean * (i / h) * (i / h)), tc = i % 4 === 0 ? '#A97A3F' : '#C99A5B';
                put(m, xx, -i, tc, 'trunk');
                put(m, xx + 1, -i, tc, 'trunk');
                if (i < h * 0.6) { put(m, xx - 1, -i, tc, 'trunk'); }
            }
            var lv = [[-9, -10, -18, 1, 3.4], [-4, -14, -9, -10, 3], [1, -13, 3, -15, 2.4], [6, -12, 15, -9, 3], [9, -6, 18, 3, 3.4], [-6, -1, -13, 10, 3], [5, -1, 11, 10, 3]];
            var notch = function (t) { return (t > 0.42 && t < 0.48) || (t > 0.62 && t < 0.68) || (t > 0.8 && t < 0.85); };
            var cf = function (t, dx, dy) {
                if (Math.abs(dy) < 0.45 && t > 0.1) { return '#5DB233'; }
                return dy < -0.7 ? '#B3E85A' : (dy < 0.9 ? '#8FD63F' : '#58B033');
            };
            for (j = 0; j < lv.length; j++) {
                L = lv[j];
                stroke(m, cx, cy, cx + L[0] * s, cy + L[1] * s, cx + L[2] * s, cy + L[3] * s, L[4] * s, cf, 'leaf', notch);
            }
            var cn = [[-2, 3], [1, 4], [-4, 4]];
            for (j = 0; j < cn.length; j++) {
                for (var px = -3; px <= 3; px++) {
                    for (var py = -3; py <= 3; py++) {
                        if (px * px + py * py <= 3.2) { put(m, cx + cn[j][0] + px, cy + cn[j][1] + py, '#E5A95A', 'trunk'); }
                    }
                }
            }
            outline(m, '#2F7A2A', '#7A5328');
            return m;
        }
        blit(bg, palm(16, 2, 0.85), 22, 41);
        blit(bg, palm(26, -4, 1), 38, 41);
    }

    function drawWaves(wv) {
        var r, kk, rep, x;
        for (r = 0; r < 4; r++) {
            for (kk = 0; kk < 2; kk++) {
                var st = (r * 41 + kk * 83) % 160, len = 18 + ((r + kk) % 2) * 8;
                var cw = ((r + kk) % 2) ? '#FFFFFF' : '#CBE9FA', yb = 11 + r * 10;
                for (rep = -160; rep <= 160; rep += 160) {
                    for (x = 0; x < len; x++) {
                        var ax = st + x + rep;
                        if (ax < 0 || ax >= 320) { continue; }
                        R(wv, cw, ax, yb + Math.round(1.3 * Math.sin(2 * Math.PI * (st + x) / 16)), 1, 1);
                    }
                }
            }
        }
    }

    function drawFoam(fm) {
        for (var x = 58; x <= 102; x++) {
            R(fm, '#FFFFFF', x, 1 + Math.round(1.2 * Math.sin(2 * Math.PI * x / 16)), 1, 1);
        }
    }

    function bottleMat(u, v) {
        if (u < 0 || u > 40) { return null; }
        var hw;
        if (u < 4) {
            hw = u < 1.6 ? 3.1 : 2.7;
            return Math.abs(v) <= hw ? 'cork' : null;
        }
        if (u < 10) {
            hw = 2.2;
        } else if (u < 17) {
            var s = (u - 10) / 7;
            s = s * s * (3 - 2 * s);
            hw = 2.2 + 4 * s;
        } else if (u <= 37) {
            hw = 6.2;
        } else {
            var e = (u - 37) / 3;
            if (e > 1) { return null; }
            hw = 6.2 * Math.sqrt(1 - e * e);
        }
        return Math.abs(v) <= hw ? 'glass' : null;
    }

    function drawBottle(bc) {
        var bm = {}, px2, py2, q, key;
        for (py2 = 0; py2 < 46; py2++) {
            for (px2 = 0; px2 < 46; px2++) {
                var dx = px2 + 0.5 - 23, dy = py2 + 0.5 - 23;
                var u = 20 + 0.7071 * (-dx + dy), v = 0.7071 * (dx + dy), mt = bottleMat(u, v), c;
                if (!mt) { continue; }
                if (mt === 'cork') {
                    c = ((px2 * 7 + py2 * 3) % 5 === 0) ? '#B07F3F' : '#D9A864';
                } else if (u >= 18 && u <= 35 && Math.abs(v) <= 3) {
                    if (u < 19.4) { c = '#CFCFCF'; }
                    else if (u >= 26 && u <= 27.3) { c = '#C99A5B'; }
                    else if (u > 27.3 && u <= 28.6 && v > 1.2) { c = '#A97A3F'; }
                    else { c = v > 1.2 ? '#E4E4E4' : '#FFFFFF'; }
                } else if (v < -4.8 && v > -5.7 && u > 17 && u < 35) {
                    c = '#FFFFFF';
                } else if (v < -0.7 && v > -1.5 && u > 5 && u < 10) {
                    c = '#FFFFFF';
                } else if (u > 36 || v > 5) {
                    c = '#A5D0E6';
                } else {
                    c = '#BCE0F2';
                }
                bm[px2 + ',' + py2] = { c: c, k: 'b' };
            }
        }
        var keys = Object.keys(bm), ol = [];
        for (q = 0; q < keys.length; q++) {
            var pp = keys[q].split(','), ax = +pp[0], ay = +pp[1];
            if (!has(bm, ax + 1, ay) || !has(bm, ax - 1, ay) || !has(bm, ax, ay + 1) || !has(bm, ax, ay - 1)) { ol.push([ax, ay]); }
        }
        for (q = 0; q < ol.length; q++) { bm[ol[q][0] + ',' + ol[q][1]] = { c: '#3B2A25', k: 'o' }; }
        for (key in bm) {
            var pk = key.split(',');
            if (+pk[1] >= 30) { bm[key].c = mix(bm[key].c, '#8FCBF0', 0.55); }
        }
        blit(bc, bm, 0, 0);
    }

    function gullFrame(up, s) {
        var m = mk(), W = Math.round(32 * s), H = Math.round(20 * s);
        var cf = function (t, dx, dy) { return t > 0.68 ? '#2B2F38' : (dy > 0.5 ? '#DDE6EE' : '#FFFFFF'); };
        for (var px = 0; px < W; px++) {
            for (var py = 0; py < H; py++) {
                var bx = (px + 0.5 - 15 * s) / (6 * s), by = (py + 0.5 - 10 * s) / (2.6 * s);
                if (bx * bx + by * by <= 1) { put(m, px, py, (py + 0.5) > 11 * s ? '#DDE6EE' : '#FFFFFF', 'leaf'); }
                var hx = px + 0.5 - 21 * s, hy = py + 0.5 - 9 * s;
                if (hx * hx + hy * hy <= 5.8 * s * s) { put(m, px, py, '#FFFFFF', 'leaf'); }
            }
        }
        stroke(m, 11 * s, 10 * s, 8 * s, 10.5 * s, 4 * s, 11.5 * s, 1.6 * s, function () { return '#FFFFFF'; }, 'leaf');
        if (up) {
            stroke(m, 14 * s, 9 * s, 10 * s, 2 * s, 5 * s, 1 * s, 3 * s, cf, 'leaf');
            stroke(m, 17 * s, 9 * s, 22 * s, 2 * s, 28 * s, 1 * s, 3 * s, cf, 'leaf');
        } else {
            stroke(m, 14 * s, 11 * s, 9 * s, 17 * s, 3 * s, 19 * s, 3 * s, cf, 'leaf');
            stroke(m, 17 * s, 11 * s, 23 * s, 17 * s, 29 * s, 19 * s, 3 * s, cf, 'leaf');
        }
        outline(m, '#4A5A6A', '#4A5A6A');
        return m;
    }

    function startGull(cv, delay) {
        var s = 0.75, cx = cv.getContext('2d');
        var frames = [gullFrame(true, s), gullFrame(false, s)], fr = 0;
        function draw() {
            cx.clearRect(0, 0, 24, 15);
            blit(cx, frames[fr], 0, 0);
            R(cx, '#F29A2E', 18, 7, 2, 1);
            R(cx, '#2B2F38', 16, 6, 1, 1);
            fr = 1 - fr;
        }
        draw();
        setTimeout(function () { setInterval(draw, 450); }, delay);
    }

    function bubble(parent, left, top, width, delay) {
        var d = document.createElement('div');
        d.className = 'bub';
        d.style.cssText = 'left:' + left + '%;top:' + top + '%;width:' + width + '%;animation-delay:' + delay + 's;z-index:5';
        parent.appendChild(d);
    }

    function mount(el, opts) {
        var withBottle = !(opts && opts.bottle === false);
        el.classList.add('pc');
        el.setAttribute('aria-hidden', 'true');

        var bg = makeCanvas(el, 160, 90, '', 'width:100%');
        drawBackground(bg.getContext('2d'));

        var wv = makeCanvas(el, 320, 45, 'layer flow', 'left:0;top:50%;width:200%;z-index:2');
        drawWaves(wv.getContext('2d'));

        var g1 = makeCanvas(el, 24, 15, 'layer drift', 'left:63%;top:8%;width:15%;z-index:2');
        var g2 = makeCanvas(el, 24, 15, 'layer drift', 'left:82%;top:26%;width:15%;z-index:2;animation-delay:1.3s;transform:scaleX(-1)');
        startGull(g1, 0);
        startGull(g2, 220);

        if (withBottle) {
            var bt = makeCanvas(el, 46, 46, 'layer bob', 'left:35.6%;top:16.7%;width:28.75%;z-index:3');
            drawBottle(bt.getContext('2d'));
        }

        var fm = makeCanvas(el, 160, 6, 'layer', 'left:0;top:50%;width:100%;z-index:4');
        drawFoam(fm.getContext('2d'));

        if (withBottle) {
            bubble(el, 48, 74, 1.3, 0);
            bubble(el, 54, 79, 0.9, 1.2);
        }
    }

    return { mount: mount };
})();
