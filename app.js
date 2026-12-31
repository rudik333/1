// Основная логика Новогодней Викторины: телевизор = ведущий/хост, телефоны = игроки.
(function () {
  const $app = document.getElementById('app');
  const $modal = document.getElementById('modal');

  const params = new URLSearchParams(location.search);
  const urlRoom = (params.get('room') || '').toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 8);
  const forceHost = params.get('host') === '1';
  const isCoarse = window.matchMedia && window.matchMedia('(pointer: coarse)').matches;

  let mode = 'landing'; // landing | host | client
  let bus = null;
  let busStatus = { rtcConnected: 0, nostrOpen: 0, nostrTotal: 4, hostSeenAt: 0 };

  // Настройки хоста (сохраняются в браузере телека)
  const defSettings = { boardMode: 'board', numCats: 6, seqCount: 15, penalty: true, autoJudge: true, timerSec: 30 };
  let savedSettings = {};
  try { savedSettings = JSON.parse(localStorage.getItem('nyq_settings') || '{}'); } catch (e) {}

  const G = {
    room: '',
    phase: 'lobby',
    settings: Object.assign({}, defSettings, savedSettings),
    players: [],
    board: null,
    cur: null,
    winnerInfo: null
  };

  let boardMap = {};          // 'cat_100' -> полный объект вопроса (только на телеке!)
  let seqQueue = [];
  let seqIndex = 0;
  let questionPoolIds = [];
  let warmupTimer = null;
  let tickInt = null;
  let heartbeatInt = null;
  let lastJoinSfxAt = 0;
  let lastTickSec = -1;

  // Телефон
  let myPid = sessionStorage.getItem('nyq_pid');
  if (!myPid) {
    myPid = 'p_' + Math.random().toString(36).slice(2, 12) + Date.now().toString(36).slice(-4);
    try { sessionStorage.setItem('nyq_pid', myPid); } catch (e) {}
  }
  let myName = localStorage.getItem('nyq_name') || '';
  let myEmoji = localStorage.getItem('nyq_emoji') || '';
  let clientRoom = urlRoom || '';
  let clientG = null;
  let clientJoined = false;
  let helloInt = null;
  let lastStateRecv = 0;
  let prevClientSig = { answering: false, myScore: 0, lockedCount: 0, revealed: false };
  let myPickLocal = -1;
  let lastRenderKey = '';

  function randOf(arr) { return arr[Math.floor(Math.random() * arr.length)]; }
  function shuffle(arr) {
    const a = arr.slice();
    for (let i = a.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [a[i], a[j]] = [a[j], a[i]];
    }
    return a;
  }

  function makeRoomCode() {
    return String(Math.floor(1000 + Math.random() * 9000));
  }

  function saveSettings() {
    try { localStorage.setItem('nyq_settings', JSON.stringify(G.settings)); } catch (e) {}
  }

  function getQrBase() {
    const pBase = params.get('base');
    if (pBase) return pBase;
    const saved = localStorage.getItem('nyq_qrbase');
    if (saved) return saved;
    const lan = params.get('lan');
    if (lan) return 'http://' + lan + (location.port && !/^80$|^443$/.test(location.port) ? ':' + location.port : ':8080') + '/';
    if (location.protocol.indexOf('http') === 0) {
      return location.origin + location.pathname.replace(/index\.html$/i, '');
    }
    return '';
  }

  function getQrUrl() {
    const b = getQrBase();
    return b ? (b.replace(/\/$/, '') + '/?room=' + G.room) : 'Комната: ' + G.room;
  }

  function toast(msg, ms) {
    const old = document.querySelector('.toast');
    if (old) old.remove();
    const el = document.createElement('div');
    el.className = 'toast';
    el.textContent = msg;
    document.body.appendChild(el);
    setTimeout(() => el.remove(), ms || 3200);
  }

  function openModal(html) {
    document.getElementById('modalBox').innerHTML = html;
    $modal.classList.remove('hidden');
  }
  function closeModal() {
    $modal.classList.add('hidden');
  }

  // ---------- Публичное состояние (без правильного ответа до открытия!) ----------
  function publicStateMsg() {
    let curPub = null;
    if (G.cur) {
      const c = G.cur;
      curPub = {
        qid: c.qid, cat: c.cat, catTitle: c.catTitle, icon: c.icon, points: c.points,
        q: c.q, options: c.options, buzzOpen: c.buzzOpen, answeringPid: c.answeringPid,
        lockedOut: c.lockedOut.slice(), pickIdx: c.pickIdx,
        revealed: c.revealed, lastOutcome: c.lastOutcome, lastWinnerPid: c.lastWinnerPid,
        lastDelta: c.lastDelta, lastDeltaPid: c.lastDeltaPid, answererName: c.answererName, lastWrongIdx: c.lastWrongIdx,
        streakMsg: c.streakMsg || '', flashMsg: c.flashMsg || '',
        note: c.revealed ? (c.note || '') : '',
        a: c.revealed ? c.a : -1,
        timeLeftMs: c.timeLeftMs || 0
      };
    }
    return {
      t: 'state',
      room: G.room,
      phase: G.phase,
      settings: { timerSec: G.settings.timerSec, penalty: G.settings.penalty },
      players: G.players.map(p => ({ pid: p.pid, name: p.name, emoji: p.emoji, score: p.score, streak: p.streak || 0, bestStreak: p.bestStreak || 0, joinedAt: p.joinedAt })),
      board: G.board ? { cats: G.board.cats, cells: G.board.cells } : null,
      cur: curPub,
      winnerInfo: G.winnerInfo,
      ts: Date.now()
    };
  }

  function broadcastState() {
    if (bus && mode === 'host') {
      try { bus.broadcast(publicStateMsg(), { nostr: needNostrBroadcast() }); } catch (e) {}
    }
  }

  function needNostrBroadcast() {
    if (!bus) return false;
    // Если игроков ещё нет — шлём и в Nostr, чтобы первые игроки быстрее нас нашли
    if (!G.players.length) return true;
    // Если есть игроки, общающиеся через Nostr, или RTC ни с кем не поднялся — шлём и в Nostr
    const st = bus.getStatus();
    if (st.rtcConnected === 0) return true;
    const now = Date.now();
    return G.players.some(p => p.lastVia === 'nostr' && now - (p.lastSeen || 0) < 120000);
  }

  // ---------- Хост: игровой процесс ----------
  function buildGameContent() {
    const s = G.settings;
    const kino = window.QUIZ_CATS.find(c => c.id === 'kino');
    const others = shuffle(window.QUIZ_CATS.filter(c => c.id !== 'kino'));
    const cats = shuffle([kino].concat(others.slice(0, Math.max(0, s.numCats - 1)))).slice(0, s.numCats);
    const catIds = cats.map(c => c.id);

    boardMap = {};
    seqQueue = [];
    questionPoolIds = [];

    if (s.boardMode === 'board') {
      const cells = [];
      cats.forEach(cat => {
        [100, 200, 300, 400, 500].forEach(pts => {
          const variants = window.QUESTIONS.filter(q => q.cat === cat.id && q.points === pts);
          const q = randOf(variants);
          if (q) {
            boardMap[cat.id + '_' + pts] = q;
            questionPoolIds.push(q.id);
            cells.push({ cat: cat.id, points: pts, used: false });
          }
        });
      });
      G.board = { cats: cats.map(c => ({ id: c.id, title: c.title, icon: c.icon })), cells };
      G.cur = null;
      G.phase = 'board';
    } else {
      let pool = shuffle(window.QUESTIONS.filter(q => catIds.indexOf(q.cat) >= 0));
      pool = pool.slice(0, Math.min(s.seqCount, pool.length));
      seqQueue = pool;
      seqIndex = 0;
      questionPoolIds = pool.map(q => q.id);
      G.board = null;
      if (pool.length) openQuestion(pool[0], null, true);
      else { G.phase = 'board'; G.board = { cats: [], cells: [] }; }
    }
    G.questionPoolIds = questionPoolIds.slice();
  }

  function markCellUsed(cellKey) {
    if (cellKey && G.board) {
      const idx = cellKey.indexOf('_');
      const cat = cellKey.slice(0, idx);
      const pts = +cellKey.slice(idx + 1);
      const cell = G.board.cells.find(c => c.cat === cat && c.points === pts);
      if (cell) cell.used = true;
    }
  }

  function openQuestion(qObj, cellKey, isSeq) {
    if (!qObj) return;
    clearTimeout(warmupTimer);
    lastTickSec = -1;
    const catObj = window.QUIZ_CATS.find(c => c.id === qObj.cat) || { title: 'Вопрос', icon: '❄️' };
    // Перемешиваем варианты при каждом показе, чтобы правильный ответ не был всегда «А»
    const order = shuffle([0, 1, 2, 3]);
    const shuffledOptions = order.map(i => qObj.options[i]);
    const correctIdx = order.indexOf(qObj.a);
    G.phase = 'question';
    G.cur = {
      qid: qObj.id, cat: qObj.cat, catTitle: catObj.title, icon: catObj.icon,
      points: qObj.points, q: qObj.q, options: shuffledOptions, a: correctIdx, note: qObj.note || '',
      cellKey: cellKey || null, isSeq: !!isSeq,
      buzzOpen: false, manualClosed: false, answeringPid: null, lockedOut: [], pickIdx: -1, lastWrongIdx: -1,
      revealed: false, lastOutcome: null, lastWinnerPid: null, lastDelta: 0, lastDeltaPid: null,
      answererName: '', streakMsg: '', flashMsg: '',
      openAt: Date.now() + 3200,
      endsAt: 0, timeLeftMs: G.settings.timerSec * 1000
    };
    Voice.stop();
    Voice.sfx('click');
    renderHost();
    broadcastState();

    // Озвучка вопроса (ElevenLabs MP3 из кэша / папки audio; или голос браузера если выбран режим)
    Voice.question(qObj);

    // Через 3,2 сек автоматически включаем кнопки «ЖМИ!» (если ведущий не закрыл вручную)
    warmupTimer = setTimeout(() => {
      if (G.phase === 'question' && G.cur && G.cur.qid === qObj.id && !G.cur.manualClosed && !G.cur.buzzOpen && !G.cur.answeringPid && !G.cur.revealed) {
        openBuzzersNow();
      }
    }, 3200);
  }

  function openBuzzersNow() {
    if (!G.cur || G.cur.revealed || G.cur.answeringPid) return;
    clearTimeout(warmupTimer);
    G.cur.manualClosed = false;
    G.cur.buzzOpen = true;
    G.cur.flashMsg = '';
    G.cur.endsAt = G.settings.timerSec ? Date.now() + G.settings.timerSec * 1000 : 0;
    G.cur.timeLeftMs = G.settings.timerSec * 1000;
    lastTickSec = -1;
    Voice.sfx('start');
    Voice.cue('go', 'Внимание! Жми!');
    renderHost();
    broadcastState();
  }

  function lockBuzzersTemp() {
    if (!G.cur || G.cur.revealed) return;
    clearTimeout(warmupTimer);
    G.cur.manualClosed = true;
    G.cur.buzzOpen = false;
    G.cur.endsAt = 0;
    G.cur.timeLeftMs = G.settings.timerSec * 1000;
    renderHost();
    broadcastState();
  }

  function reopenBuzzers() {
    if (!G.cur || G.cur.revealed) return;
    G.cur.answeringPid = null;
    G.cur.pickIdx = -1;
    openBuzzersNow();
  }

  function judge(ok) {
    const c = G.cur;
    if (!c || c.revealed || !c.answeringPid) return;
    const p = G.players.find(x => x.pid === c.answeringPid);
    const name = p ? p.name : c.answererName;
    const pid = c.answeringPid;
    c.answeringPid = null;
    c.endsAt = 0;

    if (ok) {
      const pts = c.points;
      if (p) {
        p.score += pts;
        p.correct = (p.correct || 0) + 1;
        p.streak = (p.streak || 0) + 1;
        p.bestStreak = Math.max(p.bestStreak || 0, p.streak);
      }
      c.revealed = true;
      c.lastOutcome = 'correct';
      c.lastWinnerPid = pid;
      c.lastDelta = pts;
      c.lastDeltaPid = pid;
      c.answererName = name;
      c.streakMsg = (p && p.streak >= 3 && p.streak % 3 === 0) ? ('🔥 ' + name + ': Три верных подряд! (' + p.streak + ')') : '';
      markCellUsed(c.cellKey);
      Voice.stop();
      if (c.streakMsg) {
        Voice.sfx('streak');
        setTimeout(() => Voice.announce('streak', name + ' — три верных подряд! Огонь!'), 350);
      } else {
        Voice.sfx('correct');
        setTimeout(() => Voice.announce('correct', 'Правильно, ' + name + '! Плюс ' + pts + ' очков!'), 300);
      }
    } else {
      const delta = G.settings.penalty ? -c.points : 0;
      if (p) {
        p.score += delta;
        p.wrong = (p.wrong || 0) + 1;
        p.streak = 0;
      }
      if (c.lockedOut.indexOf(pid) < 0) c.lockedOut.push(pid);
      c.lastDelta = delta;
      c.lastDeltaPid = pid;
      c.streakMsg = '';
      c.lastWrongIdx = c.pickIdx;
      c.pickIdx = -1;
      Voice.stop();
      Voice.sfx('wrong');
      setTimeout(() => Voice.announce('wrong', name + ' ошибается! Кто следующий?'), 250);

      const everyoneOut = G.players.length > 0 && G.players.every(pl => c.lockedOut.indexOf(pl.pid) >= 0);
      if (everyoneOut) {
        c.revealed = true;
        c.lastOutcome = 'all_wrong';
        markCellUsed(c.cellKey);
        c.flashMsg = '';
      } else {
        c.flashMsg = `❌ ${name}: ОШИБКА${delta ? ' (' + delta + ')' : ''}! Кто ещё — ЖМИ!`;
        c.buzzOpen = true;
        if (G.settings.timerSec) {
          const grace = Math.min(8000, G.settings.timerSec * 1000);
          c.endsAt = Math.max(Date.now() + grace, c.endsAt || 0);
          c.timeLeftMs = c.endsAt - Date.now();
        }
      }
    }
    renderHost();
    broadcastState();
  }

  function showAnswer() {
    const c = G.cur;
    if (!c || c.revealed) return;
    c.answeringPid = null;
    c.buzzOpen = false;
    c.endsAt = 0;
    c.revealed = true;
    c.lastOutcome = c.lastOutcome === 'wrong' ? 'wrong' : 'shown';
    c.flashMsg = '';
    markCellUsed(c.cellKey);
    Voice.stop();
    Voice.sfx('click');
    renderHost();
    broadcastState();
  }

  function onTimeOut() {
    const c = G.cur;
    if (!c || c.revealed || c.answeringPid || !c.buzzOpen) return;
    c.buzzOpen = false;
    c.endsAt = 0;
    c.timeLeftMs = 0;
    c.revealed = true;
    c.lastOutcome = 'timeout';
    c.flashMsg = '';
    markCellUsed(c.cellKey);
    Voice.stop();
    Voice.sfx('timeout');
    setTimeout(() => Voice.cue('timeout', 'Время вышло!'), 300);
    renderHost();
    broadcastState();
  }

  function nextStep() {
    const c = G.cur;
    if (!c) return;
    clearTimeout(warmupTimer);
    if (!c.revealed) {
      markCellUsed(c.cellKey);
    }
    if (G.settings.boardMode === 'seq' || c.isSeq) {
      seqIndex++;
      if (seqIndex < seqQueue.length) {
        openQuestion(seqQueue[seqIndex], null, true);
      } else {
        finishGame();
      }
    } else {
      G.cur = null;
      if (G.board && G.board.cells.length && G.board.cells.every(x => x.used)) {
        finishGame();
      } else {
        G.phase = 'board';
        Voice.sfx('click');
        renderHost();
        broadcastState();
      }
    }
  }

  function startGame(skipContentRebuild) {
    Voice.unlock();
    if (!skipContentRebuild) buildGameContent();
    Voice.sfx('start');
    setTimeout(() => Voice.cue('start', 'Все на месте? Тогда начинаем!'), 400);
    saveSettings();
    renderHost();
    broadcastState();
  }

  function playAgain(samePlayersStartNow) {
    G.players.forEach(p => { p.score = 0; p.streak = 0; p.bestStreak = 0; p.correct = 0; p.wrong = 0; });
    G.winnerInfo = null;
    G.cur = null;
    Voice.stop();
    if (samePlayersStartNow) {
      startGame(false);
    } else {
      G.phase = 'lobby';
      renderHost();
      broadcastState();
    }
  }

  function finishGame() {
    clearTimeout(warmupTimer);
    if (G.cur && !G.cur.revealed && G.cur.cellKey) markCellUsed(G.cur.cellKey);
    G.cur = null;
    G.phase = 'winner';
    const sorted = G.players.slice().sort((a, b) => b.score - a.score || a.joinedAt - b.joinedAt);
    let title, sub, lastPlace = '';
    if (!sorted.length || sorted.every(p => p.score === 0)) {
      title = 'никто не лидировал!';
      sub = 'Стол хорош, мандарины кончились, а очки так и не набраны 😄';
    } else {
      const w = sorted[0];
      title = w.name + ' ПЕРВЫЙ!';
      sub = 'Новогодний чемпион стола! Счёт: ' + w.score + ' очков 🏆';
      if (sorted.length > 1) {
        const l = sorted[sorted.length - 1];
        if (l.pid !== w.pid) lastPlace = l.name + ' (' + l.score + ')';
      }
    }
    G.winnerInfo = { title, sub, lastPlace };
    Voice.stop();
    Voice.sfx('win');
    setTimeout(() => Voice.sfx('win'), 1600);
    // Голосовое объявление итогов (после фанфар)
    const top = sorted.slice(0, 3).filter(p => p.score > 0);
    if (top.length) {
      const ord = ['первое место', 'второе место', 'третье место'];
      const parts = top.map((p, i) => p.name + ' — ' + ord[i] + ', ' + p.score + ' очков');
      setTimeout(() => Voice.announce(null, 'Итоги игры! ' + parts.join('. ') + '! С Новым годом!'), 2800);
    } else {
      setTimeout(() => Voice.announce(null, 'Итоги игры! В этот раз никто не набрал очков. С Новым годом!'), 2800);
    }
    renderHost();
    broadcastState();
    Views.Confetti.burst();
    setTimeout(() => Views.Confetti.burst(), 1800);
  }

  function toLobby() {
    clearTimeout(warmupTimer);
    G.phase = 'lobby';
    G.cur = null;
    Voice.stop();
    renderHost();
    broadcastState();
  }

  // ---------- Хост: сетевые сообщения от телефонов ----------
  function upsertPlayer(body, fromId, allowCreate, via) {
    let pid = String(body.pid || '').slice(0, 40);
    if (!pid) return null;
    let p = G.players.find(x => x.pid === pid);
    const now = Date.now();
    if (p) {
      p.lastSeen = now;
      p.lastFrom = fromId;
      if (via) p.lastVia = via;
      if (G.phase === 'lobby' && body.name) p.name = String(body.name).slice(0, 22).trim() || p.name;
    } else if (allowCreate) {
      const name = String(body.name || '').slice(0, 22).trim() || ('Игрок ' + (G.players.length + 1));
      let emoji = String(body.emoji || '');
      if (!emoji || emoji.length > 6) emoji = (window.NY_EMOJIS || ['🎄'])[G.players.length % 12];
      p = {
        pid, name, emoji, score: 0, streak: 0, bestStreak: 0, correct: 0, wrong: 0,
        joinedAt: now + G.players.length, lastSeen: now, lastFrom: fromId, lastVia: via || 'rtc'
      };
      G.players.push(p);
      if (now - lastJoinSfxAt > 500) {
        lastJoinSfxAt = now;
        Voice.sfx('join');
      }
      return { p, created: true };
    }
    return { p, created: false };
  }

  function handleBuzz(pid, fromId, via) {
    const c = G.cur;
    if (!c || G.phase !== 'question' || !c.buzzOpen || c.answeringPid || c.revealed) return;
    if (c.lockedOut.indexOf(pid) >= 0) return;
    const res = upsertPlayer({ pid }, fromId, false, via);
    if (!res || !res.p) return;
    c.answeringPid = pid;
    c.buzzOpen = false;
    c.answeringAt = Date.now();
    c.pickIdx = -1;
    c.flashMsg = '';
    c.endsAt = 0;
    Voice.stop();
    Voice.sfx('buzz');
    setTimeout(() => Voice.announce(null, 'Отвечает ' + (res.p.name || 'игрок') + '!'), 500);
    renderHost();
    broadcastState();
  }

  function handlePhoneAnswer(pid, idx, fromId, via) {
    const c = G.cur;
    if (!c || c.revealed || c.answeringPid !== pid) return;
    idx = +idx;
    if (!(idx >= 0 && idx <= 3)) return;
    const p = G.players.find(x => x.pid === pid);
    if (p) { p.lastSeen = Date.now(); p.lastFrom = fromId; if (via) p.lastVia = via; }
    c.pickIdx = idx;
    if (G.settings.autoJudge) {
      judge(idx === c.a);
    } else {
      renderHost();
      broadcastState();
    }
  }

  function onHostMessage(body, meta) {
    if (!body || typeof body !== 'object') return;
    if (body.t === 'hello') {
      const res = upsertPlayer(body, meta.from, true, meta.via);
      if (res && res.created) {
        renderHost();
        broadcastState();
      }
      // Ответ адресно (быстро по RTC, иначе Nostr)
      if (bus && meta.from) bus.sendTo(meta.from, publicStateMsg());
    } else if (body.t === 'ping') {
      upsertPlayer(body, meta.from, true, meta.via);
    } else if (body.t === 'leave') {
      const pid = String(body.pid || '');
      const idx = G.players.findIndex(p => p.pid === pid);
      if (idx >= 0) {
        G.players.splice(idx, 1);
        if (G.cur && G.cur.answeringPid === pid) reopenBuzzers();
        renderHost();
        broadcastState();
      }
    } else if (body.t === 'buzz') {
      handleBuzz(String(body.pid || ''), meta.from, meta.via);
    } else if (body.t === 'answer') {
      handlePhoneAnswer(String(body.pid || ''), body.idx, meta.from, meta.via);
    }
  }

  // ---------- Цикл таймера и сердцебиение (телек) ----------
  function startHostLoops() {
    clearInterval(tickInt);
    clearInterval(heartbeatInt);
    tickInt = setInterval(() => {
      if (mode !== 'host') return;
      const c = G.cur;
      if (!c || G.phase !== 'question') return;
      if (c.buzzOpen && !c.answeringPid && !c.revealed && G.settings.timerSec > 0 && c.endsAt) {
        const left = Math.max(0, c.endsAt - Date.now());
        c.timeLeftMs = left;
        const sec = Math.ceil(left / 1000);
        if (sec <= 5 && sec >= 1 && sec !== lastTickSec) {
          lastTickSec = sec;
          Voice.sfx('tick');
        }
        updateTimerDom();
        // Отправка таймера игрокам раз в секунду
        if (!c.lastSentTick || Date.now() - c.lastSentTick >= 950) {
          c.lastSentTick = Date.now();
          if (bus) {
            try { bus.broadcastFast({ t: 'tick', timeLeftMs: Math.round(left), qid: c.qid }); } catch (e) {}
          }
        }
        if (left <= 0) onTimeOut();
      }
    }, 200);

    heartbeatInt = setInterval(() => {
      if (mode !== 'host') return;
      // Перерисуем онлайн-статус раз в 6 сек и разошлём состояние (важно для новых/переподключившихся телефонов)
      broadcastState();
      // Раз в 6 сек лёгкое обновление шапки сети (без смены ключей вопроса/кнопок)
    }, 6000);
  }

  function updateTimerDom() {
    const c = G.cur;
    if (!c || !G.settings.timerSec) return;
    const total = G.settings.timerSec * 1000;
    const left = c.endsAt ? Math.max(0, c.endsAt - Date.now()) : (c.revealed || c.answeringPid ? 0 : total);
    const pct = c.buzzOpen && !c.answeringPid ? Math.max(0, Math.min(100, left / total * 100)) : 100;
    const f = document.getElementById('tvTimerFill');
    const n = document.getElementById('tvTimerNum');
    if (f) {
      f.style.width = (c.buzzOpen && !c.answeringPid ? pct : (c.revealed ? 0 : 100)) + '%';
      f.style.background = left < 6000 ? 'linear-gradient(90deg,#ef4444,#f87171)' : '';
    }
    if (n) n.textContent = Math.ceil(left / 1000);
  }

  // ---------- Рендер телека (по ключу, чтобы таймер не перерисовывал DOM) ----------
  function hostRenderKey() {
    const s = G.settings;
    const c = G.cur;
    const pStr = G.players.map(p => p.pid + ':' + p.score + ':' + p.streak + ':' + p.name).join(',');
    const curStr = c ? [c.qid, c.buzzOpen, c.answeringPid, c.pickIdx, c.revealed, c.lastOutcome, c.lockedOut.length, c.flashMsg, c.streakMsg, c.manualClosed].join('|') : '';
    const bStr = G.board ? G.board.cells.map(x => x.used ? 1 : 0).join('') : '';
    return [G.phase, s.boardMode, s.numCats, s.seqCount, s.penalty, s.autoJudge, s.timerSec, pStr, curStr, bStr, Voice.getSfxOn(), Voice.getVoiceMode()].join('~');
  }

  function renderHost(force) {
    if (mode !== 'host') return;
    const key = hostRenderKey();
    if (!force && key === lastRenderKey) {
      updateTimerDom();
      return;
    }
    lastRenderKey = key;
    let html = '';
    if (G.phase === 'lobby') html = Views.tvLobby(G, busStatus, getQrUrl(), getQrBase());
    else if (G.phase === 'board') html = Views.tvBoard(G, busStatus);
    else if (G.phase === 'question') html = Views.tvQuestion(G, busStatus);
    else if (G.phase === 'winner') html = Views.tvWinner(G, busStatus);
    $app.innerHTML = html;
    if (G.phase === 'lobby') {
      Views.drawQR(document.getElementById('qrBox'), getQrUrl());
    }
    updateTimerDom();
  }

  // ---------- Запуск режима телевизора ----------
  function startHost(roomCode) {
    mode = 'host';
    lastRenderKey = '';
    G.room = roomCode || makeRoomCode();
    G.phase = 'lobby';
    G.players = [];
    G.cur = null;
    G.board = null;
    G.winnerInfo = null;

    // Обновляем URL, чтобы при обновлении страницы на телеке код комнаты сохранился
    try {
      const u = new URL(location.href);
      u.searchParams.set('host', '1');
      u.searchParams.set('room', G.room);
      history.replaceState({}, '', u.toString());
    } catch (e) {}

    Voice.unlock();
    Voice.loadEnv(); // подхватить ключ ElevenLabs из .env (если сайт раздаётся с ним рядом)
    bus = createBus({
      room: G.room,
      isHost: true,
      onMessage: onHostMessage,
      onStatus: st => { busStatus = st; if (mode === 'host' && G.phase === 'lobby') renderHost(true); },
      onRtcJoin: peerId => {
        if (mode === 'host' && bus) {
          try { bus.sendToPeer(peerId, publicStateMsg()); } catch (e) {}
        }
      }
    });

    renderHost(true);
    startHostLoops();
    setTimeout(() => Voice.cue('welcome', 'С Новым годом! Добро пожаловать!'), 500);
  }

  // ---------- Телефон: вход и игра ----------
  function renderLanding() {
    mode = 'landing';
    lastRenderKey = '';
    const rVal = urlRoom || '';
    $app.innerHTML = `
      <div class="landing">
        <div class="landing-badge">❄️ НОВЫЙ ГОД НА ТЕЛЕКЕ И ТЕЛЕФОНАХ ❄️</div>
        <h1>Новогодняя Викторина</h1>
        <p class="landing-sub">Телевизор показывает вопросы и счёт, а на каждом телефоне — большая кнопка <b>«ЖМИ!»</b>. Кто первый нажал — тот и отвечает! Без серверов, без регистрации и без ИИ.</p>
        <div class="landing-cards">
          <div class="landing-card">
            <div class="big-ico">📺</div>
            <h2>Экран для телевизора</h2>
            <p>Открой это на телевизоре (или ноутбуке с HDMI) и разверни на весь экран. На экране появится QR-код для игроков.</p>
            <button class="btn btn-gold" style="width:100%;font-size:24px;padding:18px" onclick="App.goTv()">▶ ВКЛЮЧИТЬ НА ТЕЛЕВИЗОРЕ</button>
          </div>
          <div class="landing-card">
            <div class="big-ico">📱</div>
            <h2>Я играю с телефона</h2>
            <p>Введи 4-значный код с телевизора (или просто отсканируй QR камерой телефона — код подставится сам).</p>
            <input class="room-input" id="landingRoomInput" inputmode="numeric" maxlength="6" placeholder="КОД" value="${Views.esc(rVal)}">
            <button class="btn btn-green" style="width:100%;font-size:24px;padding:18px" onclick="App.joinFromLanding()">📱 ИГРАТЬ</button>
          </div>
        </div>
        <div style="display:flex;gap:10px;flex-wrap:wrap;justify-content:center;margin-top:6px">
          <button class="btn btn-sm btn-gold" onclick="Voice.unlock();VoicePanel.open()">🎙 Настроить озвучку ElevenLabs</button>
          <button class="btn btn-sm btn-ghost" onclick="App.showHelp()">❓ Как запустить (GitHub Pages)</button>
        </div>
      </div>`;
  }

  function phoneLeaveCleanup() {
    clearInterval(helloInt);
    helloInt = null;
    if (bus) {
      try { bus.sendToHost({ t: 'leave', pid: myPid }); } catch (e) {}
      try { bus.leave(); } catch (e) {}
      bus = null;
    }
    lastStateRecv = 0;
    lastRenderKey = '';
    clientG = null;
    clientJoined = false;
    myPickLocal = -1;
  }

  function renderPhoneJoin(roomCode) {
    mode = 'client';
    clientRoom = roomCode || clientRoom || '';
    $app.innerHTML = Views.phoneJoin({ room: clientRoom, name: myName });
  }

  function connectClientBus() {
    if (bus || !clientRoom) return;
    bus = createBus({
      room: clientRoom,
      isHost: false,
      clientId: 'c_' + myPid,
      onMessage: onClientMessage,
      onStatus: st => { busStatus = st; },
      onRtcJoin: peerId => {
        if (mode === 'client' && bus && clientJoined) {
          try { bus.sendToPeer(peerId, { t: 'hello', pid: myPid, name: myName, emoji: myEmoji }); } catch (e) {}
        }
      }
    });
    sendHelloNow();
    clearInterval(helloInt);
    helloInt = setInterval(() => {
      if (mode !== 'client' || !clientJoined || !bus) return;
      const now = Date.now();
      if (now - lastStateRecv > 4000) {
        sendHelloNow();
      } else if (now - lastHelloSent > 12000) {
        try { bus.sendToHost({ t: 'ping', pid: myPid }); } catch (e) {}
        lastHelloSent = now;
      }
    }, 2000);
  }

  let lastHelloSent = 0;
  function sendHelloNow() {
    if (!bus || !clientJoined) return;
    lastHelloSent = Date.now();
    try { bus.sendToHost({ t: 'hello', pid: myPid, name: myName, emoji: myEmoji }); } catch (e) {}
  }

  function onClientMessage(body) {
    if (!body || typeof body !== 'object') return;
    if (body.t === 'tick') {
      if (clientG && clientG.cur && clientG.cur.qid === body.qid && !clientG.cur.revealed && !clientG.cur.answeringPid) {
        clientG.cur.endsAtLocal = Date.now() + body.timeLeftMs;
        clientG.cur.timeLeftMs = body.timeLeftMs;
      }
      return;
    }
    if (body.t === 'state') {
      const firstState = !lastStateRecv;
      lastStateRecv = Date.now();
      busStatus.hostSeenAt = lastStateRecv;

      // Звуковые/вибро-отклики на телефоне при смене своей ситуации
      if (clientG && clientG.cur && body.cur && clientG.cur.qid === body.cur.qid) {
        const wasMyTurn = clientG.cur.answeringPid === myPid;
        const isMyTurn = body.cur.answeringPid === myPid;
        if (!wasMyTurn && isMyTurn) {
          Voice.sfx('correct');
          if (navigator.vibrate) navigator.vibrate([160, 60, 160]);
        }
      }
      const prevMe = clientG && clientG.players ? clientG.players.find(p => p.pid === myPid) : null;
      clientG = body;
      const me = clientG.players ? clientG.players.find(p => p.pid === myPid) : null;
      if (clientG.cur && clientG.cur.answeringPid !== myPid) {
        myPickLocal = -1;
      }
      clientG.curEndsAtLocal = body.cur && body.cur.timeLeftMs ? Date.now() + body.cur.timeLeftMs : 0;
      if (body.cur) body.cur.endsAtLocal = clientG.curEndsAtLocal;

      if (clientJoined) clientRender(false);
    }
  }

  function phoneRenderKey(me) {
    const g = clientG;
    if (!g || !me) return 'wait|' + busStatus.nostrOpen + '|' + (busStatus.hostSeenAt ? 1 : 0);
    const c = g.cur;
    const sorted = g.players.slice().sort((a, b) => b.score - a.score);
    const rank = sorted.findIndex(p => p.pid === myPid) + 1;
    const connBad = busStatus.hostSeenAt && (Date.now() - busStatus.hostSeenAt > 12000) ? 1 : 0;
    const curKey = c ? [c.qid, c.buzzOpen, c.answeringPid, (c.lockedOut || []).indexOf(myPid), c.revealed, c.lastOutcome, c.lastDelta, c.pickIdx, myPickLocal].join(',') : '';
    const lobbyNames = g.phase === 'lobby' ? g.players.map(p => p.name).join(',') : '';
    return [g.phase, g.players.length, me.score, me.streak, rank, connBad, curKey, lobbyNames, g.winnerInfo ? g.winnerInfo.title : ''].join('|');
  }

  function clientRender(force) {
    if (mode !== 'client' || !clientJoined) return;
    if (clientG && clientG.cur) {
      clientG.cur.myPick = clientG.cur.answeringPid === myPid ? (myPickLocal >= 0 ? myPickLocal : clientG.cur.pickIdx) : -1;
    }
    const me = clientG && clientG.players ? clientG.players.find(p => p.pid === myPid) : null;
    const key = phoneRenderKey(me);
    if (!force && key === lastRenderKey) {
      updatePhoneTimerDom();
      return;
    }
    lastRenderKey = key;
    $app.innerHTML = Views.phonePlay(clientG || { room: clientRoom, phase: 'lobby', players: [] }, me || null, bus ? bus.getStatus() : busStatus, {});
    updatePhoneTimerDom();
  }

  function updatePhoneTimerDom() {
    if (mode !== 'client' || !clientG || !clientG.cur || !clientG.settings.timerSec) return;
    const c = clientG.cur;
    const total = clientG.settings.timerSec * 1000;
    let left = total;
    if (c.endsAtLocal && c.buzzOpen && !c.answeringPid) left = Math.max(0, c.endsAtLocal - Date.now());
    else if (c.answeringPid || c.revealed) left = 0;
    const f = document.getElementById('pTimerFill');
    const n = document.getElementById('pTimerNum');
    if (f) f.style.width = Math.max(0, Math.min(100, left / total * 100)) + '%';
    if (n) n.textContent = Math.ceil(left / 1000) + ' сек';
  }

  // ---------- Публичные методы для onclick ----------
  const App = {
    G,
    get mode() { return mode; },
    get bus() { return bus; },
    get clientG() { return clientG; },
    toast, closeModal,

    goTv() {
      Voice.unlock();
      Voice.sfx('click');
      startHost(urlRoom || '');
    },
    startHost(roomCode) { startHost(roomCode); },

    joinFromLanding() {
      Voice.unlock();
      const inp = document.getElementById('landingRoomInput');
      const code = (inp ? inp.value : '').toUpperCase().replace(/[^A-Z0-9]/g, '').trim();
      if (!code) { toast('Введи код комнаты с телевизора (4 цифры)'); return; }
      phoneLeaveCleanup();
      mode = 'client';
      clientRoom = code;
      renderPhoneJoin(code);
      try { history.replaceState({}, '', location.pathname + '?room=' + code); } catch (e) {}
    },

    joinRoomFromInput() {
      const inp = document.getElementById('roomInput');
      const code = (inp ? inp.value : '').toUpperCase().replace(/[^A-Z0-9]/g, '').trim();
      if (!code) { toast('Введи код с телевизора'); return; }
      clientRoom = code;
      try { history.replaceState({}, '', location.pathname + '?room=' + code); } catch (e) {}
      renderPhoneJoin(code);
    },

    pickNick(n) {
      myName = n;
      const inp = document.getElementById('nickInput');
      if (inp) inp.value = n;
      document.querySelectorAll('.nick-chip').forEach(b => {
        b.classList.toggle('sel', b.getAttribute('data-nick') === n);
      });
      Voice.sfx('click');
    },

    doJoin() {
      Voice.unlock();
      const inp = document.getElementById('nickInput');
      let name = inp ? inp.value.trim() : '';
      if (!name) {
        toast('Сначала введи своё имя!');
        if (inp) inp.focus();
        return;
      }
      myName = name.slice(0, 22);
      if (!myEmoji) {
        myEmoji = randOf(window.NY_EMOJIS || ['🎄']);
      }
      localStorage.setItem('nyq_name', myName);
      localStorage.setItem('nyq_emoji', myEmoji);
      try { sessionStorage.setItem('nyq_joined', clientRoom); } catch (e) {}
      clientJoined = true;
      clientG = null;
      lastRenderKey = '';
      connectClientBus();
      sendHelloNow();
      clientRender(true);
    },

    forceHello() {
      if (!bus) connectClientBus();
      sendHelloNow();
      Voice.sfx('click');
      toast('Сигнал отправлен на телевизор!');
    },

    buzz() {
      if (mode !== 'client' || !clientJoined || !bus || !clientG || clientG.phase !== 'question' || !clientG.cur) return;
      const c = clientG.cur;
      const now = Date.now();
      if (now - (App._lastBuzzAt || 0) < 350) return;
      if (!c.buzzOpen || c.answeringPid || c.revealed || (c.lockedOut || []).indexOf(myPid) >= 0) return;
      App._lastBuzzAt = now;
      Voice.unlock();
      Voice.sfx('buzz');
      if (navigator.vibrate) navigator.vibrate(60);
      bus.sendToHost({ t: 'buzz', pid: myPid, name: myName, emoji: myEmoji });
    },

    lobbyTestBuzz() {
      Voice.unlock();
      Voice.sfx('buzz');
      if (navigator.vibrate) navigator.vibrate(80);
      toast('Кнопка работает отлично! 🔥 В игре жми так же быстро!', 1800);
    },

    phonePick(idx) {
      if (!bus || !clientG || !clientG.cur || clientG.cur.answeringPid !== myPid) return;
      myPickLocal = idx;
      Voice.sfx('click');
      bus.sendToHost({ t: 'answer', pid: myPid, idx });
      clientRender(true);
    },

    phoneLeave() {
      phoneLeaveCleanup();
      try { sessionStorage.removeItem('nyq_joined'); } catch (e) {}
      myPid = 'p_' + Math.random().toString(36).slice(2, 12);
      try { sessionStorage.setItem('nyq_pid', myPid); } catch (e) {}
      myEmoji = randOf(window.NY_EMOJIS || ['🎄']);
      renderPhoneJoin(clientRoom);
    },

    startGame() { startGame(false); },
    setSetting(k, v) {
      G.settings[k] = v;
      saveSettings();
      renderHost(true);
      broadcastState();
    },
    pickCell(cat, pts) {
      if (G.phase !== 'board' || !G.board) return;
      const cell = G.board.cells.find(c => c.cat === cat && c.points === +pts);
      if (!cell || cell.used) return;
      const q = boardMap[cat + '_' + pts];
      if (q) openQuestion(q, cat + '_' + pts, false);
    },
    randomCell() {
      if (G.phase === 'question') {
        nextStep();
        return;
      }
      if (G.phase !== 'board' || !G.board) return;
      const free = G.board.cells.filter(c => !c.used);
      if (!free.length) { finishGame(); return; }
      const pick = randOf(free);
      const q = boardMap[pick.cat + '_' + pick.points];
      if (q) openQuestion(q, pick.cat + '_' + pick.points, false);
    },
    openBuzzersNow() { openBuzzersNow(); },
    lockBuzzersTemp() { lockBuzzersTemp(); },
    reopenBuzzers() { reopenBuzzers(); },
    judge(ok) { judge(ok); },
    showAnswer() { showAnswer(); },
    nextStep() { nextStep(); },
    finishGame() { finishGame(); },
    playAgain(same) { playAgain(same); },
    toLobby() { toLobby(); },

    toggleSfx() {
      Voice.unlock();
      Voice.setSfxOn(!Voice.getSfxOn());
      Voice.sfx('click');
      if (mode === 'host') renderHost(true);
      else if (mode === 'client' && clientJoined) clientRender(true);
    },
    cycleVoiceMode() {
      Voice.unlock();
      const cur = Voice.getVoiceMode();
      const next = cur === 'mp3' ? 'tts' : (cur === 'tts' ? 'off' : 'mp3');
      Voice.setVoiceMode(next);
      const names = { mp3: 'ElevenLabs MP3 (из файлов/кэша)', tts: 'MP3 + запасной голос браузера', off: 'Только звуки (без голоса)' };
      toast('Режим голоса: ' + names[next]);
      if (next !== 'off') Voice.speakText('Проверка голоса!');
      if (mode === 'host') renderHost(true);
    },

    fullscreen() {
      const el = document.documentElement;
      if (!document.fullscreenElement) {
        if (el.requestFullscreen) el.requestFullscreen().catch(() => {});
      } else if (document.exitFullscreen) {
        document.exitFullscreen().catch(() => {});
      }
    },

    goLanding() {
      clearInterval(tickInt);
      clearInterval(heartbeatInt);
      clearTimeout(warmupTimer);
      phoneLeaveCleanup();
      mode = 'landing';
      Voice.stop();
      try { history.replaceState({}, '', location.pathname); } catch (e) {}
      renderLanding();
    },

    copyLink() {
      const url = getQrUrl();
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(url).then(() => toast('Ссылка скопирована: ' + url), () => toast(url));
      } else toast(url);
    },

    editQrBase() {
      const cur = getQrBase();
      openModal(`
        <h3>Адрес сайта для QR-кода</h3>
        <p class="muted-note">Если сайт опубликован на GitHub Pages — сюда подставится адрес вида <b>https://ник.github.io/репо</b> автоматически.<br>
        Если ты открыл сайт через файл или localhost, телефоны по такому QR не зайдут! Впиши публичный адрес сайта или локальный IP компьютера (например <b>http://192.168.1.50:8080/</b>, запустив start_local.bat).</p>
        <input type="text" id="qrBaseInput" value="${Views.esc(cur)}" placeholder="https://ник.github.io/папка" style="padding:12px;border-radius:10px;background:#091026;color:#fff;border:1px solid #ffffff44;font-size:16px">
        <div style="display:flex;gap:10px;justify-content:flex-end">
          <button class="btn btn-sm btn-ghost" onclick="App.closeModal()">Отмена</button>
          <button class="btn btn-gold btn-sm" onclick="App.saveQrBase()">Сохранить</button>
        </div>`);
    },
    saveQrBase() {
      const v = document.getElementById('qrBaseInput').value.trim();
      if (v) localStorage.setItem('nyq_qrbase', v.endsWith('/') ? v : v + '/');
      else localStorage.removeItem('nyq_qrbase');
      closeModal();
      renderHost(true);
    },

    showHelp() {
      openModal(`
        <h3>Как запустить за 3 минуты</h3>
        <div class="p-info-card" style="line-height:1.55;font-size:15px">
          <b>1. Бесплатно на GitHub Pages (чтобы играть с любого интернета и по QR):</b><br>
          • Создай репозиторий на github.com и залей туда все файлы сайта (включая папку <code>vendor</code> и <code>.nojekyll</code>).<br>
          • Settings → Pages → Branch: <code>main</code>, папка <code>/ (root)</code> → Save.<br>
          • Через 1 минуту сайт откроется по адресу <code>https://ник.github.io/имя/</code>.<br>
          • Открой этот адрес на телеке → нажми «Включить на телевизоре» → телефоны сканируют QR.<br><br>
          <b>2. Быстро дома без GitHub (один Wi-Fi):</b><br>
          Запусти на компьютере файл <code>start_local.bat</code> — он откроет экран телевизора с правильным QR для домашнего Wi-Fi (комп и телефоны должны быть в одной Wi-Fi сети).<br><br>
          <b>3. Озвучка ElevenLabs:</b><br>
          Нажми «⚡ Озвучка ElevenLabs» → вставь свой API-ключ → выбери голос → «Пробная фраза» → «Озвучить всё». Фразы сохранятся в этом браузере. Либо положи готовые MP3 в папку <code>audio/</code> по списку <code>elevenlabs_phrases.txt</code>.
        </div>
        <div style="display:flex;justify-content:flex-end"><button class="btn btn-gold btn-sm" onclick="App.closeModal()">Понятно</button></div>
      `);
    }
  };
  window.App = App;

  // ---------- Быстрое нажатие «ЖМИ!» по касанию пальца (без задержки click) ----------
  document.addEventListener('pointerdown', e => {
    const b = e.target.closest && e.target.closest('#buzzerMain');
    if (b && mode === 'client' && !b.disabled) {
      e.preventDefault();
      App.buzz();
    }
  }, { passive: false });

  // Пробел на телефоне тоже жмёт кнопку
  document.addEventListener('keydown', e => {
    if (mode === 'client' && clientJoined && e.code === 'Space') {
      const tag = (e.target && e.target.tagName) || '';
      if (tag !== 'INPUT' && tag !== 'TEXTAREA') {
        e.preventDefault();
        App.buzz();
      }
    }
  });

  // Горячие клавиши телека
  document.addEventListener('keydown', e => {
    if (mode !== 'host') return;
    if (!$modal.classList.contains('hidden')) {
      if (e.key === 'Escape') closeModal();
      return;
    }
    const tag = (e.target && e.target.tagName) || '';
    if (tag === 'INPUT' || tag === 'SELECT' || tag === 'TEXTAREA') return;
    const k = e.key.toLowerCase();
    if (e.code === 'Space' || e.key === 'Enter') {
      e.preventDefault();
      Voice.unlock();
      if (G.phase === 'lobby') startGame();
      else if (G.phase === 'board') App.randomCell();
      else if (G.phase === 'question' && G.cur) {
        if (G.cur.revealed) nextStep();
        else if (!G.cur.buzzOpen && !G.cur.answeringPid) openBuzzersNow();
      }
    } else if (e.key === '1' || e.key === '=') {
      if (G.cur && G.cur.answeringPid) judge(true);
    } else if (e.key === '2' || e.key === '-') {
      if (G.cur && G.cur.answeringPid) judge(false);
    } else if (k === 'n' || k === 'т' || e.key === 'ArrowRight') {
      if (G.phase === 'question') nextStep();
    } else if (k === 'r' || k === 'к') {
      if (G.phase === 'question') openBuzzersNow();
    } else if (k === 'f' || k === 'а') {
      App.fullscreen();
    }
  });

  // Первое касание/клик где угодно включает звук браузера
  document.addEventListener('pointerdown', () => Voice.unlock(), { once: true });
  document.addEventListener('keydown', () => Voice.unlock(), { once: true });

  // Общий цикл для таймеров на телефоне (обновляет только DOM полоски и цифры)
  setInterval(() => {
    if (mode === 'client' && clientJoined) {
      // Проверка пропадания связи (меняет баннер раз в ~12 сек)
      const connBad = busStatus.hostSeenAt && (Date.now() - busStatus.hostSeenAt > 12000);
      if (connBad !== App._lastConnBad) {
        App._lastConnBad = connBad;
        clientRender(true);
      } else {
        updatePhoneTimerDom();
      }
    }
  }, 500);

  // Старт при загрузке
  Views.startSnow();
  if (forceHost) {
    startHost(urlRoom || '');
  } else if (urlRoom && (isCoarse || window.innerWidth < 820)) {
    clientRoom = urlRoom;
    let alreadyJoined = false;
    try { alreadyJoined = sessionStorage.getItem('nyq_joined') === urlRoom; } catch (e) {}
    const savedName = localStorage.getItem('nyq_name') || '';
    if (alreadyJoined && savedName) {
      // Автоматическое переподключение после перезагрузки страницы на телефоне — очки и имя сохраняются!
      myName = savedName;
      myEmoji = localStorage.getItem('nyq_emoji') || randOf(window.NY_EMOJIS || ['🎄']);
      mode = 'client';
      clientJoined = true;
      clientG = null;
      connectClientBus();
      clientRender(true);
    } else {
      renderPhoneJoin(urlRoom);
    }
  } else {
    renderLanding();
  }

})();
