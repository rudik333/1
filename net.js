// Связь телек <-> телефоны без своего сервера:
// 1) WebRTC DataChannel через Trystero (трекер wss://tracker.openwebtorrent.com)
// 2) Резервный канал: публичные Nostr-релеи (wss:// на 443 порту), сообщения подписаны BIP-340.
// Сообщения идут сразу по обоим каналам при вещании хоста и дедуплицируются по mid.
(function () {
  const RELAYS = [
    'wss://nos.lol',
    'wss://relay.snort.social',
    'wss://relay.primal.net',
    'wss://nostr.mom',
    'wss://offchain.pub',
    'wss://relay.damus.io'
  ];

  function rid(n) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    let s = '';
    for (let i = 0; i < (n || 10); i++) s += chars[Math.floor(Math.random() * chars.length)];
    return s;
  }

  class NostrBus {
    constructor(topicTag, onText, onStatus) {
      this.tag = topicTag;
      this.onText = onText;
      this.onStatus = onStatus;
      this.sk = localStorage.getItem('nyq_nostr_sk');
      if (!this.sk || !/^[0-9a-f]{64}$/.test(this.sk)) {
        this.sk = window.NostrCrypto.makeSecret();
        try { localStorage.setItem('nyq_nostr_sk', this.sk); } catch (e) {}
      }
      this.conns = RELAYS.map(url => ({ url, ws: null, open: false, authId: null, okCount: 0, retry: 2000, closed: false }));
      this.subId = 's' + rid(8);
      this.seenIds = new Set();
      this.stopped = false;
      this.conns.forEach(c => this._connect(c));
    }

    _connect(c) {
      if (this.stopped) return;
      let ws;
      try { ws = new WebSocket(c.url); } catch (e) { this._schedule(c); return; }
      c.ws = ws;
      c.open = false;
      ws.onopen = () => {
        c.open = true; c.retry = 2000;
        this._sub(c);
        this._report();
      };
      ws.onmessage = e => {
        let m;
        try { m = JSON.parse(e.data); } catch (err) { return; }
        if (!Array.isArray(m)) return;
        if (m[0] === 'AUTH' && typeof m[1] === 'string') {
          const aev = window.NostrCrypto.signEvent({
            kind: 22242,
            tags: [['relay', c.url], ['challenge', m[1]]],
            content: ''
          }, this.sk);
          c.authId = aev.id;
          if (ws.readyState === 1) ws.send(JSON.stringify(['AUTH', aev]));
        } else if (m[0] === 'OK') {
          if (m[2] === true) {
            if (m[1] === c.authId) {
              c.okCount++;
              this._sub(c); // переподписка после авторизации
            }
          }
        } else if (m[0] === 'EVENT' && m[1] === this.subId) {
          const ev = m[2];
          if (!ev || typeof ev.content !== 'string') return;
          if (this.seenIds.has(ev.id)) return;
          if (ev.created_at && Math.abs(Date.now() / 1000 - ev.created_at) > 900) return;
          if (!window.NostrCrypto.verifyEvent(ev)) return;
          this.seenIds.add(ev.id);
          if (this.seenIds.size > 4000) {
            const first = this.seenIds.values().next().value;
            this.seenIds.delete(first);
          }
          this.onText(ev.content, ev.pubkey);
        }
      };
      ws.onclose = () => { c.open = false; this._schedule(c); this._report(); };
      ws.onerror = () => { try { ws.close(); } catch (e) {} };
    }

    _schedule(c) {
      if (this.stopped) return;
      setTimeout(() => this._connect(c), c.retry + Math.floor(Math.random() * 700));
      c.retry = Math.min(c.retry * 1.7, 30000);
    }

    _sub(c) {
      if (c.ws && c.ws.readyState === 1) {
        try {
          c.ws.send(JSON.stringify(['REQ', this.subId, { kinds: [20000], '#t': [this.tag], limit: 0 }]));
        } catch (e) {}
      }
    }

    send(text) {
      let sent = 0;
      const ev = window.NostrCrypto.signEvent({
        kind: 20000,
        tags: [['t', this.tag]],
        content: text
      }, this.sk);
      const raw = JSON.stringify(['EVENT', ev]);
      for (const c of this.conns) {
        if (c.ws && c.ws.readyState === 1) {
          try { c.ws.send(raw); sent++; } catch (e) {}
        }
      }
      this._report();
      return sent;
    }

    _report() {
      const open = this.conns.filter(c => c.open).length;
      if (this.onStatus) this.onStatus(open, this.conns.length);
    }

    close() {
      this.stopped = true;
      this.conns.forEach(c => { try { c.ws && c.ws.close(); } catch (e) {} });
    }
  }

  window.createBus = function (opts) {
    // opts: {room, isHost, clientId, onMessage(env), onStatus(st)}
    const roomCode = String(opts.room).toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 8) || 'NY2027';
    const clientId = opts.clientId || rid(12);
    const midPrefix = rid(6);
    let midCounter = 0;
    const seen = new Set();
    const seenList = [];
    let rtcPeers = {};      // app clientId -> Trystero peerId (для адресной отправки)
    let lastRtcFrom = {};   // app clientId -> ts
    let hostPeerId = null;  // clientId хоста (для телефона)
    let hostRtcPeer = null; // Trystero peerId хоста
    let pinnedHostFrom = null;   // clientId доверенного хоста (для клиентов)
    let pinnedHostPub = null;    // pubkey хоста в Nostr (для клиентов)
    let room = null;
    let sendRtc = null;
    let getRtc = null;

    const status = { rtcConnected: 0, nostrOpen: 0, nostrTotal: RELAYS.length, hostSeenAt: 0 };
    const report = () => { if (opts.onStatus) opts.onStatus(Object.assign({}, status)); };

    const nostr = new NostrBus('nyq2027_' + roomCode, (text, pubkey) => {
      let env;
      try { env = JSON.parse(text); } catch (e) { return; }
      handleEnv(env, 'nostr', null, pubkey);
    }, open => {
      status.nostrOpen = open;
      report();
    });

    function dedupe(mid) {
      if (!mid || seen.has(mid)) return false;
      seen.add(mid);
      seenList.push(mid);
      if (seenList.length > 5000) {
        const old = seenList.splice(0, 1500);
        old.forEach(x => seen.delete(x));
      }
      return true;
    }

    function handleEnv(env, via, trysteroPeerId, pubkey) {
      if (!env || typeof env !== 'object' || !env.body) return;
      if (env.to && env.to !== clientId) return;
      if (env.from === clientId) return;

      // Закрепляем хоста для телефонов, чтобы чужой участник не мог разослать поддельный state/tick
      if (!opts.isHost && env.isHost) {
        if (!pinnedHostFrom) {
          pinnedHostFrom = env.from;
          pinnedHostPub = pubkey || null;
        } else if (env.from !== pinnedHostFrom || (via === 'nostr' && pinnedHostPub && pubkey !== pinnedHostPub)) {
          return;
        }
      } else if (!opts.isHost && !env.isHost && !env.to) {
        // Телефону от других телефонов сообщения не нужны
        return;
      }

      if (!dedupe(env.mid)) return;

      if (via === 'rtc' && env.from) {
        lastRtcFrom[env.from] = Date.now();
        if (trysteroPeerId) rtcPeers[env.from] = trysteroPeerId;
      }
      if (env.isHost) {
        status.hostSeenAt = Date.now();
        if (via === 'rtc' && trysteroPeerId) {
          hostRtcPeer = trysteroPeerId;
          hostPeerId = env.from;
        }
      }
      if (env.toHost && via === 'rtc' && trysteroPeerId) {
        rtcPeers[env.from] = trysteroPeerId;
      }
      opts.onMessage(env.body, { from: env.from, via, trysteroPeerId: trysteroPeerId || null });
    }

    function makeEnv(body, to, toHost) {
      midCounter++;
      return { mid: midPrefix + '_' + Date.now().toString(36) + '_' + midCounter, from: clientId, to: to || null, toHost: !!toHost, isHost: !!opts.isHost, body };
    }

    function sendRtcSafe(msg, targetPeer) {
      if (!sendRtc) return false;
      try {
        if (targetPeer) {
          const all = room ? room.getPeers() : {};
          if (all[targetPeer]) { const p = sendRtc(msg, targetPeer); if (p && p.catch) p.catch(() => {}); return true; }
          return false;
        }
        const p2 = sendRtc(msg);
        if (p2 && p2.catch) p2.catch(() => {});
        return true;
      } catch (e) { return false; }
    }

    // Инициализация Trystero
    try {
      room = window.TrysteroTorrent.joinRoom({
        appId: 'nyquiz-p2p-2027',
        relayUrls: ['wss://tracker.openwebtorrent.com'],
        rtcConfig: {
          iceServers: [
            { urls: 'stun:stun.l.google.com:19302' },
            { urls: 'stun:stun1.l.google.com:19302' },
            { urls: 'stun:stun.cloudflare.com:3478' }
          ]
        }
      }, 'quiz-' + roomCode);
      [sendRtc, getRtc] = room.makeAction('m');
      getRtc((env, peerId) => handleEnv(env, 'rtc', peerId));
      room.onPeerJoin(peerId => {
        status.rtcConnected = Object.keys(room.getPeers()).length;
        report();
        if (opts.onRtcJoin) opts.onRtcJoin(peerId);
      });
      room.onPeerLeave(peerId => {
        status.rtcConnected = Object.keys(room.getPeers()).length;
        for (const k of Object.keys(rtcPeers)) {
          if (rtcPeers[k] === peerId) { delete rtcPeers[k]; delete lastRtcFrom[k]; }
        }
        if (hostRtcPeer === peerId) hostRtcPeer = null;
        report();
        if (opts.onPeerLeave) opts.onPeerLeave(peerId);
      });
    } catch (e) {
      console.warn('Trystero init error, работаем через Nostr:', e);
    }

    // Проверка живости хоста по RTC: если давно нет сообщений по RTC, телефон шлёт и в Nostr
    function isRtcToHostAlive() {
      if (!hostRtcPeer) return false;
      const peers = room ? room.getPeers() : {};
      if (!peers[hostRtcPeer]) return false;
      // RTC считаем живым, если получали от хоста по RTC за последние 15 сек
      for (const k of Object.keys(lastRtcFrom)) {
        if (k === hostPeerId && Date.now() - lastRtcFrom[k] < 15000) return true;
      }
      return false;
    }

    const api = {
      clientId,
      roomCode,
      // Хост: разослать всем (по RTC, и по Nostr если opts.nostr !== false)
      broadcast(body, o) {
        const env = makeEnv(body, null, false);
        const raw = JSON.stringify(env);
        sendRtcSafe(env, null);
        if (!o || o.nostr !== false) nostr.send(raw);
      },
      // Быстрая рассылка (тики таймера): по WebRTC, а если RTC-пиров нет — по Nostr
      broadcastFast(body) {
        const peers = room ? Object.keys(room.getPeers()) : [];
        if (peers.length) {
          sendRtcSafe(makeEnv(body, null, false), null);
        } else {
          nostr.send(JSON.stringify(makeEnv(body, null, false)));
        }
      },
      // Хост: конкретному игроку
      sendTo(targetClientId, body) {
        const env = makeEnv(body, targetClientId, false);
        const raw = JSON.stringify(env);
        const tp = rtcPeers[targetClientId];
        let okRtc = false;
        if (tp) okRtc = sendRtcSafe(env, tp);
        if (!okRtc) nostr.send(raw);
      },
      // Телефон: хосту
      sendToHost(body) {
        const env = makeEnv(body, null, true);
        const raw = JSON.stringify(env);
        let sentRtc = false;
        if (hostRtcPeer) sentRtc = sendRtcSafe(env, hostRtcPeer);
        if (!sentRtc || !isRtcToHostAlive()) nostr.send(raw);
      },
      // Прямая отправка на новый Trystero-пир (до того как узнали его clientId)
      sendToPeer(peerId, body) {
        const env = makeEnv(body, null, true);
        sendRtcSafe(env, peerId);
      },
      getStatus: () => Object.assign({}, status),
      leave() {
        nostr.close();
        if (room) { try { room.leave(); } catch (e) {} }
      }
    };
    return api;
  };
})();
