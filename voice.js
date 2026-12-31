// Звуки и озвучка (без ИИ в самой игре — только воспроизведение готовых MP3 ElevenLabs
// и, по желанию, озвучка по API ElevenLabs на телеке + запасной голос браузера).
(function () {
  let ctx = null;
  let masterGain = null;
  let currentAudio = null;
  let currentBlobUrl = null;
  let sfxOn = localStorage.getItem('nyq_sfx') !== '0';
  // Режим голоса: 'mp3' = только ElevenLabs MP3 (из audio/ или кэша), 'tts' = + голос браузера если нет MP3, 'off' = без голоса
  let voiceMode = localStorage.getItem('nyq_vmode') || 'mp3';
  const memCache = new Map();
  let dbPromise = null;

  function ac() {
    if (!ctx) {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return null;
      ctx = new AC();
      masterGain = ctx.createGain();
      masterGain.gain.value = 0.55;
      masterGain.connect(ctx.destination);
    }
    if (ctx.state === 'suspended') ctx.resume().catch(() => {});
    return ctx;
  }

  function tone(freq, start, dur, type, vol, endFreq) {
    const c = ac();
    if (!c || !sfxOn) return;
    const t0 = c.currentTime + start;
    const o = c.createOscillator();
    const g = c.createGain();
    o.type = type || 'sine';
    o.frequency.setValueAtTime(freq, t0);
    if (endFreq) o.frequency.exponentialRampToValueAtTime(endFreq, t0 + dur);
    g.gain.setValueAtTime(0.0001, t0);
    g.gain.linearRampToValueAtTime(vol || 0.4, t0 + Math.min(0.02, dur / 4));
    g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
    o.connect(g);
    g.connect(masterGain);
    o.start(t0);
    o.stop(t0 + dur + 0.05);
  }

  const SFX = {
    click: () => tone(880, 0, 0.08, 'triangle', 0.3),
    join: () => { tone(660, 0, 0.12, 'sine', 0.35); tone(990, 0.09, 0.2, 'sine', 0.35); },
    lobby: () => { [523, 659, 784, 1046].forEach((f, i) => tone(f, i * 0.11, 0.35, 'triangle', 0.3)); },
    start: () => {
      [392, 523, 659, 784, 659, 784, 1046].forEach((f, i) => tone(f, i * 0.12, i === 6 ? 0.6 : 0.16, 'triangle', 0.42));
      [262, 330, 392].forEach((f, i) => tone(f, i * 0.12, 0.5, 'sine', 0.2));
    },
    buzz: () => {
      tone(880, 0, 0.14, 'square', 0.25, 1240);
      tone(1320, 0.12, 0.38, 'triangle', 0.45);
      tone(1760, 0.12, 0.35, 'sine', 0.3);
    },
    correct: () => {
      [523.25, 659.25, 783.99, 1046.5].forEach((f, i) => tone(f, i * 0.085, i === 3 ? 0.5 : 0.14, 'triangle', 0.45));
    },
    wrong: () => {
      tone(220, 0, 0.24, 'sawtooth', 0.3, 190);
      tone(185, 0.24, 0.42, 'sawtooth', 0.3, 130);
    },
    tick: () => tone(1100, 0, 0.05, 'sine', 0.25),
    timeout: () => { tone(660, 0, 0.2, 'triangle', 0.35); tone(440, 0.2, 0.45, 'triangle', 0.35, 330); },
    streak: () => { [523, 659, 784, 1046, 1318].forEach((f, i) => tone(f, i * 0.07, 0.22, 'triangle', 0.38)); },
    win: () => {
      const notes = [523, 659, 784, 1046, 784, 1046, 1318, 1046, 1568];
      notes.forEach((f, i) => tone(f, i * 0.14, i === notes.length - 1 ? 0.9 : 0.2, 'triangle', 0.45));
      [261, 330, 392, 523].forEach(f => tone(f, 1.3, 1.2, 'sine', 0.22));
    }
  };

  // ---------- IndexedDB кэш MP3 ----------
  function openDb() {
    if (dbPromise) return dbPromise;
    dbPromise = new Promise(resolve => {
      try {
        const req = indexedDB.open('nyq-voice-cache', 1);
        req.onupgradeneeded = () => {
          if (!req.result.objectStoreNames.contains('mp3')) req.result.createObjectStore('mp3');
        };
        req.onsuccess = () => resolve(req.result);
        req.onerror = () => resolve(null);
      } catch (e) { resolve(null); }
    });
    return dbPromise;
  }

  async function idbGet(key) {
    if (memCache.has(key)) return memCache.get(key);
    const db = await openDb();
    if (!db) return null;
    return new Promise(resolve => {
      try {
        const tx = db.transaction('mp3', 'readonly');
        const r = tx.objectStore('mp3').get(key);
        r.onsuccess = () => { if (r.result) memCache.set(key, r.result); resolve(r.result || null); };
        r.onerror = () => resolve(null);
      } catch (e) { resolve(null); }
    });
  }

  async function idbPut(key, blob) {
    memCache.set(key, blob);
    const db = await openDb();
    if (!db) return;
    return new Promise(resolve => {
      try {
        const tx = db.transaction('mp3', 'readwrite');
        tx.objectStore('mp3').put(blob, key);
        tx.oncomplete = () => resolve();
        tx.onerror = () => resolve();
      } catch (e) { resolve(); }
    });
  }

  async function idbKeys() {
    const db = await openDb();
    const s = new Set(memCache.keys());
    if (!db) return Array.from(s);
    await new Promise(resolve => {
      try {
        const r = db.transaction('mp3', 'readonly').objectStore('mp3').getAllKeys();
        r.onsuccess = () => { (r.result || []).forEach(k => s.add(k)); resolve(); };
        r.onerror = () => resolve();
      } catch (e) { resolve(); }
    });
    return Array.from(s);
  }

  function stopAudio() {
    if (currentAudio) {
      try { currentAudio.pause(); } catch (e) {}
      currentAudio = null;
    }
    if (currentBlobUrl) {
      try { URL.revokeObjectURL(currentBlobUrl); } catch (e) {}
      currentBlobUrl = null;
    }
    if ('speechSynthesis' in window) {
      try { speechSynthesis.cancel(); } catch (e) {}
    }
  }

  function playBlob(blob) {
    return new Promise(resolve => {
      stopAudio();
      try {
        const url = URL.createObjectURL(blob);
        const a = new Audio(url);
        currentAudio = a;
        currentBlobUrl = url;
        let done = false;
        const finish = ok => { if (done) return; done = true; resolve(ok); };
        a.onended = () => finish(true);
        a.onerror = () => finish(false);
        a.play().then(() => {}).catch(() => finish(false));
        setTimeout(() => finish(false), 60000);
      } catch (e) { resolve(false); }
    });
  }

  function playMp3File(filename) {
    return new Promise(resolve => {
      stopAudio();
      let done = false;
      const finish = ok => {
        if (done) return;
        done = true;
        resolve(ok);
      };
      const a = new Audio();
      currentAudio = a;
      a.preload = 'auto';
      const to = setTimeout(() => finish(false), 8000);
      a.oncanplaythrough = () => {
        clearTimeout(to);
        a.play().then(() => {}).catch(() => { clearTimeout(to); finish(false); });
      };
      a.onerror = () => { clearTimeout(to); finish(false); };
      a.onended = () => { clearTimeout(to); finish(true); };
      // Успешное начало воспроизведения = файл найден
      a.onplaying = () => { clearTimeout(to); };
      a.src = 'audio/' + encodeURIComponent(filename);
      a.load();
      const startCheck = setInterval(() => {
        if (a.readyState >= 2 && !a.paused) { clearInterval(startCheck); }
        if (done) clearInterval(startCheck);
      }, 500);
    });
  }

  // Если файла нет — playMp3File висит до canplay или error. Быстро проверим через Audio + отмену при отсутствии кэша:
  function speakTts(text) {
    return new Promise(resolve => {
      if (!('speechSynthesis' in window) || !text) { resolve(false); return; }
      stopAudio();
      try {
        const u = new SpeechSynthesisUtterance(text);
        u.lang = 'ru-RU';
        u.rate = 1.02;
        u.pitch = 1.0;
        const voices = speechSynthesis.getVoices() || [];
        const ru = voices.find(v => v.lang && v.lang.toLowerCase().startsWith('ru'));
        if (ru) u.voice = ru;
        let done = false;
        const finish = ok => { if (!done) { done = true; resolve(ok); } };
        u.onend = () => finish(true);
        u.onerror = () => finish(false);
        speechSynthesis.speak(u);
        setTimeout(() => finish(true), Math.max(4000, text.length * 220));
      } catch (e) { resolve(false); }
    });
  }

  async function playVoice(key, filename, text, forceTtsOnly) {
    if (voiceMode === 'off') return false;
    // 1) Кэш ElevenLabs (IndexedDB)
    const cached = await idbGet(key);
    if (cached) {
      const ok = await playBlob(cached);
      if (ok) return true;
    }
    // 2) Файл в папке audio/ — только если папка реально раздаётся (проверка HEAD через fetch с коротким таймаутом)
    if (filename && location.protocol.startsWith('http')) {
      try {
        const ctrl = new AbortController();
        const to = setTimeout(() => ctrl.abort(), 2500);
        const r = await fetch('audio/' + encodeURIComponent(filename), { method: 'GET', signal: ctrl.signal, cache: 'force-cache' });
        clearTimeout(to);
        if (r.ok && (r.headers.get('content-type') || '').indexOf('text/html') === -1) {
          const blob = await r.blob();
          if (blob.size > 500) {
            const ok = await playBlob(blob);
            if (ok) return true;
          }
        }
      } catch (e) {}
    }
    // 3) Живая озвучка ElevenLabs по ключу (из .env или панели) — с кэшем по тексту
    if (text && hasEl()) {
      try { if (await elSpeakCached(text)) return true; } catch (e) {}
    }
    // 4) Запасной голос браузера (если включён режим '+ голос браузера' или forceTtsOnly)
    if (text && (voiceMode === 'tts' || forceTtsOnly)) {
      return await speakTts(text);
    }
    return false;
  }

  // ---------- ElevenLabs API (ключ из localStorage телека или из файла .env рядом с сайтом) ----------
  const envCfg = { apiKey: '', voiceId: '', modelId: '' };
  let envLoaded = false;
  let envLoading = null;

  function parseEnvText(txt) {
    const out = {};
    (txt || '').split(/\r?\n/).forEach(line => {
      line = line.trim();
      if (!line || line[0] === '#' || line.indexOf('=') < 0) return;
      const i = line.indexOf('=');
      const k = line.slice(0, i).trim();
      let v = line.slice(i + 1).trim();
      if (v.length > 1 && ((v[0] === '"' && v[v.length - 1] === '"') || (v[0] === "'" && v[v.length - 1] === "'"))) v = v.slice(1, -1);
      out[k] = v;
    });
    return out;
  }

  // Читает .env (только на экране телека — гостевым телефонам ключ не отдаём).
  function loadEnv() {
    if (envLoaded) return Promise.resolve(envCfg);
    if (envLoading) return envLoading;
    envLoading = (async () => {
      try {
        if (location.protocol.startsWith('http')) {
          const r = await fetch('.env', { cache: 'no-store' });
          const ct = r.headers.get('content-type') || '';
          if (r.ok && ct.indexOf('text/html') === -1) {
            const vars = parseEnvText(await r.text());
            envCfg.apiKey = (vars.ELEVENLABS_API_KEY || '').trim();
            envCfg.voiceId = (vars.ELEVENLABS_VOICE_ID || '').trim();
            envCfg.modelId = (vars.ELEVENLABS_MODEL || '').trim();
          }
        }
      } catch (e) {}
      envLoaded = true;
      // Ключ есть, а голос не указан — берём первый голос аккаунта
      if (envCfg.apiKey && !envCfg.voiceId && !getElConfig().voiceId) {
        try {
          const list = await elListVoices();
          if (list.length) envCfg.voiceId = list[0].id;
        } catch (e) {}
      }
      return envCfg;
    })();
    return envLoading;
  }

  function getElConfig() {
    let cfg = {};
    try { cfg = JSON.parse(localStorage.getItem('nyq_el_cfg') || '{}'); } catch (e) {}
    return {
      apiKey: (cfg.apiKey || '').trim() || envCfg.apiKey,
      voiceId: (cfg.voiceId || '').trim() || envCfg.voiceId,
      modelId: cfg.modelId || envCfg.modelId || 'eleven_multilingual_v2'
    };
  }

  function hasEl() { const c = getElConfig(); return !!(c.apiKey && c.voiceId); }

  function hashText(s) {
    let h = 5381;
    for (let i = 0; i < s.length; i++) h = ((h << 5) + h + s.charCodeAt(i)) | 0;
    return (h >>> 0).toString(36) + '_' + s.length;
  }

  // Живая озвучка ElevenLabs с кэшем по тексту (повторы не тратят символы)
  async function elSpeakCached(text) {
    const key = 'live_' + hashText(text);
    const cached = await idbGet(key);
    if (cached) return await playBlob(cached);
    const blob = await elGenerate(text);
    await idbPut(key, blob);
    return await playBlob(blob);
  }

  // Произвольный текст: сначала ElevenLabs (если настроен), потом голос браузера (режим 'tts')
  async function speakLive(text) {
    if (voiceMode === 'off' || !text) return false;
    if (hasEl()) {
      try { if (await elSpeakCached(text)) return true; } catch (e) {}
    }
    if (voiceMode === 'tts') return await speakTts(text);
    return false;
  }

  function setElConfig(cfg) {
    const clean = { apiKey: (cfg.apiKey || '').trim(), voiceId: (cfg.voiceId || '').trim(), modelId: cfg.modelId || 'eleven_multilingual_v2' };
    localStorage.setItem('nyq_el_cfg', JSON.stringify(clean));
  }

  async function elListVoices() {
    const { apiKey } = getElConfig();
    if (!apiKey) throw new Error('Введите API-ключ ElevenLabs');
    const r = await fetch('https://api.elevenlabs.io/v1/voices', { headers: { 'xi-api-key': apiKey } });
    if (!r.ok) throw new Error('ElevenLabs ошибка ' + r.status + ' (проверьте ключ)');
    const data = await r.json();
    return (data.voices || []).map(v => ({ id: v.voice_id, name: v.name, category: v.category || '' }));
  }

  async function elGenerate(text) {
    const { apiKey, voiceId, modelId } = getElConfig();
    if (!apiKey) throw new Error('Не указан API-ключ ElevenLabs');
    if (!voiceId) throw new Error('Выберите или вставьте Voice ID');
    const r = await fetch('https://api.elevenlabs.io/v1/text-to-speech/' + encodeURIComponent(voiceId) + '?output_format=mp3_44100_128', {
      method: 'POST',
      headers: { 'xi-api-key': apiKey, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        text: text,
        model_id: modelId,
        voice_settings: { stability: 0.5, similarity_boost: 0.78, style: 0.25, use_speaker_boost: true, speed: 1.05 }
      })
    });
    if (!r.ok) {
      let msg = 'HTTP ' + r.status;
      try { const j = await r.json(); if (j.detail && j.detail.message) msg += ': ' + j.detail.message; } catch (e) {}
      throw new Error(msg);
    }
    return await r.blob();
  }

  // Список всех фраз для озвучки: [{key, filename, text}]
  function allPhrases() {
    const list = [
      { key: 'cue_welcome', filename: 'welcome.mp3', text: 'С Новым годом! Добро пожаловать на нашу новогоднюю викторину! Наведите камеру телефона на код и выбирайте имя!' },
      { key: 'cue_start', filename: 'start.mp3', text: 'Все на месте? Тогда начинаем! Будьте внимательны — кто первый нажмёт кнопку, тот и отвечает!' },
      { key: 'cue_go', filename: 'go.mp3', text: 'Внимание! Жми!' },
      { key: 'cue_correct', filename: 'correct.mp3', text: 'Правильно! Засчитано!' },
      { key: 'cue_wrong', filename: 'wrong.mp3', text: 'Ошибка! Кто следующий?' },
      { key: 'cue_timeout', filename: 'timeout.mp3', text: 'Время вышло!' },
      { key: 'cue_streak', filename: 'streak.mp3', text: 'Три верных подряд! Огонь!' },
      { key: 'cue_lastcall', filename: 'lastcall.mp3', text: 'Внимание! Финальный раунд!' }
    ];
    (window.QUESTIONS || []).forEach(q => {
      list.push({ key: 'q_' + q.id, filename: 'q_' + q.id + '.mp3', text: q.q, qid: q.id });
    });
    return list;
  }

  window.Voice = {
    unlock() { ac(); if ('speechSynthesis' in window) { try { speechSynthesis.getVoices(); } catch (e) {} } },
    sfx(name) { if (sfxOn && SFX[name]) SFX[name](); },
    stop: stopAudio,
    getSfxOn: () => sfxOn,
    setSfxOn(v) { sfxOn = !!v; localStorage.setItem('nyq_sfx', sfxOn ? '1' : '0'); },
    getVoiceMode: () => voiceMode,
    setVoiceMode(m) { voiceMode = m; localStorage.setItem('nyq_vmode', m); if (m === 'off') stopAudio(); },
    cue(id, text) {
      if (voiceMode === 'off') return;
      return playVoice('cue_' + id, id + '.mp3', text || null, false);
    },
    // Динамическая фраза (с именами/очками): ElevenLabs вживую -> голос браузера -> готовый MP3-кью
    async announce(cueId, text) {
      if (voiceMode === 'off') return false;
      if (text && hasEl()) {
        try { if (await elSpeakCached(text)) return true; } catch (e) {}
      }
      if (text && voiceMode === 'tts') return await speakTts(text);
      if (cueId) return await playVoice('cue_' + cueId, cueId + '.mp3', null, false);
      return false;
    },
    speakLive,
    hasEl,
    loadEnv,
    question(q) {
      if (voiceMode === 'off' || !q) return Promise.resolve(false);
      return playVoice('q_' + q.id, 'q_' + q.id + '.mp3', q.q, false);
    },
    speakText(text) {
      if (voiceMode === 'off' || !text) return Promise.resolve(false);
      return speakTts(text);
    },
    getElConfig,
    setElConfig,
    elListVoices,
    elGenerate,
    async generateAndCache(key, text, overwrite) {
      if (!overwrite) {
        const ex = await idbGet(key);
        if (ex) return 'cached';
      }
      const blob = await elGenerate(text);
      await idbPut(key, blob);
      return 'generated';
    },
    previewKey: async key => {
      const b = await idbGet(key);
      if (b) return playBlob(b);
      return false;
    },
    previewText: async text => playBlob(await elGenerate(text)),
    idbGet,
    idbKeys,
    allPhrases
  };

  // Экран телека (?host=1) сам подхватывает ключ из .env, лежащего рядом с сайтом
  try { if (/[?&]host=/.test(location.search)) loadEnv(); } catch (e) {}
})();
