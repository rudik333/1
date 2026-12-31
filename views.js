// Рендер интерфейсов (без фреймворков), QR-код локально, снег и конфетти.
(function () {
  const esc = s => String(s == null ? '' : s)
    .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;').replace(/'/g, '&#39;');

  const LETTERS = ['A', 'Б', 'В', 'Г']; // А-Б-В-Г кириллицей для вариантов
  const LETTERS_RU = ['А', 'Б', 'В', 'Г'];

  function drawQR(el, text) {
    if (!el) return;
    try {
      const qr = qrcode(0, 'M');
      qr.addData(text);
      qr.make();
      let svg;
      try { svg = qr.createSvgTag({ cellSize: 8, margin: 0, scalable: true }); }
      catch (e) { svg = qr.createSvgTag(8, 0); }
      el.innerHTML = svg;
    } catch (e) {
      el.innerHTML = '<div style="color:#000;font-weight:700;padding:10px">QR не создан:<br>' + esc(text) + '</div>';
    }
  }

  // ---------- Снег ----------
  function startSnow() {
    const c = document.getElementById('snowCanvas');
    if (!c) return;
    const ctx = c.getContext('2d');
    let W = 0, H = 0;
    const flakes = [];
    function resize() {
      W = c.width = window.innerWidth;
      H = c.height = window.innerHeight;
    }
    window.addEventListener('resize', resize);
    resize();
    for (let i = 0; i < 65; i++) {
      flakes.push({ x: Math.random() * W, y: Math.random() * H, r: 1 + Math.random() * 3.2, s: 0.4 + Math.random() * 1.1, a: 0.2 + Math.random() * 0.5, ph: Math.random() * 6.28 });
    }
    function loop(t) {
      ctx.clearRect(0, 0, W, H);
      ctx.fillStyle = '#ffffff';
      for (const f of flakes) {
        f.y += f.s;
        f.x += Math.sin(t * 0.001 + f.ph) * 0.5;
        if (f.y > H + 6) { f.y = -6; f.x = Math.random() * W; }
        ctx.globalAlpha = f.a;
        ctx.beginPath();
        ctx.arc(f.x, f.y, f.r, 0, Math.PI * 2);
        ctx.fill();
      }
      requestAnimationFrame(loop);
    }
    requestAnimationFrame(loop);
  }

  // ---------- Конфетти ----------
  const Confetti = (() => {
    let active = false, parts = [];
    const colors = ['#ffd65a', '#ef4444', '#10b981', '#3b82f6', '#f472b6', '#ffffff'];
    function burst() {
      active = true;
      parts = [];
      for (let i = 0; i < 180; i++) {
        parts.push({
          x: Math.random() * window.innerWidth,
          y: -20 - Math.random() * window.innerHeight * 0.6,
          w: 7 + Math.random() * 8, h: 5 + Math.random() * 7,
          vy: 2 + Math.random() * 3.5, vx: -1.5 + Math.random() * 3,
          rot: Math.random() * 6.28, vr: -0.15 + Math.random() * 0.3,
          col: colors[Math.floor(Math.random() * colors.length)]
        });
      }
      requestAnimationFrame(tick);
    }
    function tick() {
      const c = document.getElementById('confettiCanvas');
      if (!c) return;
      const ctx = c.getContext('2d');
      if (c.width !== window.innerWidth || c.height !== window.innerHeight) {
        c.width = window.innerWidth; c.height = window.innerHeight;
      }
      ctx.clearRect(0, 0, c.width, c.height);
      let alive = 0;
      for (const p of parts) {
        p.y += p.vy; p.x += p.vx; p.rot += p.vr;
        if (p.y < c.height + 30) alive++;
        ctx.save();
        ctx.translate(p.x, p.y);
        ctx.rotate(p.rot);
        ctx.fillStyle = p.col;
        ctx.fillRect(-p.w / 2, -p.h / 2, p.w, p.h);
        ctx.restore();
      }
      if (alive > 0 && active) requestAnimationFrame(tick);
      else { ctx.clearRect(0, 0, c.width, c.height); active = false; }
    }
    return { burst };
  })();

  function scoreStrip(players, compact) {
    const sorted = players.slice().sort((a, b) => b.score - a.score || a.joinedAt - b.joinedAt);
    const maxScore = sorted.length ? sorted[0].score : 0;
    return sorted.map(p => {
      const leader = p.score === maxScore && maxScore > 0;
      const cls = 'score-mini' + (leader ? ' leader' : '');
      return `<div class="${cls}"><span>${esc(p.emoji || '')} ${esc(p.name)}</span><span class="${p.score < 0 ? 'neg' : 'pos'}">${p.score}</span>${p.streak >= 2 ? `<span title="Подряд">🔥${p.streak}</span>` : ''}</div>`;
    }).join('') || '<div class="muted-note">Пока нет игроков</div>';
  }

  function netBadges(st) {
    const rtcOk = st.rtcConnected > 0;
    const nOk = st.nostrOpen > 0;
    return `<span class="pill" style="font-size:13px;padding:4px 10px">
      <span class="dot ${rtcOk ? 'ok' : 'warn'}"></span>P2P: ${st.rtcConnected}
      &nbsp;·&nbsp;<span class="dot ${nOk ? 'ok' : 'warn'}"></span>Резерв: ${st.nostrOpen}/${st.nostrTotal || 4}
    </span>`;
  }

  // ---------- TV: ЛОББИ ----------
  function tvLobby(G, st, qrText, baseUrl) {
    const s = G.settings;
    const isLocalhost = /^localhost$|^127\./.test(location.hostname);
    const showLanWarn = location.protocol === 'file:' || (isLocalhost && !qrText.includes('http://192.') && !qrText.includes('http://10.') && !qrText.includes('http://172.'));
    const chips = G.players.map(p => `<div class="player-chip"><span class="em">${esc(p.emoji)}</span>${esc(p.name)}</div>`).join('');
    return `
      <div class="tv-wrap">
        <div class="tv-top">
          <div class="tv-title">🎄 Новогодняя Викторина <small>· режим телевизора</small></div>
          <div style="display:flex;gap:8px;flex-wrap:wrap;align-items:center">
            ${netBadges(st)}
            <button class="btn btn-sm btn-ghost" onclick="App.cycleVoiceMode()" title="Режим голоса">🎙 ${voiceModeLabel()}</button>
            <button class="btn btn-sm btn-ghost" onclick="App.toggleSfx()">${Voice.getSfxOn() ? '🔊 Звуки' : '🔇 Без звука'}</button>
            <button class="btn btn-sm btn-gold" onclick="VoicePanel.open()">⚡ Озвучка ElevenLabs</button>
            <button class="btn btn-sm btn-ghost" onclick="App.fullscreen()">⛶ Экран</button>
            <button class="btn btn-sm btn-ghost" onclick="App.goLanding()">Меню</button>
          </div>
        </div>
        <div class="lobby-grid">
          <div class="qr-panel">
            <div class="qr-hint">📱 Наведи камеру на код</div>
            <div class="qr-box" id="qrBox"></div>
            <div class="room-code-big">${esc(G.room)}</div>
            <div class="room-url" id="roomUrlText">${esc(qrText)}</div>
            ${showLanWarn ? `<div style="font-size:13px;color:#fbbf24;line-height:1.35;padding:0 6px">⚠ Ты открыл сайт локально (${location.protocol === 'file:' ? 'файл' : 'localhost'}). С телефона по этому QR зайти нельзя, пока сайт не опубликован в интернете или не открыт по IP компьютера.<br><button class="btn btn-sm btn-ghost" style="margin-top:6px" onclick="App.editQrBase()">Изменить адрес для QR</button></div>` : `<button class="btn btn-sm btn-ghost" onclick="App.copyLink()">📋 Скопировать ссылку</button> <button class="btn btn-sm btn-ghost" onclick="App.editQrBase()">✎ Адрес QR</button>`}
          </div>
          <div class="players-panel">
            <div class="players-count"><span>👥 Игроков: <b style="color:#ffd65a">${G.players.length}</b></span><span style="font-size:.6em;color:#9fb0e8">Заходи в любой момент!</span></div>
            <div class="players-grid">${chips || '<div style="color:#8fa3e0;font-size:22px">Ждём игроков... Отсканируйте QR код на телефоне!<br>Код комнаты: <b style="color:#ffd65a">' + esc(G.room) + '</b></div>'}</div>
            <div class="settings-bar">
              <label>Режим:
                <select class="select-input" onchange="App.setSetting('boardMode', this.value)">
                  <option value="board" ${s.boardMode === 'board' ? 'selected' : ''}>Поле вопросов (выбор клеток)</option>
                  <option value="seq" ${s.boardMode === 'seq' ? 'selected' : ''}>По порядку (авто-вопросы)</option>
                </select>
              </label>
              <label>Категорий:
                <select class="select-input" onchange="App.setSetting('numCats', +this.value)">
                  ${[4, 6, 8].map(n => `<option value="${n}" ${s.numCats === n ? 'selected' : ''}>${n}</option>`).join('')}
                </select>
              </label>
              <label id="seqCountLabel" class="${s.boardMode === 'seq' ? '' : 'hidden'}">Вопросов:
                <select class="select-input" onchange="App.setSetting('seqCount', +this.value)">
                  ${[10, 15, 20, 30].map(n => `<option value="${n}" ${s.seqCount === n ? 'selected' : ''}>${n}</option>`).join('')}
                </select>
              </label>
              <label><input type="checkbox" ${s.penalty ? 'checked' : ''} onchange="App.setSetting('penalty', this.checked)"> Штраф за ошибку (−очки)</label>
              <label><input type="checkbox" ${s.autoJudge ? 'checked' : ''} onchange="App.setSetting('autoJudge', this.checked)"> Ответ с телефона засчитывать сам</label>
              <label>Таймер:
                <select class="select-input" onchange="App.setSetting('timerSec', +this.value)">
                  ${[0, 15, 20, 30, 45].map(n => `<option value="${n}" ${s.timerSec === n ? 'selected' : ''}>${n ? n + ' сек' : 'без таймера'}</option>`).join('')}
                </select>
              </label>
            </div>
            <div class="lobby-actions">
              <button class="btn btn-gold lobby-start-btn" onclick="App.startGame()">▶ НАЧАТЬ ИГРУ</button>
            </div>
            <div class="hotkey-hint">На телеке работают клавиши: <b>Пробел</b> — начать/следующий/ЖМИ! · <b>1</b> — Верно · <b>2</b> — Ошибка · <b>N</b> — дальше · <b>F</b> — полный экран</div>
          </div>
        </div>
      </div>`;
  }

  function voiceModeLabel() {
    const m = Voice.getVoiceMode();
    return m === 'mp3' ? 'Голос: ElevenLabs MP3' : (m === 'tts' ? 'Голос: MP3 + браузер' : 'Без голоса (звуки)');
  }

  // ---------- TV: ДОСКА ----------
  function tvBoard(G, st) {
    const b = G.board;
    const nCats = b.cats.length;
    const used = b.cells.filter(c => c.used).length;
    const total = b.cells.length;
    const cellsByKey = {};
    b.cells.forEach(c => { cellsByKey[c.cat + '_' + c.points] = c; });
    let html = `<div class="board-grid" style="--cats:${nCats}">`;
    b.cats.forEach(c => {
      html += `<div class="board-cat"><span class="ico">${esc(c.icon)}</span><span>${esc(c.title)}</span></div>`;
    });
    [100, 200, 300, 400, 500].forEach(pts => {
      b.cats.forEach(c => {
        const cell = cellsByKey[c.id + '_' + pts];
        const u = cell && cell.used;
        html += `<button class="cell-btn ${u ? 'used' : ''}" onclick="App.pickCell('${c.id}',${pts})" ${u ? 'disabled' : ''}>${pts}</button>`;
      });
    });
    html += '</div>';
    return `
      <div class="tv-wrap">
        <div class="board-top">
          <div class="tv-title">🎄 Выбирайте вопрос! <small>Открыто ${total - used} из ${total}</small></div>
          <div style="display:flex;gap:8px;flex-wrap:wrap">
            ${netBadges(st)}
            <button class="btn btn-sm btn-gold" onclick="App.randomCell()">🎲 Случайный (Пробел)</button>
            <button class="btn btn-sm btn-ghost" onclick="App.toggleSfx()">${Voice.getSfxOn() ? '🔊' : '🔇'}</button>
            <button class="btn btn-sm btn-gold" onclick="VoicePanel.open()">⚡ ElevenLabs</button>
            <button class="btn btn-sm btn-ghost" onclick="App.finishGame()">🏆 Итоги</button>
            <button class="btn btn-sm btn-ghost" onclick="App.toLobby()">Лобби</button>
            <button class="btn btn-sm btn-ghost" onclick="App.fullscreen()">⛶</button>
          </div>
        </div>
        ${html}
        <div class="bottom-score-row">${scoreStrip(G.players)}</div>
      </div>`;
  }

  // ---------- TV: ВОПРОС ----------
  function tvQuestion(G, st) {
    const c = G.cur;
    if (!c) return tvBoard(G, st);
    const answeringPlayer = c.answeringPid ? G.players.find(p => p.pid === c.answeringPid) : null;
    const aName = answeringPlayer ? answeringPlayer.name : '';

    let bannerCls = 'stage-wait', bannerHtml = '';
    if (c.revealed) {
      bannerCls = c.lastOutcome === 'timeout' ? 'stage-timeout' : (c.lastOutcome === 'correct' ? 'stage-reveal' : 'stage-timeout');
      if (c.lastOutcome === 'correct') {
        bannerHtml = `🎉 Верно! ${esc(c.answererName || aName)} +${c.points}${c.streakMsg ? `<div style="width:100%;font-size:.65em;color:#fef08a;margin-top:6px">${esc(c.streakMsg)}</div>` : ''}`;
      } else if (c.lastOutcome === 'timeout') {
        bannerHtml = `⏰ Время вышло! Правильный ответ: «${esc(c.options[c.a])}»`;
      } else {
        bannerHtml = `✅ Правильный ответ: «${esc(c.options[c.a])}»`;
      }
    } else if (c.answeringPid) {
      bannerCls = 'stage-buzz';
      bannerHtml = `🎤 ОТВЕЧАЕТ: ${esc(aName)}! ${c.pickIdx >= 0 ? `<span style="font-size:.62em;background:rgba(0,0,0,.18);padding:4px 14px;border-radius:12px">Выбрал: «${esc(c.options[c.pickIdx])}»</span>` : ''}`;
    } else if (c.buzzOpen) {
      bannerCls = 'stage-open';
      bannerHtml = `${c.flashMsg ? esc(c.flashMsg) : '🔔 ПЕРВАЯ! ЖМИ!'} ${c.lockedOut.length && !c.flashMsg ? `<span style="font-size:.55em">(уже ошиблись: ${c.lockedOut.length})</span>` : ''}`;
    } else {
      bannerCls = 'stage-wait';
      bannerHtml = `👀 Читай внимательно! Кнопка «ЖМИ!» включится через секунду...`;
    }

    const opts = c.options.map((o, i) => {
      let cls = 'opt-btn-view';
      if (c.revealed) {
        if (i === c.a) cls += ' correct';
        else if (i === c.lastWrongIdx && i !== c.a) cls += ' wrong-pick';
      } else if (c.answeringPid && i === c.pickIdx) {
        cls += ' host-btn-active';
      } else if (!c.answeringPid && c.lastWrongIdx === i && i !== c.a) {
        cls += ' wrong-pick';
      }
      return `<div class="${cls}"><span class="opt-letter">${LETTERS_RU[i]}</span><span>${esc(o)}</span></div>`;
    }).join('');

    let hostBtns = '';
    if (c.revealed) {
      hostBtns = `<button class="btn btn-gold" onclick="App.nextStep()">➡ ДАЛЬШЕ (Пробел)</button>`;
    } else if (c.answeringPid) {
      hostBtns = `
        <button class="btn btn-green" onclick="App.judge(true)">✔ Верно +${c.points} (1)</button>
        <button class="btn btn-red" onclick="App.judge(false)">✘ Ошибка ${G.settings.penalty ? '−' + c.points : '0'} (2)</button>
        <button class="btn btn-ghost" onclick="App.reopenBuzzers()">🔔 Вернуть кнопки всем</button>
        <button class="btn btn-ghost" onclick="App.showAnswer()">👁 Показать ответ</button>`;
    } else if (c.buzzOpen) {
      hostBtns = `
        <button class="btn btn-ghost" onclick="App.lockBuzzersTemp()">✋ Закрыть кнопки</button>
        <button class="btn btn-ghost" onclick="App.showAnswer()">👁 Показать ответ</button>
        <button class="btn btn-gold" onclick="App.nextStep()">➡ Следующий (N)</button>`;
    } else {
      hostBtns = `
        <button class="btn btn-green" onclick="App.openBuzzersNow()">🔔 ЖМИ! — открыть сейчас (Пробел)</button>
        <button class="btn btn-ghost" onclick="App.showAnswer()">👁 Показать ответ</button>
        <button class="btn btn-gold" onclick="App.nextStep()">➡ Следующий (N)</button>`;
    }

    const maxT = Math.max(1, (c.timeLeftMs != null && G.settings.timerSec ? G.settings.timerSec * 1000 : 1));
    return `
      <div class="tv-wrap">
        <div class="q-topbar">
          <div class="cat-pill">${esc(c.icon)} ${esc(c.catTitle)} <span class="pts">• ${c.points}</span></div>
          <div class="timer-wrap" style="${G.settings.timerSec ? '' : 'display:none'}">
            <div class="timer-bar-bg"><div class="timer-bar-fill" id="tvTimerFill"></div></div>
            <div class="timer-num" id="tvTimerNum">${G.settings.timerSec}</div>
          </div>
          <div style="display:flex;gap:8px;flex-wrap:wrap">
            ${netBadges(st)}
            <button class="btn btn-sm btn-ghost" onclick="App.cycleVoiceMode()">🎙 ${voiceModeLabel()}</button>
            <button class="btn btn-sm btn-gold" onclick="VoicePanel.open()">⚡ ElevenLabs</button>
            <button class="btn btn-sm btn-ghost" onclick="App.finishGame()">🏆 Итоги</button>
            <button class="btn btn-sm btn-ghost" onclick="App.fullscreen()">⛶</button>
          </div>
        </div>
        <div class="q-card">
          <h2 class="q-text">${esc(c.q)}</h2>
          <div class="options-grid">${opts}</div>
          ${c.revealed && c.note ? `<div style="color:#ffd65a;font-size:clamp(16px,1.5vw,24px);font-weight:700">${esc(c.note)}</div>` : ''}
        </div>
        <div class="stage-banner ${bannerCls}">${bannerHtml}</div>
        <div class="host-bar">${hostBtns}</div>
        <div class="bottom-score-row">${scoreStrip(G.players)}</div>
      </div>`;
  }

  // ---------- TV: ПОБЕДИТЕЛЬ ----------
  function tvWinner(G, st) {
    const w = G.winnerInfo || {};
    return `
      <div class="tv-wrap">
        <div class="tv-top">
          <div class="tv-title">🏆 Итоги игры</div>
          <div style="display:flex;gap:8px;flex-wrap:wrap">
            <button class="btn btn-sm btn-gold" onclick="App.playAgain(false)">🔄 Играть ещё раз (новый состав/настройки)</button>
            <button class="btn btn-sm btn-green" onclick="App.playAgain(true)">⚡ Тот же состав — сразу начать</button>
            <button class="btn btn-sm btn-ghost" onclick="App.fullscreen()">⛶</button>
          </div>
        </div>
        <div class="winner-box">
          <div class="winner-crown">${w.title === 'никто не лидировал!' ? '🎄' : '👑'}</div>
          <h1 class="winner-title">${esc(w.title || 'Игра окончена!')}</h1>
          <div class="winner-sub">${esc(w.sub || '')}</div>
          <div class="podium">
            ${G.players.slice().sort((a, b) => b.score - a.score).slice(0, 3).map((p, i) => `
              <div class="podium-card p${i + 1}">
                <div style="font-size:44px">${i === 0 ? '🥇' : (i === 1 ? '🥈' : '🥉')}</div>
                <div style="font-size:24px;font-weight:800">${esc(p.emoji)} ${esc(p.name)}</div>
                <div class="podium-score">${p.score}</div>
                ${p.bestStreak >= 3 ? `<div class="pill" style="font-size:14px">🔥 Три верных подряд! (макс. ${p.bestStreak})</div>` : ''}
              </div>`).join('')}
          </div>
          ${w.lastPlace ? `<div class="winner-sub" style="font-size:24px;color:#fca5a5">Последнее место: ${esc(w.lastPlace)} 🙈</div>` : ''}
          <div class="bottom-score-row" style="margin-top:1vh">${scoreStrip(G.players)}</div>
        </div>
      </div>`;
  }

  // ---------- Телефон: вход ----------
  function phoneJoin(opts) {
    const room = opts.room || '';
    return `
      <div class="phone-wrap" style="justify-content:center;gap:14px">
        <div style="text-align:center">
          <div style="font-size:56px">🎄🎅🎄</div>
          <h1 style="margin:4px 0;color:#ffd65a;font-size:32px">Новогодняя Викторина</h1>
          <div class="pill" style="margin-top:6px">Код комнаты: <b style="color:#ffd65a;font-size:22px;letter-spacing:2px">${esc(room || '—')}</b></div>
        </div>
        ${!room ? `<div class="p-info-card" style="display:flex;gap:8px;align-items:center"><input class="nick-input" id="roomInput" inputmode="numeric" maxlength="6" placeholder="КОД С ТЕЛЕКА" style="font-size:22px;letter-spacing:3px"><button class="btn btn-sm btn-gold" onclick="App.joinRoomFromInput()">ОК</button></div>` : ''}
        <div class="p-info-card">
          <div style="font-weight:800;font-size:20px;color:#ffe494;margin-bottom:10px;text-align:center">Как тебя зовут?</div>
          <input class="nick-input" id="nickInput" maxlength="22" value="${esc(opts.name || '')}" placeholder="Введи своё имя" autocomplete="name" required>
          <div style="font-size:13px;color:#9fb0e8;margin-top:8px;text-align:center">Имя будет видно на телевизоре и в таблице очков.</div>
        </div>
        <button class="btn btn-gold" style="font-size:26px;padding:20px;width:100%" onclick="App.doJoin()">ВОЙТИ В ИГРУ ▶</button>
        <button class="btn btn-ghost btn-sm" onclick="App.goLanding()">← На главную</button>
      </div>`;
  }

  // ---------- Телефон: игра ----------
  function phonePlay(G, me, st, localState) {
    if (!me) return phoneWaiting(G, st);
    const myRankSorted = G.players.slice().sort((a, b) => b.score - a.score || a.joinedAt - b.joinedAt);
    const myRank = myRankSorted.findIndex(p => p.pid === me.pid) + 1;
    const connBad = st.hostSeenAt && (Date.now() - st.hostSeenAt > 12000);
    const head = `
      ${connBad ? `<div style="background:#b45309;border-radius:12px;padding:8px;text-align:center;font-weight:800;font-size:14px">⚠ Слабая связь с экраном... Переподключаемся (проверь интернет)</div>` : ''}
      <div class="p-head">
        <div class="p-name"><span>${esc(me.emoji)}</span><span class="nm">${esc(me.name)}</span></div>
        <div style="display:flex;gap:6px;align-items:center">
          ${me.streak >= 2 ? `<div class="pill" style="font-size:15px;padding:4px 10px;color:#fbbf24">🔥${me.streak}</div>` : ''}
          <div class="p-score">${me.score}</div>
        </div>
      </div>`;

    if (G.phase === 'lobby') {
      return `<div class="phone-wrap">
        ${head}
        <div class="p-info-card" style="text-align:center;padding:16px">
          <div style="font-size:40px">✅</div>
          <div style="font-size:24px;font-weight:900;color:#34d399">Ты в игре!</div>
          <div style="color:#b9c6f5;margin-top:4px">Смотри на телевизор.<br>Игроков сейчас: <b style="color:#ffd65a">${G.players.length}</b></div>
        </div>
        <button class="buzzer-btn buzzer-open" id="lobbyTestBtn" onclick="App.lobbyTestBuzz()">ТВОЯ КНОПКА<small>— ЖМИ! (проверка звука)</small></button>
        <div class="p-info-card">
          <div style="font-weight:800;color:#ffe494;margin-bottom:8px">Уже за столом (${G.players.length}):</div>
          <div style="display:flex;flex-wrap:wrap;gap:6px">${G.players.slice(0, 18).map(p => `<span class="pill" style="font-size:13px;padding:4px 10px">${esc(p.emoji)} ${esc(p.name)}</span>`).join('')}</div>
        </div>
      </div>`;
    }

    if (G.phase === 'winner') {
      const w = G.winnerInfo || {};
      return `<div class="phone-wrap">
        ${head}
        <div class="p-info-card" style="text-align:center;padding:22px">
          <div style="font-size:64px">${w.title === 'никто не лидировал!' ? '🎄' : '🏆'}</div>
          <div style="font-size:30px;font-weight:900;color:#ffd65a;text-transform:uppercase">${esc(w.title)}</div>
          <div style="color:#c7d2fe;margin-top:8px">${esc(w.sub || '')}</div>
          ${w.lastPlace ? `<div style="margin-top:12px;color:#fca5a5;font-weight:700">Последнее место: ${esc(w.lastPlace)}</div>` : ''}
        </div>
        <div class="p-info-card">
          <div class="p-score-list">
            ${myRankSorted.map((p, i) => `<div class="p-score-row ${p.pid === me.pid ? 'me' : ''}"><span>${i + 1}. ${esc(p.emoji)} ${esc(p.name)}</span><span>${p.score}</span></div>`).join('')}
          </div>
        </div>
      </div>`;
    }

    if (G.phase === 'board' || !G.cur) {
      return `<div class="phone-wrap">
        ${head}
        <div class="p-info-card" style="text-align:center">
          <div style="font-size:34px">📺</div>
          <div style="font-size:21px;font-weight:800;color:#ffe494">Смотри на телевизор!</div>
          <div style="color:#b9c6f5;font-size:15px;margin-top:4px">Ведущий выбирает вопрос. Как только откроется вопрос — жми кнопку первым!</div>
        </div>
        <div class="p-info-card">
          <div style="font-weight:800;color:#ffe494;margin-bottom:8px">Счёт игроков:</div>
          <div class="p-score-list">
            ${myRankSorted.slice(0, 10).map((p, i) => `<div class="p-score-row ${p.pid === me.pid ? 'me' : ''}"><span>${i + 1}. ${esc(p.emoji)} ${esc(p.name)}</span><span>${p.score}</span></div>`).join('')}
          </div>
        </div>
      </div>`;
    }

    // phase === 'question'
    const c = G.cur;
    const amAnswering = c.answeringPid === me.pid && !!me.pid;
    const amLocked = (c.lockedOut || []).includes(me.pid);
    let bCls, bHtml, bDisabled = false, showOpts = false;

    if (c.revealed) {
      bCls = 'buzzer-done';
      if (c.lastOutcome === 'correct') bHtml = `🎉 ВЕРНО!<small>${esc(c.answererName || '')} +${c.points}</small>`;
      else bHtml = `ОТВЕТ ОТКРЫТ<small>Смотри на телек</small>`;
    } else if (amAnswering) {
      bCls = 'buzzer-myturn';
      bHtml = `ТЫ ОТВЕЧАЕШЬ!<small>Ответь вслух или ткни вариант ниже 👇</small>`;
      showOpts = true;
    } else if (c.answeringPid) {
      const ap = G.players.find(p => p.pid === c.answeringPid);
      bCls = 'buzzer-other';
      bHtml = `ОТВЕЧАЕТ<small>${esc(ap ? ap.name : 'игрок')}</small>`;
      bDisabled = true;
    } else if (amLocked) {
      bCls = 'buzzer-out';
      bHtml = `ТЫ УЖЕ ОТВЕТИЛ НЕВЕРНО<small>Ты ошибся — жди следующий вопрос 😄</small>`;
      bDisabled = true;
    } else if (c.buzzOpen) {
      bCls = 'buzzer-open';
      bHtml = `ЖМИ!<small>ТВОЯ КНОПКА — КТО ПЕРВЫЙ?</small>`;
    } else {
      bCls = 'buzzer-wait';
      bHtml = `ГОТОВЬСЯ...<small>Читай вопрос на экране!</small>`;
      bDisabled = true;
    }

    let optionsHtml = '';
    if (showOpts) {
      optionsHtml = `<div class="p-options">${c.options.map((o, i) =>
        `<button class="p-opt ${c.myPick === i ? 'sel' : ''}" onclick="App.phonePick(${i})"><b>${LETTERS_RU[i]}</b> ${esc(o)}</button>`
      ).join('')}</div>`;
    }
    if (c.revealed) {
      const myCorrect = c.lastOutcome === 'correct' && c.lastWinnerPid === me.pid;
      optionsHtml = `<div class="p-info-card" style="border-color:${myCorrect ? '#34d399' : '#ffd65a'};text-align:center">
        <div style="font-size:14px;color:#b9c6f5">Правильный ответ</div>
        <div style="font-size:22px;font-weight:900;color:#34d399;margin-top:2px">${LETTERS_RU[c.a]}. ${esc(c.options[c.a])}</div>
        ${c.lastDeltaPid === me.pid && c.lastDelta ? `<div style="font-size:30px;font-weight:900;color:${c.lastDelta > 0 ? '#ffd65a' : '#f87171'};margin-top:4px">${c.lastDelta > 0 ? '+' + c.lastDelta : c.lastDelta} очков!</div>` : ''}
      </div>`;
    }

    return `<div class="phone-wrap">
      ${head}
      <div class="p-info-card">
        <div style="display:flex;justify-content:space-between;font-size:13px;color:#ffd65a;font-weight:800;margin-bottom:6px">
          <span>${esc(c.icon)} ${esc(c.catTitle)} • ${c.points}</span>
          ${G.settings.timerSec ? `<span id="pTimerNum">${G.settings.timerSec} сек</span>` : ''}
        </div>
        <div class="p-q-mini">${esc(c.q)}</div>
        ${G.settings.timerSec ? `<div class="timer-bar-bg" style="margin-top:8px;height:8px"><div class="timer-bar-fill" id="pTimerFill"></div></div>` : ''}
      </div>
      <button class="buzzer-btn ${bCls}" id="buzzerMain" onclick="App.buzz()" ${bDisabled ? 'disabled' : ''}>${bHtml}</button>
      ${optionsHtml}
      <div style="display:flex;justify-content:space-between;align-items:center;font-size:13px;color:#8fa3e0;padding:0 4px">
        <span>Место: <b style="color:#ffd65a">#${myRank || '—'}</b> из ${G.players.length}</span>
        <button class="btn btn-sm btn-ghost" style="padding:4px 10px;font-size:12px" onclick="App.phoneLeave()">Выйти / сменить имя</button>
      </div>
    </div>`;
  }

  function phoneWaiting(G, st) {
    return `<div class="phone-wrap" style="justify-content:center;text-align:center;gap:18px">
      <div style="font-size:70px">📡</div>
      <h2 style="margin:0;color:#ffd65a;font-size:28px">Подключаемся к телевизору...</h2>
      <div class="p-info-card" style="color:#c7d2fe;line-height:1.5">
        Комната: <b style="color:#ffd65a;font-size:24px">${esc(G.room)}</b><br>
        Если связь не появляется 15 секунд — проверь, что интернет включён и на телевизоре открыта эта комната.
      </div>
      <div class="p-info-card" style="font-size:14px;color:#9fb0e8">${netBadges(st)}</div>
      <button class="btn btn-gold" onclick="App.forceHello()">🔄 Подключиться сейчас</button>
      <button class="btn btn-ghost" onclick="App.phoneLeave()">← Изменить код или имя</button>
    </div>`;
  }

  window.Views = {
    esc, drawQR, startSnow, Confetti, tvLobby, tvBoard, tvQuestion, tvWinner,
    phoneJoin, phonePlay, phoneWaiting, LETTERS_RU
  };
})();
