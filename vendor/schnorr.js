// Чистый JS: SHA-256 + подпись Schnorr (BIP-340) для Nostr. Работает на HTTP и HTTPS.
(function () {
  const K = [
    0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
    0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
    0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
    0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
    0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
    0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
    0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
    0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2
  ];
  const rotr = (x, n) => ((x >>> n) | (x << (32 - n))) >>> 0;

  function sha256Bytes(bytes) {
    const l = bytes.length;
    const bitLenHi = Math.floor(l / 0x20000000);
    const bitLenLo = (l << 3) >>> 0;
    const total = (((l + 9 + 63) >> 6) << 6);
    const buf = new Uint8Array(total);
    buf.set(bytes);
    buf[l] = 0x80;
    const dv = new DataView(buf.buffer);
    dv.setUint32(total - 8, bitLenHi, false);
    dv.setUint32(total - 4, bitLenLo, false);
    const H = [0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19];
    const w = new Uint32Array(64);
    for (let off = 0; off < total; off += 64) {
      for (let i = 0; i < 16; i++) w[i] = dv.getUint32(off + i * 4, false);
      for (let i = 16; i < 64; i++) {
        const s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >>> 3);
        const s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >>> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) >>> 0;
      }
      let [a, b, c, d, e, f, g, h] = H;
      for (let i = 0; i < 64; i++) {
        const S1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
        const ch = (e & f) ^ (~e & g);
        const t1 = (h + S1 + ch + K[i] + w[i]) >>> 0;
        const S0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
        const maj = (a & b) ^ (a & c) ^ (b & c);
        const t2 = (S0 + maj) >>> 0;
        h = g; g = f; f = e; e = (d + t1) >>> 0;
        d = c; c = b; b = a; a = (t1 + t2) >>> 0;
      }
      H[0] = (H[0] + a) >>> 0; H[1] = (H[1] + b) >>> 0;
      H[2] = (H[2] + c) >>> 0; H[3] = (H[3] + d) >>> 0;
      H[4] = (H[4] + e) >>> 0; H[5] = (H[5] + f) >>> 0;
      H[6] = (H[6] + g) >>> 0; H[7] = (H[7] + h) >>> 0;
    }
    const out = new Uint8Array(32);
    const od = new DataView(out.buffer);
    for (let i = 0; i < 8; i++) od.setUint32(i * 4, H[i], false);
    return out;
  }

  const utf8 = s => new TextEncoder().encode(s);
  const hex = b => Array.from(b).map(x => x.toString(16).padStart(2, '0')).join('');
  const fromHex = h => {
    const u = new Uint8Array(h.length >> 1);
    for (let i = 0; i < u.length; i++) u[i] = parseInt(h.substr(i * 2, 2), 16);
    return u;
  };
  const bytesToBig = b => BigInt('0x' + hex(b));
  const bigTo32 = n => {
    let s = n.toString(16);
    s = s.padStart(64, '0');
    return fromHex(s);
  };

  function taggedHash(tag, data) {
    const t = sha256Bytes(utf8(tag));
    const all = new Uint8Array(64 + data.length);
    all.set(t, 0); all.set(t, 32); all.set(data, 64);
    return sha256Bytes(all);
  }

  const P = (1n << 256n) - (1n << 32n) - 977n;
  const N = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141n;
  const G = [
    0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798n,
    0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8n
  ];
  const mod = (a, m) => { const r = a % m; return r >= 0n ? r : r + m; };
  function powMod(a, e, m) {
    a = mod(a, m); let r = 1n;
    while (e > 0n) {
      if (e & 1n) r = mod(r * a, m);
      a = mod(a * a, m); e >>= 1n;
    }
    return r;
  }
  function add(A, B) {
    if (!A) return B;
    if (!B) return A;
    let [x1, y1] = A, [x2, y2] = B;
    if (x1 === x2 && mod(y1 + y2, P) === 0n) return null;
    const lam = x1 === x2
      ? mod(3n * x1 * x1 * powMod(2n * y1, P - 2n, P), P)
      : mod((y2 - y1) * powMod(mod(x2 - x1, P), P - 2n, P), P);
    const x3 = mod(lam * lam - x1 - x2, P);
    const y3 = mod(lam * (x1 - x3) - y1, P);
    return [x3, y3];
  }
  function mul(k, p) {
    p = p || G; let r = null, q = p;
    while (k > 0n) {
      if (k & 1n) r = add(r, q);
      q = add(q, q); k >>= 1n;
    }
    return r;
  }

  function makeSecret() {
    const u = new Uint8Array(32);
    (window.crypto || {}).getRandomValues
      ? crypto.getRandomValues(u)
      : u.forEach((_, i) => u[i] = Math.floor(Math.random() * 256));
    let d = bytesToBig(u) % N;
    if (d === 0n) d = 1n;
    return hex(bigTo32(d));
  }

  function pubFromSec(skHex) {
    return hex(bigTo32(mul(bytesToBig(fromHex(skHex)))[0]));
  }

  function signEvent(ev, skHex) {
    const d0 = bytesToBig(fromHex(skHex));
    const Pp = mul(d0);
    const d = (Pp[1] & 1n) === 0n ? d0 : N - d0;
    const px = bigTo32(Pp[0]);
    const pub = hex(px);
    const created = Math.floor(Date.now() / 1000);
    const body = [0, pub, created, ev.kind, ev.tags, ev.content];
    const ser = JSON.stringify(body);
    const idBytes = sha256Bytes(utf8(ser));
    const aux = new Uint8Array(32);
    (crypto.getRandomValues ? crypto.getRandomValues(aux) : null);
    const t = taggedHash('BIP0340/aux', bigTo32(d));
    const t2 = new Uint8Array(32);
    for (let i = 0; i < 32; i++) t2[i] = t[i] ^ aux[i];
    const nonceIn = new Uint8Array(32 + 32 + 32);
    nonceIn.set(t2, 0); nonceIn.set(px, 32); nonceIn.set(idBytes, 64);
    const k0 = bytesToBig(taggedHash('BIP0340/nonce', nonceIn)) % N;
    const R = mul(k0);
    const k = (R[1] & 1n) === 0n ? k0 : N - k0;
    const rx = bigTo32(R[0]);
    const chIn = new Uint8Array(96);
    chIn.set(rx, 0); chIn.set(px, 32); chIn.set(idBytes, 64);
    const e = bytesToBig(taggedHash('BIP0340/challenge', chIn)) % N;
    const sig = hex(rx) + hex(bigTo32(mod(k + e * d, N)));
    return { id: hex(idBytes), pubkey: pub, created_at: created, kind: ev.kind, tags: ev.tags, content: ev.content, sig };
  }

  function liftX(xBig) {
    if (xBig >= P) return null;
    const y2 = mod(mod(xBig * xBig, P) * xBig + 7n, P);
    let y = powMod(y2, (P + 1n) / 4n, P);
    if (mod(y * y, P) !== y2) return null;
    if (y & 1n) y = P - y;
    return [xBig, y];
  }

  function verifyEvent(ev) {
    try {
      if (!ev || typeof ev !== 'object') return false;
      if (typeof ev.pubkey !== 'string' || ev.pubkey.length !== 64) return false;
      if (typeof ev.sig !== 'string' || ev.sig.length !== 128 || typeof ev.id !== 'string' || ev.id.length !== 64) return false;
      const ser = JSON.stringify([0, ev.pubkey, ev.created_at, ev.kind, ev.tags, ev.content]);
      const idHex = hex(sha256Bytes(utf8(ser)));
      if (idHex !== ev.id) return false;
      const rx = bytesToBig(fromHex(ev.sig.slice(0, 64)));
      const s = bytesToBig(fromHex(ev.sig.slice(64)));
      if (rx >= P || s >= N) return false;
      const Pp = liftX(bytesToBig(fromHex(ev.pubkey)));
      if (!Pp) return false;
      const e = bytesToBig(taggedHash('BIP0340/challenge', fromHex(ev.sig.slice(0, 64) + ev.pubkey + ev.id))) % N;
      const R = add(mul(s), mul(mod(N - e, N), Pp));
      if (!R) return false;
      return (R[1] & 1n) === 0n && R[0] === rx;
    } catch (e) { return false; }
  }

  window.NostrCrypto = { sha256Hex: s => hex(sha256Bytes(utf8(s))), makeSecret, pubFromSec, signEvent, verifyEvent };
})();
