// BABEL — física da Dag (estilo plataforma de precisão). Puro: roda no navegador e no Node (solver de QA).
(function (root) {
  let MARGIN = 0; // folga extra dos espinhos (só no solver)
  const T = 8, COLS = 40, ROWS = 23;
  const K = {
    RUN_MAX: 1.6, ACC_G: 0.32, DEC_G: 0.5, ACC_A: 0.22, DEC_A: 0.12,
    GRAV: 0.22, MAX_FALL: 3.2, FAST_FALL: 4.0, JUMP_V: -3.5, SHORT_MULT: 2.4, APEX: 0.6,
    COYOTE: 6, BUFFER: 6,
    DASH_SPEED: 4.2, DASH_TIME: 10, DASH_END: 2.0, DASH_UP_END: -1.8,
    WALL_SLIDE: 1.1, WJ_X: 2.1, WJ_Y: -3.3, WJ_FORCE: 9,
    CLIMB_UP: -1.0, CLIMB_DOWN: 1.6, STAMINA: 110, CLIMB_COST: 0.75, HOLD_COST: 0.15, CJ_COST: 27,
    SPRING: -5.4, PW: 6, PH: 11, UP_ACC: 0.75, UP_MAX: -2.4,
    CRUMBLE_SHAKE: 24, CRUMBLE_GONE: 140, CRYSTAL_RESPAWN: 150
  };

  // ---------- sala ----------
  function makeRoom(def) {
    const grid = def.map.map(r => r.split(''));
    const room = {
      def, grid, w: def.map[0].length, h: def.map.length, t: 0, open: true, seals: [], order: def.order || null, prog: 0, tog: false, tp: false, tz: 0, keys: 0, bells: [], keyo: [], doors: [], doorOf: {}, plates: [], rotors: def.rotors || [], winds: (def.winds || []), movers: (def.movers || []).map(m => ({ ...m, px: m.x * T, py: m.y * T })), exit: def.exit, dark: !!def.dark,
      spawn: { x: 16, y: 16 }, crumbles: {}, springs: [], crystals: [], words: [],
      enemies: [], npcs: [], lamps: []
    };
    for (let ty = 0; ty < room.h; ty++) for (let tx = 0; tx < room.w; tx++) {
      const c = grid[ty][tx], px = tx * T, py = ty * T;
      if (c === 'P') { room.spawn = { x: px + 1, y: py + T - K.PH }; grid[ty][tx] = '.'; }
      else if (c === 'C') room.crumbles[tx + ',' + ty] = { tx, ty, state: 0, t: 0 };
      else if (c === 'S') { room.springs.push({ x: px, y: py + 4, w: 8, h: 4, t: 0 }); grid[ty][tx] = '.'; }
      else if (c === 'D') { room.crystals.push({ x: px + 1, y: py + 1, w: 6, h: 6, t: 0 }); grid[ty][tx] = '.'; }
      else if (c === '*') { room.words.push({ x: px + 1, y: py + 1, w: 6, h: 6, id: def.id + ':' + tx + ',' + ty, got: false }); grid[ty][tx] = '.'; }
      else if (c === 'E') { room.enemies.push({ kind: 'walker', x0: px + 1, y0: py + 1, x: px + 1, y: py + 1, w: 6, h: 7, dir: -1, alive: true, t: 0 }); grid[ty][tx] = '.'; }
      else if (c === 'F') { room.enemies.push({ kind: 'floater', x0: px + 1, y0: py + 1, x: px + 1, y: py + 1, w: 6, h: 6, dir: 1, alive: true, t: 0 }); grid[ty][tx] = '.'; }
      else if (c === 'N') { room.npcs.push({ x: px, y: py, n: room.npcs.length }); grid[ty][tx] = '.'; }
      else if (c === 'K') { room.seals.push({ x: px - 2, y: py - 2, w: 12, h: 12, lit: false }); room.open = false; grid[ty][tx] = '.'; }
      else if (c === 'T') { room.bells.push({ x: px - 1, y: py - 1, w: 10, h: 10, cd: 0 }); grid[ty][tx] = '.'; }
      else if (c === 'k') { room.keyo.push({ x: px, y: py, w: 8, h: 8, got: false }); grid[ty][tx] = '.'; }
      else if (c === 'Q') { room.plates.push({ x: px - 2, y: py + 5, w: 12, h: 3, t: 0 }); grid[ty][tx] = '.'; }
      else if (c === 'H' && room.doorOf[tx + ',' + ty] === undefined) {           // porta = tiles H ligados
        const id = room.doors.length, q = [[tx, ty]]; room.doors.push({ open: false, x: tx, y: ty, x2: tx, y2: ty }); room.doorOf[tx + ',' + ty] = id;
        while (q.length) { const [x, y] = q.pop(), d = room.doors[id]; d.x = Math.min(d.x, x); d.y = Math.min(d.y, y); d.x2 = Math.max(d.x2, x); d.y2 = Math.max(d.y2, y);
          for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { const k = (x + a) + ',' + (y + b); if (grid[y + b] && grid[y + b][x + a] === 'H' && room.doorOf[k] === undefined) { room.doorOf[k] = id; q.push([x + a, y + b]); } } }
      }
      else if (c === 'o') { room.lamps.push({ x: px + 4, y: py + 4, lit: false, torch: true }); grid[ty][tx] = '.'; }
      else if (c === 'L') { room.lamps.push({ x: px + 4, y: py + 4, lit: false }); grid[ty][tx] = '.'; }
    }
    return room;
  }

  // plataformas móveis: posição é função pura do tempo da sala
  function moverPos(m, t) {
    const per = m.p, ph = ((t + (m.o || 0)) % per) / per, k = 0.5 - 0.5 * Math.cos(ph * 2 * Math.PI);
    return [Math.floor((m.x + (m.dx || 0) * k) * T + 0.5), Math.floor((m.y + (m.dy || 0) * k) * T + 0.5)];
  }
  const def0 = room => !!room.def.boss;
  function setMovers(room) { for (const m of room.movers) [m.px, m.py] = moverPos(m, room.t); }
  // brasas giratórias: posição também é função pura do tempo
  function rotorPos(r, i, t) {
    const a = ((t * (r.d || 1) / r.p) + i / r.n) * 2 * Math.PI;
    return [Math.floor(r.x * T + 4 + Math.cos(a) * r.r * T + 0.5), Math.floor(r.y * T + 4 + Math.sin(a) * r.r * T + 0.5)];
  }
  // progresso de quebra-cabeça guardado pelas lâmpadas
  function saveProg(room) { return { s: room.seals.map(q => q.lit), g: room.prog, o: room.open, k: room.keyo.map(q => q.got), n: room.keys, d: room.doors.map(q => q.open), tog: room.tog }; }
  function loadProg(room, v) { room.seals.forEach((q, i) => q.lit = v.s[i]); room.prog = v.g; room.open = v.o; room.keyo.forEach((q, i) => q.got = v.k[i]); room.keys = v.n; room.doors.forEach((q, i) => q.open = v.d[i]); room.tog = v.tog; }
  function resetRoomState(room) {
    room.prog = 0; room.tog = false; room.tp = false; room.tz = 0; room.keys = 0; room.bells.forEach(b => b.cd = 0); room.keyo.forEach(k => k.got = false); room.doors.forEach(d => d.open = false); room.plates.forEach(q => q.t = 0); room.seals.forEach(q => q.in = false);
    room.t = 0; setMovers(room); room.seals.forEach(s => s.lit = false); room.open = !room.seals.length && !def0(room);
    for (const k in room.crumbles) { room.crumbles[k].state = 0; room.crumbles[k].t = 0; }
    room.crystals.forEach(c => c.t = 0);
    room.springs.forEach(s => s.t = 0);
    room.enemies.forEach(e => { e.x = e.x0; e.y = e.y0; e.alive = true; e.dir = -1; e.t = 0; });
  }

  function tileAt(room, tx, ty) {
    if (ty < 0) { if (room.exit !== 'up') return '#'; ty = 0; }
    if (ty >= room.h) return '.';
    if (tx < 0) { if (room.exit !== 'left') return '#'; tx = 0; }
    if (tx >= room.w) { if (room.exit !== 'right') return '#'; tx = room.w - 1; }
    return room.grid[ty][tx];
  }
  function isSolidTile(room, tx, ty) {
    const c = tileAt(room, tx, ty);
    if (c === '#') return true;
    if (c === 'G') return !room.open;
    if (c === 'A') return !room.tog;
    if (c === 'B') return room.tog;
    if (c === 'Z') return room.tz <= 0;
    if (c === 'H') return !room.doors[room.doorOf[Math.max(0, Math.min(room.w - 1, tx)) + ',' + Math.max(0, Math.min(room.h - 1, ty))]].open;
    if (c === 'C') {
      const cr = room.crumbles[Math.max(0, Math.min(room.w - 1, tx)) + ',' + Math.max(0, Math.min(room.h - 1, ty))];
      return !cr || cr.state !== 2;
    }
    return false;
  }
  function solidRect(room, x, y, w, h) {
    const x0 = Math.floor(x / T), x1 = Math.floor((x + w - 1) / T);
    const y0 = Math.floor(y / T), y1 = Math.floor((y + h - 1) / T);
    for (let ty = y0; ty <= y1; ty++) for (let tx = x0; tx <= x1; tx++) if (isSolidTile(room, tx, ty)) return true;
    return false;
  }
  // plataforma de mão única logo abaixo dos pés?
  function oneWayBelow(room, x, y, w, h) {
    const by = y + h;
    for (const m of room.movers) if (by === m.py && x < m.px + m.w * T && x + w > m.px) return true;
    if (by % T !== 0) return false;
    const ty = by / T, x0 = Math.floor(x / T), x1 = Math.floor((x + w - 1) / T);
    for (let tx = x0; tx <= x1; tx++) if (tileAt(room, tx, ty) === '=') return true;
    return false;
  }

  // ---------- jogadora ----------
  function makePlayer(room) {
    return {
      x: room.spawn.x, y: room.spawn.y, rx: 0, ry: 0, vx: 0, vy: 0, facing: 1,
      dashes: 1, maxDashes: 1, dashT: 0, dx: 0, dy: 0, refillLock: 0,
      coyote: 0, jumpBuf: 0, wjForce: 0, wjDir: 0, stamina: K.STAMINA,
      climbing: false, onGround: false, pj: false, pd: false,
      dead: false, exited: false, w: K.PW, h: K.PH
    };
  }
  function onGround(room, p, holdDown) {
    if (p.vy < 0) return false;
    if (solidRect(room, p.x, p.y + 1, p.w, p.h)) return true;
    if (!holdDown && oneWayBelow(room, p.x, p.y, p.w, p.h)) return true;
    return false;
  }

  function moveX(room, p, amt, ev) {
    p.rx += amt; let m = Math.round(p.rx); p.rx -= m;
    const s = Math.sign(m);
    while (m !== 0) {
      if (!solidRect(room, p.x + s, p.y, p.w, p.h)) { p.x += s; m -= s; continue; }
      // correção de quina no dash horizontal: sobe até 3px
      let fixed = false;
      if (p.dashT > 0 && p.dy === 0) for (let k = 1; k <= 3; k++) if (!solidRect(room, p.x + s, p.y - k, p.w, p.h)) { p.y -= k; p.x += s; m -= s; fixed = true; break; }
      if (fixed) continue;
      p.vx = 0; p.rx = 0; break;
    }
  }
  function moveY(room, p, amt, holdDown, ev) {
    p.ry += amt; let m = Math.round(p.ry); p.ry -= m;
    const s = Math.sign(m);
    while (m !== 0) {
      const blocked = solidRect(room, p.x, p.y + s, p.w, p.h) || (s > 0 && !holdDown && oneWayBelow(room, p.x, p.y, p.w, p.h));
      if (!blocked) { p.y += s; m -= s; continue; }
      if (s < 0) { // correção de quina ao bater a cabeça
        let fixed = false;
        for (let k = 1; k <= 3 && !fixed; k++) for (const d of [-1, 1]) {
          if (!solidRect(room, p.x + d * k, p.y - 1, p.w, p.h) && !solidRect(room, p.x + d * k, p.y, p.w, p.h)) { p.x += d * k; fixed = true; break; }
        }
        if (fixed) continue;
        if (p.dashT > 0) p.dashT = 0;
      } else if (p.vy > 2.5 && p.dashT <= 0 && ev) ev.push('land');
      p.vy = 0; p.ry = 0; break;
    }
  }

  // input: {x,y,jump,dash,grab}
  function step(room, p, inp, ev) {
    ev = ev || [];
    if (p.dead || p.exited) return ev;
    room.t++;
    for (const m of room.movers) {
      const ox = m.px, oy = m.py, [nx, ny] = moverPos(m, room.t), feet = p.y + p.h;
      const over = p.x < ox + m.w * T && p.x + p.w > ox;
      const riding = over && feet === oy && p.vy >= 0 && p.dashT <= 0 && !p.climbing;
      m.px = nx; m.py = ny;
      if (riding) {
        const sx = Math.sign(nx - ox); for (let k = Math.abs(nx - ox); k > 0; k--) if (!solidRect(room, p.x + sx, p.y, p.w, p.h)) p.x += sx;
        const sy = Math.sign(ny - oy); for (let k = Math.abs(ny - oy); k > 0; k--) if (!solidRect(room, p.x, p.y + sy, p.w, p.h)) p.y += sy;
      } else if (p.vy >= 0 && ny < oy && feet <= oy && feet > ny && p.x < nx + m.w * T && p.x + p.w > nx && !solidRect(room, p.x, ny - p.h, p.w, p.h)) p.y = ny - p.h;
    }
    const jumpPressed = inp.jump && !p.pj, dashPressed = inp.dash && !p.pd;
    p.pj = inp.jump; p.pd = inp.dash;
    if (jumpPressed) p.jumpBuf = K.BUFFER; else if (p.jumpBuf > 0) p.jumpBuf--;
    const holdDown = inp.y > 0;
    const grounded = onGround(room, p, holdDown);
    p.onGround = grounded;
    if (p.refillLock > 0) p.refillLock--;
    if (grounded) {
      p.coyote = K.COYOTE; p.stamina = K.STAMINA;
      if (p.dashT <= 0 && p.refillLock <= 0 && p.dashes < p.maxDashes) { p.dashes = p.maxDashes; ev.push('refill'); }
    } else if (p.coyote > 0) p.coyote--;

    const wallR1 = solidRect(room, p.x + 1, p.y, p.w, p.h), wallL1 = solidRect(room, p.x - 1, p.y, p.w, p.h);
    const wallR2 = solidRect(room, p.x + 2, p.y, p.w, p.h), wallL2 = solidRect(room, p.x - 2, p.y, p.w, p.h);

    // ----- dash
    if (dashPressed && p.dashes > 0) {
      let dx = inp.x, dy = inp.y;
      if (!dx && !dy) dx = p.facing;
      if (dx && dy) { dx *= Math.SQRT1_2; dy *= Math.SQRT1_2; }
      p.dashes--; p.dashT = K.DASH_TIME; p.dx = dx; p.dy = dy;
      p.vx = dx * K.DASH_SPEED; p.vy = dy * K.DASH_SPEED;
      p.climbing = false; p.wjForce = 0; p.refillLock = 5;
      if (dx) p.facing = Math.sign(dx);
      ev.push('dash');
    }

    if (p.dashT > 0) {
      p.dashT--;
      p.vx = p.dx * K.DASH_SPEED; p.vy = p.dy * K.DASH_SPEED;
      // pulo durante dash no chão (super-pulo)
      if (p.jumpBuf > 0 && p.coyote > 0 && p.dy >= 0) {
        p.dashT = 0; p.vy = K.JUMP_V; p.vx = (p.dx ? Math.sign(p.dx) : 0) * 2.6; p.jumpBuf = 0; p.coyote = 0; ev.push('jump');
      } else if (p.dashT === 0) {
        p.vx = p.dx * K.DASH_END;
        if (p.dy < 0) p.vy = K.DASH_UP_END * (p.dx ? 0.8 : 1); else if (p.dy === 0) p.vy = 0;
      }
    } else {
      // ----- escalar (segurar)
      let cdir = 0;
      if (inp.grab && p.stamina > 0 && p.vy >= -1.2) {
        if (wallR1 && (p.facing === 1 || !wallL1)) cdir = 1;
        else if (wallL1) cdir = -1;
      }
      if (cdir && !grounded || (cdir && inp.y < 0)) {
        p.climbing = true; p.facing = cdir; p.vx = 0; p.wjForce = 0;
        if (inp.y < 0) {
          // chegou ao topo da parede? pulinho por cima
          if (!solidRect(room, p.x + cdir, p.y - 2, p.w, 3)) {
            p.vy = -2.4; p.climbing = false; p.wjForce = 7; p.wjDir = cdir; ev.push('hop');
          } else { p.vy = K.CLIMB_UP; p.stamina -= K.CLIMB_COST; }
        } else if (inp.y > 0) p.vy = K.CLIMB_DOWN;
        else { p.vy = 0; p.stamina -= K.HOLD_COST; }
        if (p.stamina <= 0) { p.climbing = false; ev.push('tired'); }
      } else p.climbing = false;

      if (!p.climbing) {
        let ix = inp.x;
        if (p.wjForce > 0) { ix = p.wjDir; p.wjForce--; }
        const target = ix * K.RUN_MAX;
        let acc = grounded ? (ix ? K.ACC_G : K.DEC_G) : (ix ? K.ACC_A : K.DEC_A);
        if (Math.abs(p.vx) > K.RUN_MAX && Math.sign(p.vx) === ix) acc = 0.06;
        if (p.vx < target) p.vx = Math.min(target, p.vx + acc); else if (p.vx > target) p.vx = Math.max(target, p.vx - acc);
        if (ix) p.facing = ix;
        let g = K.GRAV;
        if (!inp.jump && p.vy < 0) g *= K.SHORT_MULT; else if (inp.jump && Math.abs(p.vy) < K.APEX) g *= 0.5;
        let maxF = holdDown ? K.FAST_FALL : K.MAX_FALL;
        if (!grounded && p.vy > 0 && ((inp.x > 0 && wallR1) || (inp.x < 0 && wallL1))) maxF = K.WALL_SLIDE;
        p.vy += g; if (p.vy > maxF) p.vy = Math.max(maxF, p.vy - 0.4);
      }
    }

    // ----- pulos
    if (p.jumpBuf > 0 && p.dashT <= 0) {
      if (p.coyote > 0) {
        p.vy = K.JUMP_V; p.vx += inp.x * 0.3; p.jumpBuf = 0; p.coyote = 0; p.climbing = false; ev.push('jump');
      } else if (wallR2 || wallL2) {
        const away = wallR2 && (!wallL2 || p.facing === 1) ? -1 : 1;
        if (p.climbing && inp.x !== away && p.stamina > 0) {
          p.vy = K.JUMP_V; p.stamina -= K.CJ_COST; p.climbing = false; ev.push('jump');
        } else {
          p.vx = away * K.WJ_X; p.vy = K.WJ_Y; p.wjForce = K.WJ_FORCE; p.wjDir = away; p.facing = away; p.climbing = false; ev.push('walljump');
        }
        p.jumpBuf = 0;
      }
    }

    let push = 0;
    if (p.dashT <= 0 && !p.climbing) for (const w of room.winds) {
      if (p.x + 3 < w.x * T || p.x + 3 >= (w.x + w.w) * T || p.y + 6 < w.y * T || p.y + 6 >= (w.y + w.h) * T) continue;
      if (w.up) { if (p.vy > K.UP_MAX) p.vy = Math.max(K.UP_MAX, p.vy - K.UP_ACC); }
      else push += w.fx;
    }
    moveX(room, p, p.vx + push, ev);
    moveY(room, p, p.vy, holdDown, ev);

    // ----- perigos e saídas
    hazards(room, p, ev);
    if (p.y > room.h * T + 4) { p.dead = true; ev.push('die'); }
    if (room.exit === 'right' && p.x > room.w * T - 2) p.exited = true;
    if (room.exit === 'left' && p.x + p.w < 2) p.exited = true;
    if (room.exit === 'up' && p.y + p.h < 2) p.exited = true;
    return ev;
  }

  function overlap(a, b) { return a.x < b.x + b.w && a.x + a.w > b.x && a.y < b.y + b.h && a.y + a.h > b.y; }

  function hazards(room, p, ev) {
    const x0 = Math.floor(p.x / T), x1 = Math.floor((p.x + p.w - 1) / T);
    const y0 = Math.floor(p.y / T), y1 = Math.floor((p.y + p.h - 1) / T);
    for (let ty = y0; ty <= y1; ty++) for (let tx = x0; tx <= x1; tx++) {
      if (ty < 0 || ty >= room.h || tx < 0 || tx >= room.w) continue;
      const c = room.grid[ty][tx], px = tx * T, py = ty * T;
      let box = null, ok = false;
      if (c === '^') { box = { x: px, y: py + 5, w: 8, h: 3 }; ok = p.vy >= 0; }
      else if (c === 'v') { box = { x: px, y: py, w: 8, h: 3 }; ok = p.vy <= 0; }
      else if (c === '<') { box = { x: px + 5, y: py, w: 3, h: 8 }; ok = p.vx >= 0; }
      else if (c === '>') { box = { x: px, y: py, w: 3, h: 8 }; ok = p.vx <= 0; }
      if (box && MARGIN) box = { x: box.x - MARGIN, y: box.y - MARGIN, w: box.w + 2 * MARGIN, h: box.h + 2 * MARGIN };
      if (box && ok && overlap(p, box)) { p.dead = true; ev.push('die'); return; }
    }
  }

  // objetos interativos (molas, cristais, blocos que desmoronam). enemies=false no solver.
  function stepObjects(room, p, ev, withEnemies) {
    for (const s of room.springs) {
      if (s.t > 0) s.t--;
      if (p.vy >= 0 && overlap(p, s)) {
        p.vy = K.SPRING; p.dashT = 0; p.dashes = p.maxDashes; p.stamina = K.STAMINA; p.coyote = 0; p.climbing = false; p.wjForce = 0; p.ry = 0;
        s.t = 10; ev.push('spring');
      }
    }
    for (const c of room.crystals) {
      if (c.t > 0) { c.t--; continue; }
      if (p.dashes < p.maxDashes && overlap(p, c)) { p.dashes = p.maxDashes; p.stamina = K.STAMINA; c.t = K.CRYSTAL_RESPAWN; ev.push('crystal'); }
    }
    for (const k in room.crumbles) {
      const cr = room.crumbles[k], box = { x: cr.tx * T, y: cr.ty * T, w: T, h: T };
      if (cr.state === 0) {
        const feet = { x: p.x, y: p.y + p.h, w: p.w, h: 1 };
        const side = { x: p.x - 1, y: p.y, w: p.w + 2, h: p.h };
        if (overlap(feet, box) || (p.climbing && overlap(side, box))) { cr.state = 1; cr.t = K.CRUMBLE_SHAKE; ev.push('crumble'); }
      } else if (cr.state === 1) { if (--cr.t <= 0) { cr.state = 2; cr.t = K.CRUMBLE_GONE; } }
      else if (cr.state === 2) { if (--cr.t <= 0) { if (!overlap(p, box)) cr.state = 0; else cr.t = 1; } }
    }
    if (!room.open) {
      let all = true;
      room.seals.forEach((q, i) => {
        const o = overlap(p, q);
        if (o && !q.lit && !q.in) {
          if (!room.order || room.order[room.prog] === i) { q.lit = true; room.prog++; ev.push('seal'); }
          else { room.seals.forEach(z => z.lit = false); room.prog = 0; ev.push('wrong'); }
        }
        q.in = o;
      });
      for (const q of room.seals) if (!q.lit) all = false;
      if (all && !room.def.boss) { room.open = true; ev.push('gate'); }
    }
    for (const k of room.keyo) if (!k.got && overlap(p, k)) { k.got = true; room.keys++; ev.push('key'); }
    if (room.keys > 0) for (const d of room.doors) if (!d.open && overlap({ x: p.x - 2, y: p.y - 2, w: p.w + 4, h: p.h + 4 }, { x: d.x * T, y: d.y * T, w: (d.x2 - d.x + 1) * T, h: (d.y2 - d.y + 1) * T })) { d.open = true; room.keys--; ev.push('door'); if (room.keys <= 0) break; }
    for (const b of room.bells) {
      if (b.cd > 0) { b.cd--; continue; }
      if (p.dashT > 0 && overlap(p, b)) { b.cd = 24; room.tp = !room.tp; p.dashes = p.maxDashes; p.stamina = K.STAMINA; ev.push('bell'); }
    }
    if (room.tp && !inTiles(room, p, room.tog ? 'A' : 'B')) { room.tp = false; room.tog = !room.tog; ev.push('swap'); }
    if (room.tz > 0) { room.tz--; if (room.tz === 0) { if (inTiles(room, p, 'Z')) room.tz = 1; else ev.push('shut'); } }
    for (const q of room.plates) { if (q.t > 0) q.t--; if (p.vy >= 0 && overlap(p, q)) { if (q.t === 0) ev.push('plate'); q.t = 6; room.tz = room.def.tz || 180; } }
    for (const r of room.rotors) for (let i = 0; i < r.n; i++) {
      const [bx, by] = rotorPos(r, i, room.t);
      if (!p.dead && overlap(p, { x: bx - 3 - MARGIN, y: by - 3 - MARGIN, w: 7 + 2 * MARGIN, h: 7 + 2 * MARGIN })) { p.dead = true; ev.push('die'); }
    }
    for (const w of room.words) if (!w.got && overlap(p, w)) { w.got = true; ev.push('word:' + w.id); }
    if (withEnemies) stepEnemies(room, p, ev);
  }

  function inTiles(room, p, ch) {
    for (let ty = Math.floor(p.y / T); ty <= Math.floor((p.y + p.h - 1) / T); ty++) for (let tx = Math.floor(p.x / T); tx <= Math.floor((p.x + p.w - 1) / T); tx++) if (tileAt(room, tx, ty) === ch) return true;
    return false;
  }
  function stepEnemies(room, p, ev) {
    for (const e of room.enemies) {
      if (!e.alive) continue;
      e.t++;
      if (e.kind === 'walker') {
        const nx = e.x + e.dir * 0.5;
        const ahead = e.dir > 0 ? nx + e.w : nx - 1;
        const wall = isSolidTile(room, Math.floor(ahead / T), Math.floor((e.y + 3) / T));
        const floor = isSolidTile(room, Math.floor(ahead / T), Math.floor((e.y + e.h + 2) / T));
        if (wall || !floor) e.dir *= -1; else e.x = nx;
      } else {
        // sussurro: persegue devagar
        const dx = (p.x + 3) - (e.x + 3), dy = (p.y + 4) - (e.y + 3), d = Math.hypot(dx, dy) || 1;
        const sp = d < 120 ? 0.42 : 0.15;
        e.x += dx / d * sp; e.y += dy / d * sp + Math.sin(e.t / 15) * 0.2;
      }
      if (overlap(p, e)) {
        if (p.dashT > 0) { e.alive = false; p.dashes = p.maxDashes; p.dashT = 0; p.vy = -2.6; p.stamina = K.STAMINA; ev.push('free:' + e.x + ',' + e.y); }
        else if (!p.dead) { p.dead = true; ev.push('die'); }
      }
    }
  }

  const api = { setMargin(m) { MARGIN = m; }, setMovers, saveProg, loadProg, rotorPos, T, COLS, ROWS, K, makeRoom, resetRoomState, makePlayer, step, stepObjects, solidRect, isSolidTile, tileAt, overlap };
  if (typeof module !== 'undefined' && module.exports) module.exports = api; else root.Phys = api;
})(typeof window !== 'undefined' ? window : globalThis);
