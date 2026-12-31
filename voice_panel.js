// Панель ElevenLabs для телека: генерация MP3 по API-ключу в кэш браузера,
// выгрузка MP3 в папку audio/ и скачивание списка фраз.
(function () {
  let stopFlag = false;
  let running = false;
  const lastGenBlobs = new Map();

  function open() {
    window.App && window.App.closeModal(false); // закрыть если было (не сбрасывая running)
    const cfg = Voice.getElConfig();
    document.getElementById('modalBox').innerHTML = `
      <div style="display:flex;justify-content:space-between;align-items:center;gap:10px">
        <h3>🎙 Озвучка через ElevenLabs</h3>
        <button class="btn btn-sm btn-ghost" onclick="App.closeModal()">✕ Закрыть</button>
      </div>
      <div class="muted-note">
        Без всякого ИИ в самой игре — просто готовые голосовые MP3! Сгенерируй фразы ниже по своему ключу ElevenLabs:
        они сохранятся <b>в кэше этого браузера на телеке</b> и будут звучать мгновенно (даже без интернета в разгар вечера).<br>
        Ключ хранится только в <code>localStorage</code> этого устройства и <b>не записывается</b> ни в какие файлы сайта.
      </div>
      <label>1. API-ключ ElevenLabs (с elevenlabs.io → Profile → API Keys)
        <input type="password" id="elKey" placeholder="sk_..." value="${Views.esc(cfg.apiKey)}" autocomplete="off">
      </label>
      <div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">
        <label>Модель (для русского — multilingual_v2)
          <select class="select-input" id="elModel">
            <option value="eleven_multilingual_v2" ${cfg.modelId === 'eleven_multilingual_v2' ? 'selected' : ''}>eleven_multilingual_v2 (лучший русский)</option>
            <option value="eleven_turbo_v2_5" ${cfg.modelId === 'eleven_turbo_v2_5' ? 'selected' : ''}>eleven_turbo_v2_5 (быстрая)</option>
            <option value="eleven_flash_v2_5" ${cfg.modelId === 'eleven_flash_v2_5' ? 'selected' : ''}>eleven_flash_v2_5 (очень быстрая)</option>
          </select>
        </label>
        <label>Голос (можно выбрать из своих или вставить Voice ID ниже)
          <div style="display:flex;gap:6px">
            <select class="select-input" id="elVoiceSelect" style="flex:1" onchange="document.getElementById('elVoiceId').value=this.value">
              <option value="">— загрузи список кнопкой справа —</option>
            </select>
            <button class="btn btn-sm" onclick="VoicePanel.loadVoices()">Список</button>
          </div>
        </label>
      </div>
      <label>Voice ID выбранного голоса (для русского можно взять любой голос с фильтром Russian на elevenlabs.io/voice-library)
        <input type="text" id="elVoiceId" placeholder="Например: 21m00Tcm4TlvDq8ikWAM" value="${Views.esc(cfg.voiceId)}">
      </label>
      <div style="display:flex;gap:10px;flex-wrap:wrap">
        <button class="btn btn-sm" onclick="VoicePanel.saveCfg(true)">💾 Сохранить настройки</button>
        <button class="btn btn-sm btn-gold" id="elTestBtn" onclick="VoicePanel.testVoice()">🔊 Пробная фраза</button>
      </div>
      <hr style="width:100%;border:none;border-top:1px solid #ffffff22;margin:4px 0">
      <div style="font-weight:800;color:#ffe494;font-size:17px">2. Пакетная озвучка всех вопросов и реплик</div>
      <label>Что озвучиваем
        <select class="select-input" id="elScope" onchange="VoicePanel.updateCountLabel()">
          <option value="all">Все 120 вопросов + 8 фраз ведущего (~88 фраз)</option>
          <option value="game" ${window.App && App.G && App.G.phase !== 'lobby' ? '' : ''}>Только вопросы текущей игры (если игра ещё не начата — все)</option>
          <option value="cues">Только фразы ведущего (8 штук — самое быстрое)</option>
        </select>
      </label>
      <label class="inline"><input type="checkbox" id="elOverwrite"> Перезаписывать уже сгенерированные (тратит символы)</label>
      <div id="elProgressText" class="muted-note">Готово к запуску. На бесплатном тарифе ElevenLabs около 10 000 символов в месяц — все вопросы обычно влезают!</div>
      <div class="progress-outer"><div class="progress-inner" id="elProgressBar"></div></div>
      <div style="display:flex;gap:10px;flex-wrap:wrap">
        <button class="btn btn-green" id="elGenBtn" onclick="VoicePanel.generateAll()">🚀 Озвучить всё в кэш телека</button>
        <button class="btn btn-red btn-sm" id="elStopBtn" onclick="VoicePanel.stop()" disabled>⏹ Стоп</button>
      </div>
      <div style="display:flex;gap:10px;flex-wrap:wrap">
        <button class="btn btn-sm btn-gold" onclick="VoicePanel.exportToFolder()">📥 Скачать MP3 в папку audio (для GitHub)</button>
        <button class="btn btn-sm btn-ghost" onclick="VoicePanel.downloadPhrasesTxt()">📄 Скачать список фраз для сайта elevenlabs.io</button>
      </div>
      <div class="muted-note">
        <b>Как работает на вечеринке:</b> нажми «Пробная фраза», убедись, что звук слышен на телевизоре, и запусти «Озвучить всё».
        Пока телевизор открыт в этом браузере — озвучка будет играть из памяти. Если откроешь сайт в другом браузере — скачай MP3 кнопкой «Скачать MP3 в папку audio» и положи их на GitHub в папку <code>audio/</code>: сайт сам подхватит их по именам.
      </div>
    `;
    document.getElementById('modal').classList.remove('hidden');
    if (cfg.voiceId) document.getElementById('elVoiceSelect').innerHTML = `<option value="${Views.esc(cfg.voiceId)}" selected>Текущий голос</option>`;
  }

  function saveCfg(silent) {
    const prev = Voice.getElConfig();
    const apiKey = document.getElementById('elKey').value.trim() || prev.apiKey;
    const voiceId = document.getElementById('elVoiceId').value.trim();
    const modelId = document.getElementById('elModel').value;
    Voice.setElConfig({ apiKey, voiceId, modelId });
    if (!silent && window.App) App.toast('Настройки ElevenLabs сохранены');
  }

  async function loadVoices() {
    saveCfg(true);
    const sel = document.getElementById('elVoiceSelect');
    sel.innerHTML = '<option value="">Загрузка...</option>';
    try {
      const list = await Voice.elListVoices();
      const cur = document.getElementById('elVoiceId').value.trim();
      sel.innerHTML = list.map(v => `<option value="${Views.esc(v.id)}" ${v.id === cur ? 'selected' : ''}>${Views.esc(v.name)}</option>`).join('') || '<option value="">Нет голосов</option>';
      if (!cur && list.length) document.getElementById('elVoiceId').value = list[0].id;
      App.toast('Загружено голосов: ' + list.length);
    } catch (e) {
      sel.innerHTML = '<option value="">Ошибка загрузки</option>';
      App.toast('Ошибка: ' + e.message);
    }
  }

  async function testVoice() {
    saveCfg(true);
    const btn = document.getElementById('elTestBtn');
    btn.disabled = true;
    btn.textContent = '⏳ Генерируем...';
    try {
      await Voice.previewText('С Новым годом! Внимание... Жми кнопку! Правильно!');
    } catch (e) {
      App.toast('Ошибка ElevenLabs: ' + e.message);
    } finally {
      btn.disabled = false;
      btn.textContent = '🔊 Пробная фраза';
    }
  }

  function pickPhrases(scope) {
    const all = Voice.allPhrases();
    if (scope === 'cues') return all.filter(p => p.key.indexOf('cue_') === 0);
    if (scope === 'game' && window.App && App.G && App.G.questionPoolIds && App.G.questionPoolIds.length) {
      const set = new Set(App.G.questionPoolIds.map(id => 'q_' + id));
      return all.filter(p => p.key.indexOf('cue_') === 0 || set.has(p.key));
    }
    return all;
  }

  function updateCountLabel() {
    const scope = document.getElementById('elScope').value;
    const list = pickPhrases(scope);
    const chars = list.reduce((s, x) => s + x.text.length, 0);
    document.getElementById('elProgressText').textContent = `Фраз: ${list.length}, примерно ${chars} символов. Не забудь нажать «Сохранить настройки»!`;
  }

  async function generateAll() {
    if (running) return;
    saveCfg(true);
    const scope = document.getElementById('elScope').value;
    const overwrite = document.getElementById('elOverwrite').checked;
    const list = pickPhrases(scope);
    running = true;
    stopFlag = false;
    document.getElementById('elGenBtn').disabled = true;
    document.getElementById('elStopBtn').disabled = false;
    const bar = document.getElementById('elProgressBar');
    const txt = document.getElementById('elProgressText');
    let done = 0, skipped = 0, errors = 0;
    const queue = list.slice();

    async function worker() {
      while (queue.length && !stopFlag) {
        const item = queue.shift();
        try {
          const r = await Voice.generateAndCache(item.key, item.text, overwrite);
          if (r === 'cached') skipped++; else done++;
        } catch (e) {
          errors++;
          if (/429|rate/i.test(e.message)) {
            await new Promise(r => setTimeout(r, 4000));
            queue.push(item); // повторим позже
            if (errors > 25) { stopFlag = true; }
          }
        }
        const totalDone = done + skipped + errors;
        bar.style.width = Math.min(100, (totalDone / list.length) * 100) + '%';
        txt.textContent = `Обработано ${totalDone} из ${list.length}: новых ${done}, уже было ${skipped}, ошибок ${errors}.` + (stopFlag ? ' Остановлено!' : '');
      }
    }
    await Promise.all([worker(), worker()]);
    running = false;
    document.getElementById('elGenBtn').disabled = false;
    document.getElementById('elStopBtn').disabled = true;
    if (!stopFlag) Voice.sfx('correct');
  }

  function stop() { stopFlag = true; }

  async function exportToFolder() {
    if (!window.showDirectoryPicker) {
      App.toast('Твой браузер не поддерживает выбор папки — открой в Chrome или Edge');
      return;
    }
    try {
      const dir = await window.showDirectoryPicker({ mode: 'readwrite' });
      const all = Voice.allPhrases();
      let count = 0;
      for (const p of all) {
        let blob = await Voice.idbGet(p.key);
        if (!blob && lastGenBlobs.has(p.key)) blob = lastGenBlobs.get(p.key);
        if (blob) {
          const fh = await dir.getFileHandle(p.filename, { create: true });
          const w = await fh.createWritable();
          await w.write(blob);
          await w.close();
          count++;
        }
      }
      App.toast(`Сохранено MP3 в выбранную папку: ${count}. Положи их в папку audio/ на GitHub!`);
    } catch (e) {
      if (e && e.name !== 'AbortError') App.toast('Ошибка сохранения: ' + e.message);
    }
  }

  function downloadPhrasesTxt() {
    const lines = [
      '# Список фраз для озвучки ElevenLabs (формат: ИМЯ_ФАЙЛА | ТЕКСТ).',
      '# Сохраняй MP3 с этими именами в папку audio/ — сайт сам их проиграет!',
      '# Либо запусти make_voice.py с переменной ELEVENLABS_API_KEY (и опционально ELEVENLABS_VOICE_ID).',
      ''
    ];
    Voice.allPhrases().forEach(p => lines.push(p.filename + ' | ' + p.text));
    const blob = new Blob([lines.join('\n')], { type: 'text/plain;charset=utf-8' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = 'elevenlabs_phrases.txt';
    a.click();
    setTimeout(() => URL.revokeObjectURL(a.href), 5000);
  }

  window.VoicePanel = { open, saveCfg, loadVoices, testVoice, generateAll, stop, exportToFolder, downloadPhrasesTxt, updateCountLabel };
})();
