<!DOCTYPE html>
<html lang="ru">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover">
  <meta name="theme-color" content="#0b1026">
  <meta name="apple-mobile-web-app-capable" content="yes">
  <title>Новогодняя Викторина — ЖМИ!</title>
  <link rel="icon" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><text y='.9em' font-size='90'>🎄</text></svg>">
  <style>
* { box-sizing: border-box; -webkit-tap-highlight-color: transparent; }
html, body {
  margin: 0; padding: 0; min-height: 100%;
  background: radial-gradient(circle at 50% 0%, #1d2b64 0%, #101936 40%, #070b1c 100%);
  color: #fff;
  font-family: 'Segoe UI', 'Roboto', 'Helvetica Neue', Arial, sans-serif;
  overflow-x: hidden;
  user-select: none;
}
body { min-height: 100vh; min-height: 100dvh; }

#snowCanvas, #confettiCanvas {
  position: fixed; inset: 0; width: 100vw; height: 100vh;
  pointer-events: none; z-index: 1;
}
#confettiCanvas { z-index: 60; }

#app { position: relative; z-index: 2; }
.hidden { display: none !important; }

button, input, select { font-family: inherit; }
button { cursor: pointer; touch-action: manipulation; }

/* ---------- КНОПКИ ---------- */
.btn {
  border: none; border-radius: 18px; padding: 16px 26px;
  font-size: 22px; font-weight: 800; color: #fff;
  background: linear-gradient(135deg, #2b3f8c, #1b2860);
  box-shadow: 0 6px 0 #0d1535, 0 10px 24px rgba(0,0,0,.35);
  transition: transform .08s, filter .15s;
}
.btn:hover { filter: brightness(1.15); }
.btn:active { transform: translateY(4px); box-shadow: 0 2px 0 #0d1535; }
.btn-gold { background: linear-gradient(135deg, #ffd65a, #f59e0b); color: #2a1700; box-shadow: 0 6px 0 #9a5800, 0 12px 30px rgba(245,158,11,.4); }
.btn-gold:active { box-shadow: 0 2px 0 #9a5800; }
.btn-green { background: linear-gradient(135deg, #34d399, #059669); color: #022c22; box-shadow: 0 6px 0 #064e3b; }
.btn-green:active { box-shadow: 0 2px 0 #064e3b; }
.btn-red { background: linear-gradient(135deg, #f87171, #dc2626); color: #fff; box-shadow: 0 6px 0 #7f1d1d; }
.btn-red:active { box-shadow: 0 2px 0 #7f1d1d; }
.btn-sm { font-size: 16px; padding: 10px 16px; border-radius: 12px; box-shadow: 0 4px 0 #0d1535; }
.btn-ghost { background: rgba(255,255,255,.1); box-shadow: none; border: 1px solid rgba(255,255,255,.22); font-weight: 600; }
.btn:disabled { opacity: .4; cursor: not-allowed; filter: grayscale(.5); }

.pill {
  display: inline-flex; align-items: center; gap: 8px;
  background: rgba(255,255,255,.1); border: 1px solid rgba(255,255,255,.2);
  border-radius: 999px; padding: 8px 16px; font-size: 17px; font-weight: 700;
}

/* ---------- ЛЕНДИНГ ---------- */
.landing {
  min-height: 100dvh; display: flex; flex-direction: column; align-items: center; justify-content: center;
  text-align: center; padding: 28px 18px; gap: 20px;
}
.landing-badge { font-size: 20px; color: #ffd65a; letter-spacing: 2px; font-weight: 700; }
.landing h1 {
  margin: 0; font-size: clamp(38px, 7vw, 82px); line-height: 1.05;
  background: linear-gradient(180deg, #fff7d6 0%, #ffd65a 50%, #f59e0b 100%);
  -webkit-background-clip: text; background-clip: text; color: transparent;
  filter: drop-shadow(0 6px 24px rgba(245,158,11,.3));
}
.landing-sub { font-size: clamp(17px, 2.2vw, 24px); color: #c8d4ff; max-width: 780px; margin: 0; line-height: 1.45; }
.landing-cards { display: flex; flex-wrap: wrap; gap: 22px; justify-content: center; margin-top: 10px; width: 100%; max-width: 980px; }
.landing-card {
  flex: 1 1 340px; max-width: 460px; border-radius: 28px; padding: 30px 24px;
  background: rgba(17,26,60,.85); border: 2px solid rgba(255,214,90,.3);
  box-shadow: 0 20px 50px rgba(0,0,0,.45); display: flex; flex-direction: column; gap: 14px; align-items: center;
}
.landing-card .big-ico { font-size: 72px; line-height: 1; }
.landing-card h2 { margin: 0; font-size: 28px; color: #ffe494; }
.landing-card p { margin: 0; color: #b9c6f5; font-size: 16px; line-height: 1.4; }
.room-input {
  width: 100%; max-width: 260px; text-align: center; font-size: 34px; font-weight: 900; letter-spacing: 6px;
  padding: 12px; border-radius: 14px; border: 2px solid rgba(255,214,90,.5); background: #0b1230; color: #ffd65a; outline: none;
}
.text-input {
  padding: 12px 16px; border-radius: 12px; border: 1px solid rgba(255,255,255,.25);
  background: #0b1230; color: #fff; font-size: 17px; outline: none;
}
.select-input { padding: 10px 12px; border-radius: 10px; background: #0b1230; color: #fff; border: 1px solid rgba(255,255,255,.25); font-size: 16px; }

/* ---------- ТЕЛЕВИЗОР: ЛОББИ ---------- */
.tv-wrap { min-height: 100dvh; display: flex; flex-direction: column; padding: 2.2vh 3vw; gap: 1.8vh; }
.tv-top { display: flex; align-items: center; justify-content: space-between; gap: 14px; flex-wrap: wrap; }
.tv-title { font-size: clamp(24px, 3.2vw, 46px); font-weight: 900; color: #ffd65a; display: flex; align-items: center; gap: 12px; }
.tv-title small { font-size: .5em; color: #b9c6f5; font-weight: 600; }

.lobby-grid { flex: 1; display: grid; grid-template-columns: minmax(300px, 38%) 1fr; gap: 2.4vw; align-items: stretch; }
.qr-panel {
  background: rgba(13,21,53,.88); border: 2px solid rgba(255,214,90,.35); border-radius: 30px;
  padding: 2.2vh 2vw; display: flex; flex-direction: column; align-items: center; justify-content: center; text-align: center; gap: 1.4vh;
}
.qr-box {
  background: #fff; border-radius: 24px; padding: 14px; width: min(30vh, 24vw, 320px); aspect-ratio: 1;
  display: flex; align-items: center; justify-content: center; box-shadow: 0 0 40px rgba(255,214,90,.25);
}
.qr-box svg { width: 100%; height: 100%; display: block; }
.qr-hint { font-size: clamp(20px, 2.2vw, 34px); font-weight: 800; color: #fff; }
.room-code-big {
  font-size: clamp(44px, 6vw, 88px); font-weight: 900; letter-spacing: 8px; color: #ffd65a; line-height: 1;
  text-shadow: 0 6px 30px rgba(255,214,90,.35);
}
.room-url { font-size: 14px; color: #8fa3e0; word-break: break-all; max-width: 100%; }
.net-status { font-size: 14px; color: #a5f3fc; display: flex; gap: 8px; align-items: center; justify-content: center; flex-wrap: wrap; }
.dot { width: 10px; height: 10px; border-radius: 50%; display: inline-block; background: #f87171; }
.dot.ok { background: #34d399; box-shadow: 0 0 10px #34d399; }
.dot.warn { background: #fbbf24; }

.players-panel {
  background: rgba(13,21,53,.7); border: 2px solid rgba(255,255,255,.1); border-radius: 30px;
  padding: 2vh 2vw; display: flex; flex-direction: column; gap: 1.6vh;
}
.players-count { font-size: clamp(24px, 2.6vw, 40px); font-weight: 800; color: #ffe494; display: flex; justify-content: space-between; align-items: center; }
.players-grid { flex: 1; display: flex; flex-wrap: wrap; align-content: flex-start; gap: 1.2vh 1vw; overflow-y: auto; max-height: 47vh; }
.player-chip {
  background: linear-gradient(135deg, rgba(43,63,140,.9), rgba(24,34,82,.95));
  border: 1px solid rgba(255,214,90,.4); border-radius: 18px; padding: 1.1vh 1.2vw;
  font-size: clamp(18px, 1.7vw, 28px); font-weight: 800; display: flex; align-items: center; gap: 10px;
  animation: popIn .3s ease-out; box-shadow: 0 6px 18px rgba(0,0,0,.3);
}
.player-chip .em { font-size: 1.3em; }
@keyframes popIn { from { transform: scale(.6); opacity: 0; } to { transform: scale(1); opacity: 1; } }

.lobby-actions { display: flex; gap: 14px; flex-wrap: wrap; align-items: center; justify-content: center; }
.lobby-start-btn { font-size: clamp(24px, 2.8vw, 44px); padding: 2vh 4vw; border-radius: 24px; }
.settings-bar {
  display: flex; flex-wrap: wrap; gap: 10px 18px; align-items: center; justify-content: center;
  background: rgba(255,255,255,.05); padding: 10px 16px; border-radius: 16px; font-size: 15px; color: #cdd8ff;
}
.settings-bar label { display: inline-flex; align-items: center; gap: 7px; }

/* ---------- ДОСКА ---------- */
.board-top { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; }
.board-grid {
  display: grid; gap: 1.2vh 1vw; flex: 1;
  grid-template-columns: repeat(var(--cats, 6), minmax(0, 1fr));
  grid-template-rows: auto repeat(5, 1fr);
}
.board-cat {
  background: linear-gradient(180deg, #b91c1c, #7f1d1d); border: 2px solid #ffd65a66; border-radius: 16px;
  padding: 1vh .6vw; text-align: center; font-weight: 900; font-size: clamp(15px, 1.5vw, 27px);
  display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 2px; line-height: 1.15;
}
.board-cat .ico { font-size: 1.4em; }
.cell-btn {
  background: linear-gradient(180deg, #162562, #0e1a44); border: 2px solid rgba(255,214,90,.45); border-radius: 16px;
  color: #ffd65a; font-size: clamp(26px, 3.2vw, 56px); font-weight: 900;
  text-shadow: 0 3px 14px rgba(255,214,90,.3); transition: transform .08s, filter .15s;
}
.cell-btn:hover { filter: brightness(1.35); transform: scale(1.03); }
.cell-btn.used { opacity: .2; pointer-events: none; border-color: rgba(255,255,255,.1); text-decoration: line-through; }

.score-strip { display: flex; gap: 10px; flex-wrap: wrap; justify-content: center; }
.score-mini {
  background: rgba(255,255,255,.09); border: 1px solid rgba(255,214,90,.3); border-radius: 14px;
  padding: 6px 14px; font-weight: 800; font-size: clamp(15px, 1.3vw, 21px); display: flex; gap: 8px; align-items: center;
}
.score-mini.leader { background: linear-gradient(135deg, rgba(245,158,11,.35), rgba(255,214,90,.2)); border-color: #ffd65a; }
.score-mini .neg { color: #fca5a5; }
.score-mini .pos { color: #fde047; }

/* ---------- ВОПРОС ---------- */
.q-topbar { display: flex; justify-content: space-between; align-items: center; gap: 14px; flex-wrap: wrap; }
.cat-pill {
  background: linear-gradient(135deg, #dc2626, #991b1b); border: 2px solid #ffd65a;
  border-radius: 999px; padding: 10px 26px; font-size: clamp(20px, 2.3vw, 38px); font-weight: 900; color: #fff;
  box-shadow: 0 6px 20px rgba(220,38,38,.35);
}
.cat-pill span.pts { color: #ffd65a; margin-left: 10px; }
.timer-wrap { display: flex; align-items: center; gap: 12px; flex: 1; min-width: 180px; max-width: 520px; justify-content: flex-end; }
.timer-bar-bg { flex: 1; height: 18px; background: rgba(255,255,255,.12); border-radius: 999px; overflow: hidden; }
.timer-bar-fill { height: 100%; width: 100%; background: linear-gradient(90deg, #34d399, #ffd65a); transition: width .2s linear; }
.timer-num { font-size: clamp(24px, 2.6vw, 42px); font-weight: 900; min-width: 60px; text-align: right; color: #ffd65a; }

.q-card {
  background: rgba(13,21,53,.88); border: 2px solid rgba(255,214,90,.3); border-radius: 28px;
  padding: 2.4vh 3vw; text-align: center; display: flex; flex-direction: column; justify-content: center; gap: 1.6vh;
}
.q-text { font-size: clamp(26px, 3.3vw, 56px); font-weight: 900; line-height: 1.2; margin: 0; }
.options-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 1.4vh 1.4vw; }
.opt-btn-view {
  background: linear-gradient(135deg, rgba(43,63,140,.85), rgba(22,33,82,.95));
  border: 2px solid rgba(255,255,255,.2); border-radius: 20px; padding: 1.5vh 1.4vw;
  font-size: clamp(19px, 2.1vw, 36px); font-weight: 800; text-align: left; display: flex; align-items: center; gap: 14px; color: #eef2ff;
}
.opt-letter {
  width: 1.5em; height: 1.5em; border-radius: 10px; background: rgba(255,214,90,.2); color: #ffd65a;
  display: inline-flex; align-items: center; justify-content: center; font-size: .9em; flex-shrink: 0;
}
.opt-btn-view.correct { background: linear-gradient(135deg, #059669, #065f46); border-color: #6ee7b7; box-shadow: 0 0 30px rgba(52,211,153,.45); }
.opt-btn-view.wrong-pick { background: linear-gradient(135deg, #dc2626, #991b1b); border-color: #fca5a5; }

.stage-banner {
  border-radius: 24px; padding: 1.8vh 2vw; text-align: center; font-weight: 900;
  display: flex; align-items: center; justify-content: center; gap: 16px; flex-wrap: wrap;
  font-size: clamp(24px, 3vw, 52px);
}
.stage-wait { background: linear-gradient(135deg, rgba(245,158,11,.22), rgba(245,158,11,.08)); border: 2px solid rgba(245,158,11,.6); color: #fde68a; }
.stage-open { background: linear-gradient(135deg, #059669, #10b981); color: #fff; box-shadow: 0 0 40px rgba(16,185,129,.45); animation: pulseGlow 1.2s infinite; }
.stage-buzz { background: linear-gradient(135deg, #f59e0b, #fbbf24); color: #2a1700; box-shadow: 0 0 45px rgba(251,191,36,.55); animation: popIn .22s ease-out; }
.stage-reveal { background: linear-gradient(135deg, #1e3a8a, #1d4ed8); color: #fff; border: 2px solid #93c5fd; }
.stage-timeout { background: linear-gradient(135deg, #7f1d1d, #b91c1c); color: #fff; }

@keyframes pulseGlow { 0%,100% { filter: brightness(1); } 50% { filter: brightness(1.22); } }

.host-bar {
  display: flex; flex-wrap: wrap; gap: 10px; justify-content: center; align-items: center;
  padding: 10px 0 4px;
}
.host-bar .btn { font-size: clamp(16px, 1.5vw, 24px); padding: 1.3vh 1.6vw; }
.hotkey-hint { text-align: center; color: #7f93d6; font-size: 13px; }
.host-btn-active { outline: 3px solid #ffd65a; }

.bottom-score-row { display: flex; flex-wrap: wrap; gap: 8px; justify-content: center; }

/* ---------- ПОБЕДИТЕЛЬ ---------- */
.winner-box { text-align: center; padding: 1vh 2vw; display: flex; flex-direction: column; align-items: center; gap: 2vh; flex: 1; justify-content: center; }
.winner-crown { font-size: clamp(60px, 10vw, 150px); line-height: 1; animation: bounce 1.4s infinite; }
@keyframes bounce { 0%,100% { transform: translateY(0); } 50% { transform: translateY(-16px); } }
.winner-title {
  font-size: clamp(40px, 7vw, 110px); font-weight: 900; margin: 0; line-height: 1.05;
  background: linear-gradient(180deg, #fff, #ffd65a 60%, #f59e0b);
  -webkit-background-clip: text; background-clip: text; color: transparent;
  text-transform: uppercase; filter: drop-shadow(0 6px 30px rgba(245,158,11,.4));
}
.winner-sub { font-size: clamp(20px, 2.5vw, 38px); color: #c7d2fe; font-weight: 700; }
.podium { display: flex; flex-wrap: wrap; gap: 16px; justify-content: center; width: 100%; }
.podium-card {
  background: rgba(17,26,60,.9); border: 2px solid rgba(255,214,90,.4); border-radius: 24px;
  padding: 2vh 2vw; min-width: 210px; display: flex; flex-direction: column; gap: 6px; align-items: center;
}
.podium-card.p1 { border-color: #ffd65a; box-shadow: 0 0 40px rgba(255,214,90,.3); transform: scale(1.08); background: linear-gradient(180deg, rgba(245,158,11,.3), rgba(17,26,60,.95)); }
.podium-card.p2 { border-color: #cbd5e1; }
.podium-card.p3 { border-color: #d97706; }
.podium-score { font-size: 38px; font-weight: 900; color: #ffd65a; }

/* ---------- ТЕЛЕФОН ---------- */
.phone-wrap {
  min-height: 100dvh; min-height: -webkit-fill-available; display: flex; flex-direction: column;
  padding: 12px 14px calc(14px + env(safe-area-inset-bottom)); gap: 10px; max-width: 640px; margin: 0 auto;
}
.p-head { display: flex; align-items: center; justify-content: space-between; gap: 8px; }
.p-name { font-size: 20px; font-weight: 900; display: flex; align-items: center; gap: 8px; min-width: 0; }
.p-name span.nm { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; max-width: 44vw; }
.p-score { font-size: 24px; font-weight: 900; color: #ffd65a; background: rgba(255,255,255,.08); border-radius: 14px; padding: 4px 14px; }

.nick-input {
  width: 100%; font-size: 26px; font-weight: 800; text-align: center; padding: 14px;
  border-radius: 16px; border: 2px solid rgba(255,214,90,.5); background: #0b1230; color: #fff; outline: none; user-select: text;
}
.nick-presets { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
.nick-chip {
  background: rgba(43,63,140,.7); border: 1px solid rgba(255,214,90,.35); border-radius: 12px;
  padding: 11px 6px; font-size: 16px; font-weight: 700; color: #ffe494;
}
.nick-chip.sel { background: linear-gradient(135deg, #f59e0b, #fbbf24); color: #2a1700; border-color: #fff; }

.buzzer-btn {
  flex: 1; width: 100%; min-height: 46vh; border-radius: 36px; border: 6px solid rgba(255,255,255,.35);
  font-size: clamp(42px, 13vw, 78px); font-weight: 900; letter-spacing: 2px; color: #fff;
  display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 10px;
  touch-action: manipulation; user-select: none; -webkit-user-select: none;
}
.buzzer-btn small { font-size: 20px; font-weight: 700; opacity: .9; letter-spacing: 0; }
.buzzer-open {
  background: radial-gradient(circle at 50% 30%, #34d399, #059669 65%, #065f46);
  box-shadow: 0 12px 0 #043d2b, 0 0 50px rgba(52,211,153,.55);
  animation: pulseGlow 1.1s infinite;
}
.buzzer-open:active { transform: translateY(8px); box-shadow: 0 4px 0 #043d2b; }
.buzzer-wait {
  background: linear-gradient(135deg, #334155, #1e293b);
  box-shadow: 0 12px 0 #0f172a; color: #cbd5e1; cursor: default;
}
.buzzer-myturn {
  background: radial-gradient(circle at 50% 30%, #fde047, #f59e0b 60%, #b45309);
  color: #2a1700; box-shadow: 0 12px 0 #78350f, 0 0 55px rgba(251,191,36,.6);
  animation: popIn .2s ease-out;
}
.buzzer-other { background: linear-gradient(135deg, #b45309, #92400e); box-shadow: 0 12px 0 #451a03; cursor: default; }
.buzzer-out { background: linear-gradient(135deg, #991b1b, #7f1d1d); box-shadow: 0 12px 0 #450a0a; cursor: default; }
.buzzer-done { background: linear-gradient(135deg, #1d4ed8, #1e3a8a); box-shadow: 0 12px 0 #0c1e54; cursor: default; }

.p-options { display: grid; grid-template-columns: 1fr; gap: 8px; }
.p-opt {
  background: linear-gradient(135deg, #2b3f8c, #1b2860); border: 2px solid rgba(255,214,90,.4);
  border-radius: 14px; padding: 12px 14px; font-size: 18px; font-weight: 800; color: #fff; text-align: left;
  display: flex; align-items: center; gap: 10px;
}
.p-opt.sel { background: linear-gradient(135deg, #f59e0b, #d97706); color: #2a1700; border-color: #fff; }
.p-opt.right { background: linear-gradient(135deg, #10b981, #059669); border-color: #a7f3d0; }

.p-info-card { background: rgba(17,26,60,.85); border: 1px solid rgba(255,255,255,.14); border-radius: 18px; padding: 12px 14px; }
.p-q-mini { font-size: 17px; font-weight: 700; color: #e0e7ff; line-height: 1.3; }
.p-board-mini { display: grid; grid-template-columns: repeat(2, 1fr); gap: 8px; }
.p-score-list { display: flex; flex-direction: column; gap: 6px; }
.p-score-row { display: flex; justify-content: space-between; padding: 8px 12px; border-radius: 10px; background: rgba(255,255,255,.06); font-weight: 700; font-size: 16px; }
.p-score-row.me { background: rgba(255,214,90,.2); border: 1px solid #ffd65a; }

.toast {
  position: fixed; left: 50%; bottom: 22px; transform: translateX(-50%);
  background: rgba(13,21,53,.96); color: #ffd65a; border: 1px solid #ffd65a;
  padding: 12px 22px; border-radius: 999px; font-weight: 800; font-size: 17px; z-index: 100;
  box-shadow: 0 10px 30px rgba(0,0,0,.5); max-width: 92vw; text-align: center;
}

/* ---------- МОДАЛКА ---------- */
.modal-back {
  position: fixed; inset: 0; background: rgba(3,7,20,.82); z-index: 80;
  display: flex; align-items: center; justify-content: center; padding: 16px; backdrop-filter: blur(6px);
}
.modal-box {
  width: 100%; max-width: 720px; max-height: 90dvh; overflow-y: auto;
  background: linear-gradient(180deg, #162352, #0d1636); border: 2px solid rgba(255,214,90,.4);
  border-radius: 26px; padding: 24px; display: flex; flex-direction: column; gap: 14px;
}
.modal-box h3 { margin: 0; font-size: 26px; color: #ffd65a; }
.modal-box label { display: flex; flex-direction: column; gap: 6px; font-size: 14px; color: #c7d2fe; font-weight: 600; }
.modal-box label.inline { flex-direction: row; align-items: center; gap: 8px; }
.modal-box input[type=text], .modal-box input[type=password] { padding: 12px; border-radius: 10px; border: 1px solid #ffffff33; background: #091026; color: #fff; font-size: 15px; }
.progress-outer { width: 100%; height: 14px; border-radius: 99px; background: #091026; overflow: hidden; }
.progress-inner { height: 100%; background: linear-gradient(90deg, #34d399, #ffd65a); width: 0%; transition: width .2s; }
.muted-note { font-size: 13px; color: #9fb0e8; line-height: 1.45; }

@media (max-width: 900px) {
  .lobby-grid { grid-template-columns: 1fr; }
  .qr-box { width: 230px; }
  .players-grid { max-height: 32vh; }
  .board-grid { gap: 6px; }
  .board-cat { font-size: 12px; border-radius: 10px; }
  .cell-btn { font-size: 24px; border-radius: 10px; }
  .options-grid { grid-template-columns: 1fr; }
  .q-text { font-size: 24px; }
}

</style>
</head>
<body>
  <canvas id="snowCanvas"></canvas>
  <canvas id="confettiCanvas"></canvas>

  <div id="app"></div>

  <!-- Модальное окно (ElevenLabs, настройки, помощь) -->
  <div id="modal" class="modal-back hidden">
    <div class="modal-box" id="modalBox"></div>
  </div>

  <script>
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

</script>
  <script>
/**
 * Minified by jsDelivr using Terser v5.37.0.
 * Original file: /npm/qrcode-generator@1.4.4/qrcode.js
 *
 * Do NOT use SRI with dynamically generated files! More information: https://www.jsdelivr.com/using-sri-with-dynamic-files
 */
var qrcode=function(){var t=function(t,r){var e=t,n=g[r],o=null,i=0,a=null,u=[],f={},c=function(t,r){o=function(t){for(var r=new Array(t),e=0;e<t;e+=1){r[e]=new Array(t);for(var n=0;n<t;n+=1)r[e][n]=null}return r}(i=4*e+17),l(0,0),l(i-7,0),l(0,i-7),s(),h(),d(t,r),e>=7&&v(t),null==a&&(a=p(e,n,u)),w(a,r)},l=function(t,r){for(var e=-1;e<=7;e+=1)if(!(t+e<=-1||i<=t+e))for(var n=-1;n<=7;n+=1)r+n<=-1||i<=r+n||(o[t+e][r+n]=0<=e&&e<=6&&(0==n||6==n)||0<=n&&n<=6&&(0==e||6==e)||2<=e&&e<=4&&2<=n&&n<=4)},h=function(){for(var t=8;t<i-8;t+=1)null==o[t][6]&&(o[t][6]=t%2==0);for(var r=8;r<i-8;r+=1)null==o[6][r]&&(o[6][r]=r%2==0)},s=function(){for(var t=B.getPatternPosition(e),r=0;r<t.length;r+=1)for(var n=0;n<t.length;n+=1){var i=t[r],a=t[n];if(null==o[i][a])for(var u=-2;u<=2;u+=1)for(var f=-2;f<=2;f+=1)o[i+u][a+f]=-2==u||2==u||-2==f||2==f||0==u&&0==f}},v=function(t){for(var r=B.getBCHTypeNumber(e),n=0;n<18;n+=1){var a=!t&&1==(r>>n&1);o[Math.floor(n/3)][n%3+i-8-3]=a}for(n=0;n<18;n+=1){a=!t&&1==(r>>n&1);o[n%3+i-8-3][Math.floor(n/3)]=a}},d=function(t,r){for(var e=n<<3|r,a=B.getBCHTypeInfo(e),u=0;u<15;u+=1){var f=!t&&1==(a>>u&1);u<6?o[u][8]=f:u<8?o[u+1][8]=f:o[i-15+u][8]=f}for(u=0;u<15;u+=1){f=!t&&1==(a>>u&1);u<8?o[8][i-u-1]=f:u<9?o[8][15-u-1+1]=f:o[8][15-u-1]=f}o[i-8][8]=!t},w=function(t,r){for(var e=-1,n=i-1,a=7,u=0,f=B.getMaskFunction(r),c=i-1;c>0;c-=2)for(6==c&&(c-=1);;){for(var g=0;g<2;g+=1)if(null==o[n][c-g]){var l=!1;u<t.length&&(l=1==(t[u]>>>a&1)),f(n,c-g)&&(l=!l),o[n][c-g]=l,-1==(a-=1)&&(u+=1,a=7)}if((n+=e)<0||i<=n){n-=e,e=-e;break}}},p=function(t,r,e){for(var n=A.getRSBlocks(t,r),o=b(),i=0;i<e.length;i+=1){var a=e[i];o.put(a.getMode(),4),o.put(a.getLength(),B.getLengthInBits(a.getMode(),t)),a.write(o)}var u=0;for(i=0;i<n.length;i+=1)u+=n[i].dataCount;if(o.getLengthInBits()>8*u)throw"code length overflow. ("+o.getLengthInBits()+">"+8*u+")";for(o.getLengthInBits()+4<=8*u&&o.put(0,4);o.getLengthInBits()%8!=0;)o.putBit(!1);for(;!(o.getLengthInBits()>=8*u||(o.put(236,8),o.getLengthInBits()>=8*u));)o.put(17,8);return function(t,r){for(var e=0,n=0,o=0,i=new Array(r.length),a=new Array(r.length),u=0;u<r.length;u+=1){var f=r[u].dataCount,c=r[u].totalCount-f;n=Math.max(n,f),o=Math.max(o,c),i[u]=new Array(f);for(var g=0;g<i[u].length;g+=1)i[u][g]=255&t.getBuffer()[g+e];e+=f;var l=B.getErrorCorrectPolynomial(c),h=k(i[u],l.getLength()-1).mod(l);for(a[u]=new Array(l.getLength()-1),g=0;g<a[u].length;g+=1){var s=g+h.getLength()-a[u].length;a[u][g]=s>=0?h.getAt(s):0}}var v=0;for(g=0;g<r.length;g+=1)v+=r[g].totalCount;var d=new Array(v),w=0;for(g=0;g<n;g+=1)for(u=0;u<r.length;u+=1)g<i[u].length&&(d[w]=i[u][g],w+=1);for(g=0;g<o;g+=1)for(u=0;u<r.length;u+=1)g<a[u].length&&(d[w]=a[u][g],w+=1);return d}(o,n)};f.addData=function(t,r){var e=null;switch(r=r||"Byte"){case"Numeric":e=M(t);break;case"Alphanumeric":e=x(t);break;case"Byte":e=m(t);break;case"Kanji":e=L(t);break;default:throw"mode:"+r}u.push(e),a=null},f.isDark=function(t,r){if(t<0||i<=t||r<0||i<=r)throw t+","+r;return o[t][r]},f.getModuleCount=function(){return i},f.make=function(){if(e<1){for(var t=1;t<40;t++){for(var r=A.getRSBlocks(t,n),o=b(),i=0;i<u.length;i++){var a=u[i];o.put(a.getMode(),4),o.put(a.getLength(),B.getLengthInBits(a.getMode(),t)),a.write(o)}var g=0;for(i=0;i<r.length;i++)g+=r[i].dataCount;if(o.getLengthInBits()<=8*g)break}e=t}c(!1,function(){for(var t=0,r=0,e=0;e<8;e+=1){c(!0,e);var n=B.getLostPoint(f);(0==e||t>n)&&(t=n,r=e)}return r}())},f.createTableTag=function(t,r){t=t||2;var e="";e+='<table style="',e+=" border-width: 0px; border-style: none;",e+=" border-collapse: collapse;",e+=" padding: 0px; margin: "+(r=void 0===r?4*t:r)+"px;",e+='">',e+="<tbody>";for(var n=0;n<f.getModuleCount();n+=1){e+="<tr>";for(var o=0;o<f.getModuleCount();o+=1)e+='<td style="',e+=" border-width: 0px; border-style: none;",e+=" border-collapse: collapse;",e+=" padding: 0px; margin: 0px;",e+=" width: "+t+"px;",e+=" height: "+t+"px;",e+=" background-color: ",e+=f.isDark(n,o)?"#000000":"#ffffff",e+=";",e+='"/>';e+="</tr>"}return e+="</tbody>",e+="</table>"},f.createSvgTag=function(t,r,e,n){var o={};"object"==typeof arguments[0]&&(t=(o=arguments[0]).cellSize,r=o.margin,e=o.alt,n=o.title),t=t||2,r=void 0===r?4*t:r,(e="string"==typeof e?{text:e}:e||{}).text=e.text||null,e.id=e.text?e.id||"qrcode-description":null,(n="string"==typeof n?{text:n}:n||{}).text=n.text||null,n.id=n.text?n.id||"qrcode-title":null;var i,a,u,c,g=f.getModuleCount()*t+2*r,l="";for(c="l"+t+",0 0,"+t+" -"+t+",0 0,-"+t+"z ",l+='<svg version="1.1" xmlns="http://www.w3.org/2000/svg"',l+=o.scalable?"":' width="'+g+'px" height="'+g+'px"',l+=' viewBox="0 0 '+g+" "+g+'" ',l+=' preserveAspectRatio="xMinYMin meet"',l+=n.text||e.text?' role="img" aria-labelledby="'+y([n.id,e.id].join(" ").trim())+'"':"",l+=">",l+=n.text?'<title id="'+y(n.id)+'">'+y(n.text)+"</title>":"",l+=e.text?'<description id="'+y(e.id)+'">'+y(e.text)+"</description>":"",l+='<rect width="100%" height="100%" fill="white" cx="0" cy="0"/>',l+='<path d="',a=0;a<f.getModuleCount();a+=1)for(u=a*t+r,i=0;i<f.getModuleCount();i+=1)f.isDark(a,i)&&(l+="M"+(i*t+r)+","+u+c);return l+='" stroke="transparent" fill="black"/>',l+="</svg>"},f.createDataURL=function(t,r){t=t||2,r=void 0===r?4*t:r;var e=f.getModuleCount()*t+2*r,n=r,o=e-r;return I(e,e,(function(r,e){if(n<=r&&r<o&&n<=e&&e<o){var i=Math.floor((r-n)/t),a=Math.floor((e-n)/t);return f.isDark(a,i)?0:1}return 1}))},f.createImgTag=function(t,r,e){t=t||2,r=void 0===r?4*t:r;var n=f.getModuleCount()*t+2*r,o="";return o+="<img",o+=' src="',o+=f.createDataURL(t,r),o+='"',o+=' width="',o+=n,o+='"',o+=' height="',o+=n,o+='"',e&&(o+=' alt="',o+=y(e),o+='"'),o+="/>"};var y=function(t){for(var r="",e=0;e<t.length;e+=1){var n=t.charAt(e);switch(n){case"<":r+="&lt;";break;case">":r+="&gt;";break;case"&":r+="&amp;";break;case'"':r+="&quot;";break;default:r+=n}}return r};return f.createASCII=function(t,r){if((t=t||1)<2)return function(t){t=void 0===t?2:t;var r,e,n,o,i,a=1*f.getModuleCount()+2*t,u=t,c=a-t,g={"██":"█","█ ":"▀"," █":"▄","  ":" "},l={"██":"▀","█ ":"▀"," █":" ","  ":" "},h="";for(r=0;r<a;r+=2){for(n=Math.floor((r-u)/1),o=Math.floor((r+1-u)/1),e=0;e<a;e+=1)i="█",u<=e&&e<c&&u<=r&&r<c&&f.isDark(n,Math.floor((e-u)/1))&&(i=" "),u<=e&&e<c&&u<=r+1&&r+1<c&&f.isDark(o,Math.floor((e-u)/1))?i+=" ":i+="█",h+=t<1&&r+1>=c?l[i]:g[i];h+="\n"}return a%2&&t>0?h.substring(0,h.length-a-1)+Array(a+1).join("▀"):h.substring(0,h.length-1)}(r);t-=1,r=void 0===r?2*t:r;var e,n,o,i,a=f.getModuleCount()*t+2*r,u=r,c=a-r,g=Array(t+1).join("██"),l=Array(t+1).join("  "),h="",s="";for(e=0;e<a;e+=1){for(o=Math.floor((e-u)/t),s="",n=0;n<a;n+=1)i=1,u<=n&&n<c&&u<=e&&e<c&&f.isDark(o,Math.floor((n-u)/t))&&(i=0),s+=i?g:l;for(o=0;o<t;o+=1)h+=s+"\n"}return h.substring(0,h.length-1)},f.renderTo2dContext=function(t,r){r=r||2;for(var e=f.getModuleCount(),n=0;n<e;n++)for(var o=0;o<e;o++)t.fillStyle=f.isDark(n,o)?"black":"white",t.fillRect(n*r,o*r,r,r)},f};t.stringToBytes=(t.stringToBytesFuncs={default:function(t){for(var r=[],e=0;e<t.length;e+=1){var n=t.charCodeAt(e);r.push(255&n)}return r}}).default,t.createStringToBytes=function(t,r){var e=function(){for(var e=S(t),n=function(){var t=e.read();if(-1==t)throw"eof";return t},o=0,i={};;){var a=e.read();if(-1==a)break;var u=n(),f=n()<<8|n();i[String.fromCharCode(a<<8|u)]=f,o+=1}if(o!=r)throw o+" != "+r;return i}(),n="?".charCodeAt(0);return function(t){for(var r=[],o=0;o<t.length;o+=1){var i=t.charCodeAt(o);if(i<128)r.push(i);else{var a=e[t.charAt(o)];"number"==typeof a?(255&a)==a?r.push(a):(r.push(a>>>8),r.push(255&a)):r.push(n)}}return r}};var r,e,n,o,i,a=1,u=2,f=4,c=8,g={L:1,M:0,Q:3,H:2},l=0,h=1,s=2,v=3,d=4,w=5,p=6,y=7,B=(r=[[],[6,18],[6,22],[6,26],[6,30],[6,34],[6,22,38],[6,24,42],[6,26,46],[6,28,50],[6,30,54],[6,32,58],[6,34,62],[6,26,46,66],[6,26,48,70],[6,26,50,74],[6,30,54,78],[6,30,56,82],[6,30,58,86],[6,34,62,90],[6,28,50,72,94],[6,26,50,74,98],[6,30,54,78,102],[6,28,54,80,106],[6,32,58,84,110],[6,30,58,86,114],[6,34,62,90,118],[6,26,50,74,98,122],[6,30,54,78,102,126],[6,26,52,78,104,130],[6,30,56,82,108,134],[6,34,60,86,112,138],[6,30,58,86,114,142],[6,34,62,90,118,146],[6,30,54,78,102,126,150],[6,24,50,76,102,128,154],[6,28,54,80,106,132,158],[6,32,58,84,110,136,162],[6,26,54,82,110,138,166],[6,30,58,86,114,142,170]],e=1335,n=7973,i=function(t){for(var r=0;0!=t;)r+=1,t>>>=1;return r},(o={}).getBCHTypeInfo=function(t){for(var r=t<<10;i(r)-i(e)>=0;)r^=e<<i(r)-i(e);return 21522^(t<<10|r)},o.getBCHTypeNumber=function(t){for(var r=t<<12;i(r)-i(n)>=0;)r^=n<<i(r)-i(n);return t<<12|r},o.getPatternPosition=function(t){return r[t-1]},o.getMaskFunction=function(t){switch(t){case l:return function(t,r){return(t+r)%2==0};case h:return function(t,r){return t%2==0};case s:return function(t,r){return r%3==0};case v:return function(t,r){return(t+r)%3==0};case d:return function(t,r){return(Math.floor(t/2)+Math.floor(r/3))%2==0};case w:return function(t,r){return t*r%2+t*r%3==0};case p:return function(t,r){return(t*r%2+t*r%3)%2==0};case y:return function(t,r){return(t*r%3+(t+r)%2)%2==0};default:throw"bad maskPattern:"+t}},o.getErrorCorrectPolynomial=function(t){for(var r=k([1],0),e=0;e<t;e+=1)r=r.multiply(k([1,C.gexp(e)],0));return r},o.getLengthInBits=function(t,r){if(1<=r&&r<10)switch(t){case a:return 10;case u:return 9;case f:case c:return 8;default:throw"mode:"+t}else if(r<27)switch(t){case a:return 12;case u:return 11;case f:return 16;case c:return 10;default:throw"mode:"+t}else{if(!(r<41))throw"type:"+r;switch(t){case a:return 14;case u:return 13;case f:return 16;case c:return 12;default:throw"mode:"+t}}},o.getLostPoint=function(t){for(var r=t.getModuleCount(),e=0,n=0;n<r;n+=1)for(var o=0;o<r;o+=1){for(var i=0,a=t.isDark(n,o),u=-1;u<=1;u+=1)if(!(n+u<0||r<=n+u))for(var f=-1;f<=1;f+=1)o+f<0||r<=o+f||0==u&&0==f||a==t.isDark(n+u,o+f)&&(i+=1);i>5&&(e+=3+i-5)}for(n=0;n<r-1;n+=1)for(o=0;o<r-1;o+=1){var c=0;t.isDark(n,o)&&(c+=1),t.isDark(n+1,o)&&(c+=1),t.isDark(n,o+1)&&(c+=1),t.isDark(n+1,o+1)&&(c+=1),0!=c&&4!=c||(e+=3)}for(n=0;n<r;n+=1)for(o=0;o<r-6;o+=1)t.isDark(n,o)&&!t.isDark(n,o+1)&&t.isDark(n,o+2)&&t.isDark(n,o+3)&&t.isDark(n,o+4)&&!t.isDark(n,o+5)&&t.isDark(n,o+6)&&(e+=40);for(o=0;o<r;o+=1)for(n=0;n<r-6;n+=1)t.isDark(n,o)&&!t.isDark(n+1,o)&&t.isDark(n+2,o)&&t.isDark(n+3,o)&&t.isDark(n+4,o)&&!t.isDark(n+5,o)&&t.isDark(n+6,o)&&(e+=40);var g=0;for(o=0;o<r;o+=1)for(n=0;n<r;n+=1)t.isDark(n,o)&&(g+=1);return e+=Math.abs(100*g/r/r-50)/5*10},o),C=function(){for(var t=new Array(256),r=new Array(256),e=0;e<8;e+=1)t[e]=1<<e;for(e=8;e<256;e+=1)t[e]=t[e-4]^t[e-5]^t[e-6]^t[e-8];for(e=0;e<255;e+=1)r[t[e]]=e;var n={glog:function(t){if(t<1)throw"glog("+t+")";return r[t]},gexp:function(r){for(;r<0;)r+=255;for(;r>=256;)r-=255;return t[r]}};return n}();function k(t,r){if(void 0===t.length)throw t.length+"/"+r;var e=function(){for(var e=0;e<t.length&&0==t[e];)e+=1;for(var n=new Array(t.length-e+r),o=0;o<t.length-e;o+=1)n[o]=t[o+e];return n}(),n={getAt:function(t){return e[t]},getLength:function(){return e.length},multiply:function(t){for(var r=new Array(n.getLength()+t.getLength()-1),e=0;e<n.getLength();e+=1)for(var o=0;o<t.getLength();o+=1)r[e+o]^=C.gexp(C.glog(n.getAt(e))+C.glog(t.getAt(o)));return k(r,0)},mod:function(t){if(n.getLength()-t.getLength()<0)return n;for(var r=C.glog(n.getAt(0))-C.glog(t.getAt(0)),e=new Array(n.getLength()),o=0;o<n.getLength();o+=1)e[o]=n.getAt(o);for(o=0;o<t.getLength();o+=1)e[o]^=C.gexp(C.glog(t.getAt(o))+r);return k(e,0).mod(t)}};return n}var A=function(){var t=[[1,26,19],[1,26,16],[1,26,13],[1,26,9],[1,44,34],[1,44,28],[1,44,22],[1,44,16],[1,70,55],[1,70,44],[2,35,17],[2,35,13],[1,100,80],[2,50,32],[2,50,24],[4,25,9],[1,134,108],[2,67,43],[2,33,15,2,34,16],[2,33,11,2,34,12],[2,86,68],[4,43,27],[4,43,19],[4,43,15],[2,98,78],[4,49,31],[2,32,14,4,33,15],[4,39,13,1,40,14],[2,121,97],[2,60,38,2,61,39],[4,40,18,2,41,19],[4,40,14,2,41,15],[2,146,116],[3,58,36,2,59,37],[4,36,16,4,37,17],[4,36,12,4,37,13],[2,86,68,2,87,69],[4,69,43,1,70,44],[6,43,19,2,44,20],[6,43,15,2,44,16],[4,101,81],[1,80,50,4,81,51],[4,50,22,4,51,23],[3,36,12,8,37,13],[2,116,92,2,117,93],[6,58,36,2,59,37],[4,46,20,6,47,21],[7,42,14,4,43,15],[4,133,107],[8,59,37,1,60,38],[8,44,20,4,45,21],[12,33,11,4,34,12],[3,145,115,1,146,116],[4,64,40,5,65,41],[11,36,16,5,37,17],[11,36,12,5,37,13],[5,109,87,1,110,88],[5,65,41,5,66,42],[5,54,24,7,55,25],[11,36,12,7,37,13],[5,122,98,1,123,99],[7,73,45,3,74,46],[15,43,19,2,44,20],[3,45,15,13,46,16],[1,135,107,5,136,108],[10,74,46,1,75,47],[1,50,22,15,51,23],[2,42,14,17,43,15],[5,150,120,1,151,121],[9,69,43,4,70,44],[17,50,22,1,51,23],[2,42,14,19,43,15],[3,141,113,4,142,114],[3,70,44,11,71,45],[17,47,21,4,48,22],[9,39,13,16,40,14],[3,135,107,5,136,108],[3,67,41,13,68,42],[15,54,24,5,55,25],[15,43,15,10,44,16],[4,144,116,4,145,117],[17,68,42],[17,50,22,6,51,23],[19,46,16,6,47,17],[2,139,111,7,140,112],[17,74,46],[7,54,24,16,55,25],[34,37,13],[4,151,121,5,152,122],[4,75,47,14,76,48],[11,54,24,14,55,25],[16,45,15,14,46,16],[6,147,117,4,148,118],[6,73,45,14,74,46],[11,54,24,16,55,25],[30,46,16,2,47,17],[8,132,106,4,133,107],[8,75,47,13,76,48],[7,54,24,22,55,25],[22,45,15,13,46,16],[10,142,114,2,143,115],[19,74,46,4,75,47],[28,50,22,6,51,23],[33,46,16,4,47,17],[8,152,122,4,153,123],[22,73,45,3,74,46],[8,53,23,26,54,24],[12,45,15,28,46,16],[3,147,117,10,148,118],[3,73,45,23,74,46],[4,54,24,31,55,25],[11,45,15,31,46,16],[7,146,116,7,147,117],[21,73,45,7,74,46],[1,53,23,37,54,24],[19,45,15,26,46,16],[5,145,115,10,146,116],[19,75,47,10,76,48],[15,54,24,25,55,25],[23,45,15,25,46,16],[13,145,115,3,146,116],[2,74,46,29,75,47],[42,54,24,1,55,25],[23,45,15,28,46,16],[17,145,115],[10,74,46,23,75,47],[10,54,24,35,55,25],[19,45,15,35,46,16],[17,145,115,1,146,116],[14,74,46,21,75,47],[29,54,24,19,55,25],[11,45,15,46,46,16],[13,145,115,6,146,116],[14,74,46,23,75,47],[44,54,24,7,55,25],[59,46,16,1,47,17],[12,151,121,7,152,122],[12,75,47,26,76,48],[39,54,24,14,55,25],[22,45,15,41,46,16],[6,151,121,14,152,122],[6,75,47,34,76,48],[46,54,24,10,55,25],[2,45,15,64,46,16],[17,152,122,4,153,123],[29,74,46,14,75,47],[49,54,24,10,55,25],[24,45,15,46,46,16],[4,152,122,18,153,123],[13,74,46,32,75,47],[48,54,24,14,55,25],[42,45,15,32,46,16],[20,147,117,4,148,118],[40,75,47,7,76,48],[43,54,24,22,55,25],[10,45,15,67,46,16],[19,148,118,6,149,119],[18,75,47,31,76,48],[34,54,24,34,55,25],[20,45,15,61,46,16]],r=function(t,r){var e={};return e.totalCount=t,e.dataCount=r,e},e={};return e.getRSBlocks=function(e,n){var o=function(r,e){switch(e){case g.L:return t[4*(r-1)+0];case g.M:return t[4*(r-1)+1];case g.Q:return t[4*(r-1)+2];case g.H:return t[4*(r-1)+3];default:return}}(e,n);if(void 0===o)throw"bad rs block @ typeNumber:"+e+"/errorCorrectionLevel:"+n;for(var i=o.length/3,a=[],u=0;u<i;u+=1)for(var f=o[3*u+0],c=o[3*u+1],l=o[3*u+2],h=0;h<f;h+=1)a.push(r(c,l));return a},e}(),b=function(){var t=[],r=0,e={getBuffer:function(){return t},getAt:function(r){var e=Math.floor(r/8);return 1==(t[e]>>>7-r%8&1)},put:function(t,r){for(var n=0;n<r;n+=1)e.putBit(1==(t>>>r-n-1&1))},getLengthInBits:function(){return r},putBit:function(e){var n=Math.floor(r/8);t.length<=n&&t.push(0),e&&(t[n]|=128>>>r%8),r+=1}};return e},M=function(t){var r=a,e=t,n={getMode:function(){return r},getLength:function(t){return e.length},write:function(t){for(var r=e,n=0;n+2<r.length;)t.put(o(r.substring(n,n+3)),10),n+=3;n<r.length&&(r.length-n==1?t.put(o(r.substring(n,n+1)),4):r.length-n==2&&t.put(o(r.substring(n,n+2)),7))}},o=function(t){for(var r=0,e=0;e<t.length;e+=1)r=10*r+i(t.charAt(e));return r},i=function(t){if("0"<=t&&t<="9")return t.charCodeAt(0)-"0".charCodeAt(0);throw"illegal char :"+t};return n},x=function(t){var r=u,e=t,n={getMode:function(){return r},getLength:function(t){return e.length},write:function(t){for(var r=e,n=0;n+1<r.length;)t.put(45*o(r.charAt(n))+o(r.charAt(n+1)),11),n+=2;n<r.length&&t.put(o(r.charAt(n)),6)}},o=function(t){if("0"<=t&&t<="9")return t.charCodeAt(0)-"0".charCodeAt(0);if("A"<=t&&t<="Z")return t.charCodeAt(0)-"A".charCodeAt(0)+10;switch(t){case" ":return 36;case"$":return 37;case"%":return 38;case"*":return 39;case"+":return 40;case"-":return 41;case".":return 42;case"/":return 43;case":":return 44;default:throw"illegal char :"+t}};return n},m=function(r){var e=f,n=t.stringToBytes(r),o={getMode:function(){return e},getLength:function(t){return n.length},write:function(t){for(var r=0;r<n.length;r+=1)t.put(n[r],8)}};return o},L=function(r){var e=c,n=t.stringToBytesFuncs.SJIS;if(!n)throw"sjis not supported.";!function(){var t=n("友");if(2!=t.length||38726!=(t[0]<<8|t[1]))throw"sjis not supported."}();var o=n(r),i={getMode:function(){return e},getLength:function(t){return~~(o.length/2)},write:function(t){for(var r=o,e=0;e+1<r.length;){var n=(255&r[e])<<8|255&r[e+1];if(33088<=n&&n<=40956)n-=33088;else{if(!(57408<=n&&n<=60351))throw"illegal char at "+(e+1)+"/"+n;n-=49472}n=192*(n>>>8&255)+(255&n),t.put(n,13),e+=2}if(e<r.length)throw"illegal char at "+(e+1)}};return i},D=function(){var t=[],r={writeByte:function(r){t.push(255&r)},writeShort:function(t){r.writeByte(t),r.writeByte(t>>>8)},writeBytes:function(t,e,n){e=e||0,n=n||t.length;for(var o=0;o<n;o+=1)r.writeByte(t[o+e])},writeString:function(t){for(var e=0;e<t.length;e+=1)r.writeByte(t.charCodeAt(e))},toByteArray:function(){return t},toString:function(){var r="";r+="[";for(var e=0;e<t.length;e+=1)e>0&&(r+=","),r+=t[e];return r+="]"}};return r},S=function(t){var r=t,e=0,n=0,o=0,i={read:function(){for(;o<8;){if(e>=r.length){if(0==o)return-1;throw"unexpected end of file./"+o}var t=r.charAt(e);if(e+=1,"="==t)return o=0,-1;t.match(/^\s$/)||(n=n<<6|a(t.charCodeAt(0)),o+=6)}var i=n>>>o-8&255;return o-=8,i}},a=function(t){if(65<=t&&t<=90)return t-65;if(97<=t&&t<=122)return t-97+26;if(48<=t&&t<=57)return t-48+52;if(43==t)return 62;if(47==t)return 63;throw"c:"+t};return i},I=function(t,r,e){for(var n=function(t,r){var e=t,n=r,o=new Array(t*r),i={setPixel:function(t,r,n){o[r*e+t]=n},write:function(t){t.writeString("GIF87a"),t.writeShort(e),t.writeShort(n),t.writeByte(128),t.writeByte(0),t.writeByte(0),t.writeByte(0),t.writeByte(0),t.writeByte(0),t.writeByte(255),t.writeByte(255),t.writeByte(255),t.writeString(","),t.writeShort(0),t.writeShort(0),t.writeShort(e),t.writeShort(n),t.writeByte(0);var r=a(2);t.writeByte(2);for(var o=0;r.length-o>255;)t.writeByte(255),t.writeBytes(r,o,255),o+=255;t.writeByte(r.length-o),t.writeBytes(r,o,r.length-o),t.writeByte(0),t.writeString(";")}},a=function(t){for(var r=1<<t,e=1+(1<<t),n=t+1,i=u(),a=0;a<r;a+=1)i.add(String.fromCharCode(a));i.add(String.fromCharCode(r)),i.add(String.fromCharCode(e));var f,c,g,l=D(),h=(f=l,c=0,g=0,{write:function(t,r){if(t>>>r!=0)throw"length over";for(;c+r>=8;)f.writeByte(255&(t<<c|g)),r-=8-c,t>>>=8-c,g=0,c=0;g|=t<<c,c+=r},flush:function(){c>0&&f.writeByte(g)}});h.write(r,n);var s=0,v=String.fromCharCode(o[s]);for(s+=1;s<o.length;){var d=String.fromCharCode(o[s]);s+=1,i.contains(v+d)?v+=d:(h.write(i.indexOf(v),n),i.size()<4095&&(i.size()==1<<n&&(n+=1),i.add(v+d)),v=d)}return h.write(i.indexOf(v),n),h.write(e,n),h.flush(),l.toByteArray()},u=function(){var t={},r=0,e={add:function(n){if(e.contains(n))throw"dup key:"+n;t[n]=r,r+=1},size:function(){return r},indexOf:function(r){return t[r]},contains:function(r){return void 0!==t[r]}};return e};return i}(t,r),o=0;o<r;o+=1)for(var i=0;i<t;i+=1)n.setPixel(i,o,e(i,o));var a=D();n.write(a);for(var u=function(){var t=0,r=0,e=0,n="",o={},i=function(t){n+=String.fromCharCode(a(63&t))},a=function(t){if(t<0);else{if(t<26)return 65+t;if(t<52)return t-26+97;if(t<62)return t-52+48;if(62==t)return 43;if(63==t)return 47}throw"n:"+t};return o.writeByte=function(n){for(t=t<<8|255&n,r+=8,e+=1;r>=6;)i(t>>>r-6),r-=6},o.flush=function(){if(r>0&&(i(t<<6-r),t=0,r=0),e%3!=0)for(var o=3-e%3,a=0;a<o;a+=1)n+="="},o.toString=function(){return n},o}(),f=a.toByteArray(),c=0;c<f.length;c+=1)u.writeByte(f[c]);return u.flush(),"data:image/gif;base64,"+u};return t}();qrcode.stringToBytesFuncs["UTF-8"]=function(t){return function(t){for(var r=[],e=0;e<t.length;e++){var n=t.charCodeAt(e);n<128?r.push(n):n<2048?r.push(192|n>>6,128|63&n):n<55296||n>=57344?r.push(224|n>>12,128|n>>6&63,128|63&n):(e++,n=65536+((1023&n)<<10|1023&t.charCodeAt(e)),r.push(240|n>>18,128|n>>12&63,128|n>>6&63,128|63&n))}return r}(t)},function(t){"function"==typeof define&&define.amd?define([],t):"object"==typeof exports&&(module.exports=t())}((function(){return qrcode}));
//# sourceMappingURL=/sm/26b4b0d0b1e283d6b3ec9857ac597d7a60c76ac17be1ef4c965f03086de426bb.map
</script>
  <script>
(()=>{var{floor:xe,random:nt,sin:rt}=Math,I="Trystero",j=(t,c)=>Array(t).fill().map(c),Le="0123456789AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz",Te=t=>j(t,()=>Le[xe(nt()*Le.length)]).join(""),E=Te(20),C=Promise.all.bind(Promise),Me=typeof window<"u",{entries:V,fromEntries:ee,keys:Ce}=Object,B=()=>{},M=t=>new Error(`${I}: ${t}`),ot=new TextEncoder,st=new TextDecoder,H=t=>ot.encode(t),W=t=>st.decode(t);var te=(...t)=>t.join("@"),at=(t,c)=>{let l=[...t],i=()=>{let s=rt(c++)*1e4;return s-xe(s)},r=l.length;for(;r;){let s=xe(i()*r--);[l[r],l[s]]=[l[s],l[r]]}return l},De=(t,c,l,i)=>(t.relayUrls||(i?at(c,ct(t.appId)):c)).slice(0,t.relayUrls?t.relayUrls.length:t.relayRedundancy||l),N=JSON.stringify,G=JSON.parse,ct=(t,c=Number.MAX_SAFE_INTEGER)=>t.split("").reduce((l,i)=>l+i.charCodeAt(0),0)%c,Ee=3333,me={},Oe=(t,c)=>{let l={},i=()=>{let r=new WebSocket(t);r.onclose=()=>{me[t]??=Ee,setTimeout(i,me[t]),me[t]*=2},r.onmessage=s=>c(s.data),l.socket=r,l.url=r.url,l.ready=new Promise(s=>r.onopen=()=>{s(l),me[t]=Ee}),l.send=s=>{r.readyState===1&&r.send(s)}};return i(),l},Re=t=>()=>ee(V(t).map(([c,l])=>[c,l.socket]));var Se="AES-GCM",it={},lt=t=>btoa(String.fromCharCode.apply(null,new Uint8Array(t))),ft=t=>{let c=atob(t);return new Uint8Array(c.length).map((l,i)=>c.charCodeAt(i)).buffer},z=async t=>it[t]||=Array.from(new Uint8Array(await crypto.subtle.digest("SHA-1",H(t)))).map(c=>c.toString(36)).join(""),$e=async(t,c,l)=>crypto.subtle.importKey("raw",await crypto.subtle.digest({name:"SHA-256"},H(`${t}:${c}:${l}`)),{name:Se},!1,["encrypt","decrypt"]),Be="$",Je=",",Ue=async(t,c)=>{let l=crypto.getRandomValues(new Uint8Array(16));return l.join(Je)+Be+lt(await crypto.subtle.encrypt({name:Se,iv:l},await t,H(c)))},Ie=async(t,c)=>{let[l,i]=c.split(Be);return W(await crypto.subtle.decrypt({name:Se,iv:new Uint8Array(l.split(Je))},await t,ft(i)))};var ut=5e3,je="icegatheringstatechange",He="offer",dt="answer",ve=(t,{rtcConfig:c,rtcPolyfill:l,turnConfig:i})=>{let r=new(l||RTCPeerConnection)({iceServers:pt.concat(i||[]),...c}),s={},k=!1,x=!1,d=null,w=n=>{n.binaryType="arraybuffer",n.bufferedAmountLowThreshold=65535,n.onmessage=f=>s.data?.(f.data),n.onopen=()=>s.connect?.(),n.onclose=()=>s.close?.(),n.onerror=f=>s.error?.(f)},T=n=>Promise.race([new Promise(f=>{let h=()=>{n.iceGatheringState==="complete"&&(n.removeEventListener(je,h),f())};n.addEventListener(je,h),h()}),new Promise(f=>setTimeout(f,ut))]).then(()=>({type:n.localDescription.type,sdp:n.localDescription.sdp.replace(/a=ice-options:trickle\s\n/g,"")}));return t?(d=r.createDataChannel("data"),w(d)):r.ondatachannel=({channel:n})=>{d=n,w(n)},r.onnegotiationneeded=async()=>{try{k=!0,await r.setLocalDescription();let n=await T(r);s.signal?.(n)}catch(n){s.error?.(n)}finally{k=!1}},r.onconnectionstatechange=()=>{["disconnected","failed","closed"].includes(r.connectionState)&&s.close?.()},r.ontrack=n=>{s.track?.(n.track,n.streams[0]),s.stream?.(n.streams[0])},r.onremovestream=n=>s.stream?.(n.stream),t&&(r.canTrickleIceCandidates||r.onnegotiationneeded()),{created:Date.now(),connection:r,get channel(){return d},get isDead(){return r.connectionState==="closed"},async signal(n){if(!(d?.readyState==="open"&&!n.sdp?.includes("a=rtpmap")))try{if(n.type===He){if(k||r.signalingState!=="stable"&&!x){if(t)return;await C([r.setLocalDescription({type:"rollback"}),r.setRemoteDescription(n)])}else await r.setRemoteDescription(n);await r.setLocalDescription();let f=await T(r);return s.signal?.(f),f}else if(n.type===dt){x=!0;try{await r.setRemoteDescription(n)}finally{x=!1}}}catch(f){s.error?.(f)}},sendData:n=>d.send(n),destroy:()=>{d?.close(),r.close(),k=!1,x=!1},setHandlers:n=>Object.assign(s,n),offerPromise:t?new Promise(n=>s.signal=f=>{f.type===He&&n(f)}):Promise.resolve(),addStream:n=>n.getTracks().forEach(f=>r.addTrack(f,n)),removeStream:n=>r.getSenders().filter(f=>n.getTracks().includes(f.track)).forEach(f=>r.removeTrack(f)),addTrack:(n,f)=>r.addTrack(n,f),removeTrack:n=>{let f=r.getSenders().find(h=>h.track===n);f&&r.removeTrack(f)},replaceTrack:(n,f)=>{let h=r.getSenders().find(J=>J.track===n);if(h)return h.replaceTrack(f)}}},pt=[...j(3,(t,c)=>`stun:stun${c||""}.l.google.com:19302`),"stun:stun.cloudflare.com:3478"].map(t=>({urls:t}));var mt=Object.getPrototypeOf(Uint8Array),we=12,Ge=0,he=Ge+we,ge=he+1,ne=ge+1,re=ne+1,F=16*2**10-re,ye=255,Ne="bufferedamountlow",X=t=>"@_"+t,qe=(t,c,l)=>{let i={},r={},s={},k={},x={},d={},w={},T={onPeerJoin:B,onPeerLeave:B,onPeerStream:B,onPeerTrack:B},n=(e,a)=>(e?Array.isArray(e)?e:[e]:Ce(i)).flatMap(p=>{let m=i[p];return m?a(p,m):(console.warn(`${I}: no peer with id ${p} found`),[])}),f=e=>{i[e]&&(delete i[e],delete k[e],delete x[e],T.onPeerLeave(e),c(e))},h=e=>{if(r[e])return s[e];if(!e)throw M("action type argument is required");let a=H(e);if(a.byteLength>we)throw M(`action type string "${e}" (${a.byteLength}b) exceeds byte limit (${we}). Hint: choose a shorter name.`);let p=new Uint8Array(we);p.set(a);let m=0;return r[e]={onComplete:B,onProgress:B,setOnComplete:o=>r[e]={...r[e],onComplete:o},setOnProgress:o=>r[e]={...r[e],onProgress:o},send:async(o,u,y,A)=>{if(y&&typeof y!="object")throw M("action meta argument must be an object");let S=typeof o;if(S==="undefined")throw M("action data cannot be undefined");let D=S!=="string",g=o instanceof Blob,O=g||o instanceof ArrayBuffer||o instanceof mt;if(y&&!O)throw M("action meta argument can only be used with binary data");let v=O?new Uint8Array(g?await o.arrayBuffer():o):H(D?N(o):o),_=y?H(N(y)):null,b=Math.ceil(v.byteLength/F)+(y?1:0)||1,P=j(b,(U,L)=>{let R=L===b-1,q=y&&L===0,$=new Uint8Array(re+(q?_.byteLength:R?v.byteLength-F*(b-(y?2:1)):F));return $.set(p),$.set([m],he),$.set([R|q<<1|O<<2|D<<3],ge),$.set([Math.round((L+1)/b*ye)],ne),$.set(y?q?_:v.subarray((L-1)*F,L*F):v.subarray(L*F,(L+1)*F),re),$});return m=m+1&ye,C(n(u,async(U,L)=>{let{channel:R}=L,q=0;for(;q<b;){let $=P[q];if(R.bufferedAmount>R.bufferedAmountLowThreshold&&await new Promise(tt=>{let _e=()=>{R.removeEventListener(Ne,_e),tt()};R.addEventListener(Ne,_e)}),!i[U])break;L.sendData($),q++,A?.($[ne]/ye,U,y)}}))}},s[e]||=[r[e].send,r[e].setOnComplete,r[e].setOnProgress]},J=(e,a)=>{let p=new Uint8Array(a),m=W(p.subarray(Ge,he)).replaceAll("\0",""),[o]=p.subarray(he,ge),[u]=p.subarray(ge,ne),[y]=p.subarray(ne,re),A=p.subarray(re),S=!!(u&1),D=!!(u&2),g=!!(u&4),O=!!(u&8);if(!r[m]){console.warn(`${I}: received message with unregistered type (${m})`);return}k[e]||={},k[e][m]||={};let v=k[e][m][o]||={chunks:[]};if(D?v.meta=G(W(A)):v.chunks.push(A),r[m].onProgress(y/ye,e,v.meta),!S)return;let _=new Uint8Array(v.chunks.reduce((b,P)=>b+P.byteLength,0));if(v.chunks.reduce((b,P)=>(_.set(P,b),b+P.byteLength),0),delete k[e][m][o],g)r[m].onComplete(_,e,v.meta);else{let b=W(_);r[m].onComplete(O?G(b):b,e)}},K=async()=>{await pe(""),await new Promise(e=>setTimeout(e,99)),V(i).forEach(([e,a])=>{a.destroy(),delete i[e]}),l()},[Q,be]=h(X("ping")),[ce,ie]=h(X("pong")),[le,fe]=h(X("signal")),[Y,Z]=h(X("stream")),[ue,de]=h(X("track")),[pe,Pe]=h(X("leave"));return t((e,a)=>{i[a]||(i[a]=e,e.setHandlers({data:p=>J(a,p),stream:p=>{T.onPeerStream(p,a,d[a]),delete d[a]},track:(p,m)=>{T.onPeerTrack(p,m,a,w[a]),delete w[a]},signal:p=>le(p,a),close:()=>f(a),error:p=>{console.error(p),f(a)}}),T.onPeerJoin(a))}),be((e,a)=>ce("",a)),ie((e,a)=>{x[a]?.(),delete x[a]}),fe((e,a)=>i[a]?.signal(e)),Z((e,a)=>d[a]=e),de((e,a)=>w[a]=e),Pe((e,a)=>f(a)),Me&&addEventListener("beforeunload",K),{makeAction:h,leave:K,ping:async e=>{if(!e)throw M("ping() must be called with target peer ID");let a=Date.now();return Q("",e),await new Promise(p=>x[e]=p),Date.now()-a},getPeers:()=>ee(V(i).map(([e,a])=>[e,a.connection])),addStream:(e,a,p)=>n(a,async(m,o)=>{p&&await Y(p,m),o.addStream(e)}),removeStream:(e,a)=>n(a,(p,m)=>m.removeStream(e)),addTrack:(e,a,p,m)=>n(p,async(o,u)=>{m&&await ue(m,o),u.addTrack(e,a)}),removeTrack:(e,a)=>n(a,(p,m)=>m.removeTrack(e)),replaceTrack:(e,a,p,m)=>n(p,async(o,u)=>{m&&await ue(m,o),u.replaceTrack(e,a)}),onPeerJoin:e=>T.onPeerJoin=e,onPeerLeave:e=>T.onPeerLeave=e,onPeerStream:e=>T.onPeerStream=e,onPeerTrack:e=>T.onPeerTrack=e}};var yt=20,wt=5333,ze=57333,Fe=({init:t,subscribe:c,announce:l})=>{let i={},r=!1,s,k,x;return(d,w,T)=>{let{appId:n}=d;if(i[n]?.[w])return i[n][w];let f={},h={},J=te(I,n,w),K=z(J),Q=z(te(J,E)),be=$e(d.password||"",n,w),ce=o=>async u=>({type:u.type,sdp:await o(be,u.sdp)}),ie=ce(Ie),le=ce(Ue),fe=()=>ve(!0,d),Y=(o,u,y)=>{if(h[u]){h[u]!==o&&o.destroy();return}h[u]=o,m(o,u),f[u]?.forEach((A,S)=>{S!==y&&A.destroy()}),delete f[u]},Z=(o,u)=>{h[u]===o&&delete h[u]},ue=(o,u)=>{if(h[o])return;let y=f[o]?.[u];y&&(delete f[o][u],y.destroy())},de=o=>(k.push(...j(o,fe)),C(k.splice(0,o).map(u=>u.offerPromise.then(le).then(y=>({peer:u,offer:y}))))),pe=(o,u)=>T?.({error:`incorrect password (${d.password}) when decrypting ${u}`,appId:n,peerId:o,roomId:w}),Pe=o=>async(u,y,A)=>{let[S,D]=await C([K,Q]);if(u!==S&&u!==D)return;let{peerId:g,offer:O,answer:v,peer:_}=typeof y=="string"?G(y):y;if(!(g===E||h[g])){if(g&&!O&&!v){if(f[g]?.[o])return;let[[{peer:b,offer:P}],U]=await C([de(1),z(te(J,g))]);f[g]||=[],f[g][o]=b,setTimeout(()=>ue(g,o),e[o]*.9),b.setHandlers({connect:()=>Y(b,g,o),close:()=>Z(b,g)}),A(U,N({peerId:E,offer:P}))}else if(O){if(f[g]?.[o]&&E>g)return;let P=ve(!1,d);P.setHandlers({connect:()=>Y(P,g,o),close:()=>Z(P,g)});let U;try{U=await ie(O)}catch{pe(g,"offer");return}if(P.isDead)return;let[L,R]=await C([z(te(J,g)),P.signal(U)]);A(L,N({peerId:E,answer:await le(R)}))}else if(v){let b;try{b=await ie(v)}catch{pe(g,"answer");return}if(_)_.setHandlers({connect:()=>Y(_,g,o),close:()=>Z(_,g)}),_.signal(b);else{let P=f[g]?.[o];P&&!P.isDead&&P.signal(b)}}}};if(!d)throw M("requires a config map as the first argument");if(!n&&!d.firebaseApp)throw M("config map is missing appId field");if(!w)throw M("roomId argument required");if(!r){let o=t(d);k=j(yt,fe),s=Array.isArray(o)?o:[o],r=!0,x=setInterval(()=>k=k.filter(u=>{let y=Date.now()-u.created<ze;return y||u.destroy(),y}),ze*1.03)}let e=s.map(()=>wt),a=[],p=s.map(async(o,u)=>c(await o,await K,await Q,Pe(u),de));C([K,Q]).then(([o,u])=>{let y=async(A,S)=>{let D=await l(A,o,u);typeof D=="number"&&(e[S]=D),a[S]=setTimeout(()=>y(A,S),e[S])};p.forEach(async(A,S)=>{await A,y(await s[S],S)})});let m=B;return i[n]||={},i[n][w]=qe(o=>m=o,o=>delete h[o],()=>{delete i[n][w],a.forEach(clearTimeout),p.forEach(async o=>(await o)()),clearInterval(x)})}};var Qe={},Ae={},Ye={},oe={},se={},ae={},Ke={},ke={},ht="announce",Ze=20,Ve=10,gt=33333,kt=120333,bt=3,Pt=async t=>{if(Ae[t])return Ae[t];let c=(await z(t)).slice(0,Ze);return Ae[t]=c,Ye[c]=t,c},We=async(t,c,l)=>t.send(N({action:ht,info_hash:await Pt(c),peer_id:E,...l})),Xe=(t,c,l)=>console.warn(`${I}: torrent tracker ${l?"failure":"warning"} from ${t} - ${c}`),et=Fe({init:t=>De(t,xt,bt).map(c=>{let l=Oe(c,r=>{let s=G(r),k=s["failure reason"],x=s["warning message"],{interval:d}=s,w=Ye[s.info_hash];if(k){Xe(i,k,!0);return}if(x&&Xe(i,x),d&&d*1e3>ae[i]&&se[i][w]){let T=Math.min(d*1e3,kt);clearInterval(oe[i][w]),ae[i]=T,oe[i][w]=setInterval(se[i][w],T)}Ke[s.offer_id]||(s.offer||s.answer)&&(Ke[s.offer_id]=!0,ke[i][w]?.(s))}),{url:i}=l;return Qe[i]=l,ke[i]={},l.ready}),subscribe:(t,c,l,i,r)=>{let{url:s}=t,k=async()=>{let x=ee((await r(Ve)).map(d=>[Te(Ze),d]));ke[t.url][c]=d=>{if(d.offer)i(c,{offer:d.offer,peerId:d.peer_id},(w,T)=>We(t,c,{answer:G(T).answer,offer_id:d.offer_id,to_peer_id:d.peer_id}));else if(d.answer){let w=x[d.offer_id];w&&i(c,{answer:d.answer,peerId:d.peer_id,peer:w.peer})}},We(t,c,{numwant:Ve,offers:V(x).map(([d,{offer:w}])=>({offer_id:d,offer:w}))})};return ae[s]=gt,se[s]||={},se[s][c]=k,oe[s]||={},oe[s][c]=setInterval(k,ae[s]),k(),()=>{clearInterval(oe[s][c]),delete ke[s][c],delete se[s][c]}},announce:t=>ae[t.url]}),Ut=Re(Qe),xt=["tracker.webtorrent.dev","tracker.openwebtorrent.com","tracker.btorrent.xyz","tracker.files.fm:7073/announce"].map(t=>"wss://"+t);window.TrysteroTorrent={joinRoom:et,selfId:E};})();

</script>
  <script>
// Банк новогодних вопросов (80 вопросов, 8 категорий, 100-500 очков).
window.QUIZ_CATS = [
  {id:'kino',  title:'Новогоднее кино',        icon:'🎬'},
  {id:'ded',   title:'Дед Мороз и Снегурочка', icon:'🎅'},
  {id:'food',  title:'Мандарины и застолье',   icon:'🍊'},
  {id:'songs', title:'Песни и ёлка',           icon:'🎵'},
  {id:'trad',  title:'Традиции и приметы',     icon:'🎄'},
  {id:'world', title:'Новый год в мире',       icon:'🌍'},
  {id:'snow',  title:'Зима и снег',            icon:'❄️'},
  {id:'blitz', title:'Застольный блиц',        icon:'⚡'}
];

window.QUIZ_RAW_ALL = [
  ["kino1", "kino", 100, "В какой город по ошибке улетел Женя Лукашин в фильме «Ирония судьбы»?", ["В Ленинград", "В Киев", "В Сочи", "В Минск"], 1, "Он вылетал из Москвы, а очутился в Ленинграде!"],
  ["kino2", "kino", 100, "Как звучит знаменитое банное пожелание из «Иронии судьбы»?", ["С лёгким паром!", "С новым годом!", "С пылу с жару!", "С полки на полку!"], 1, "«С лёгким паром!»"],
  ["kino3", "kino", 200, "Кто снял фильм «Ирония судьбы, или С лёгким паром!»?", ["Эльдар Рязанов", "Леонид Гайдай", "Георгий Данелия", "Марк Захаров"], 1, "Режиссёр — Эльдар Александрович Рязанов."],
  ["kino4", "kino", 200, "На какой улице Женя Лукашин ищет свою квартиру в Ленинграде (то же название, что и дома)?", ["Улица Правды", "Улица Ленина", "Улица Гагарина", "Улица Мира"], 1, "Знаменитый адрес — улица Правды!"],
  ["kino5", "kino", 300, "В каком городе Женя Лукашин должен был встретить Новый год с невестой Галей?", ["В Москве", "В Ленинграде", "В Новосибирске", "В Свердловске"], 1, "Женя живёт в Москве, летит домой — а попадает в Ленинград."],
  ["kino6", "kino", 300, "Какая актриса сыграла Надю в «Иронии судьбы»?", ["Барбара Брыльска", "Людмила Гурченко", "Наталья Гундарева", "Алиса Фрейндлих"], 1, "Барбара Брыльска."],
  ["kino7", "kino", 400, "Кто озвучил Надю в «Иронии судьбы», потому что у Барбары Брыльски был заметный польский акцент?", ["Валентина Талызина", "Нина Усатова", "Светлана Немоляева", "Ия Саввина"], 1, "Валентина Талызина."],
  ["kino8", "kino", 400, "В фильме «Карнавальная ночь» как зовут занудного чиновника, мешающего веселью?", ["Товарищ Огурцов", "Товарищ Баранкин", "Товарищ Шишкин", "Товарищ Горохов"], 1, "Товарищ Огурцов — «Сердитый, вредный...»."],
  ["kino9", "kino", 500, "Кто исполняет песню «Пять минут» в фильме «Карнавальная ночь»?", ["Лев Лещенко", "Иосиф Кобзон", "Муслим Магомаев", "Эдуард Хиль"], 1, "Песню поёт Лев Лещенко."],
  ["kino10", "kino", 500, "Как зовут мудрого царя в сказке «Снегурочка» (1968)?", ["Царь Берендей", "Царь Гвидон", "Царь Салтан", "Царь Кощей"], 1, "Царь Берендей."],
  ["ded1", "ded", 100, "В каком городе России живёт Дед Мороз?", ["В Великом Устюге", "В Суздале", "В Твери", "В Сочи"], 1, "Великий Устюг — вотчина Деда Мороза."],
  ["ded2", "ded", 100, "Как зовут внучку Деда Мороза?", ["Снегурочка", "Зимушка", "Метелица", "Вьюга"], 1, "Снегурочка."],
  ["ded3", "ded", 200, "Как зовут финского Деда Мороза из Лапландии?", ["Йоулупукки", "Санта-Клаус", "Пер-Ноэль", "Баббо Натале"], 1, "Йоулупукки живёт в Рованиеми (Лапландия)."],
  ["ded4", "ded", 200, "На каких животных Дед Мороз обычно ездит по русским сказкам?", ["На тройке лошадей", "На трёх пингвинах", "На трёх кенгуру", "На трёх страусах"], 1, "На тройке лошадей."],
  ["ded5", "ded", 300, "Какой цвет шубы у русского Деда Мороза (наряду с красным)?", ["Синий (голубой)", "Жёлтый", "Розовый", "Чёрный"], 1, "Синяя (голубая) шуба — классика наряду с красной."],
  ["ded6", "ded", 300, "Из чего старик со старухой в сказке вылепили Снегурочку?", ["Из снега", "Из теста", "Из глины", "Из сахара"], 1, "Из снега."],
  ["ded7", "ded", 400, "Как зовут волшебницу, которая прилетает на метле к итальянским детям 6 января?", ["Бефана", "Баба Яга", "Гингема", "Бастинда"], 1, "Бефана (Befana)."],
  ["ded8", "ded", 400, "Что Дед Мороз носит за спиной для подарков?", ["Мешок", "Чемодан на колёсиках", "Рюкзак школьный", "Корзину для пикника"], 1, "Мешок с подарками."],
  ["ded9", "ded", 500, "Как зовут Деда Мороза во Франции (Père Noël)?", ["Пэр Ноэль", "Папа Ноэль", "Месье Жан", "Ноэль Пер"], 1, "Пэр Ноэль — «Дедушка Рождество»."],
  ["ded10", "ded", 500, "В какой стране Санта-Клауса (Sinterklaas) встречают вместе с помощником Чёрным Питом?", ["Нидерланды (Голландия)", "Финляндия", "Канада", "Австрия"], 1, "В Нидерландах."],
  ["food1", "food", 100, "Какой цитрус считается главным символом новогоднего стола?", ["Мандарин", "Лайм", "Помело", "Лимон"], 1, "Мандарины — главный новогодний запах!"],
  ["food2", "food", 100, "С какой рыбой готовят салат «Сельдь под шубой»?", ["С селёдкой", "С тунцом", "С семгой", "С минтаем"], 1, "С сельдью, свёклой, картофелем и майонезом."],
  ["food3", "food", 200, "Что принято открывать под бой курантов?", ["Шампанское", "Кефир", "Квас", "Молоко"], 1, "Шампанское."],
  ["food4", "food", 200, "Какой зелёный ингредиент из банки традиционно добавляют в советский «Оливье»?", ["Зелёный горошек", "Капусту кимчи", "Огурцы маринованные целиком", "Брюссельскую капусту"], 1, "Зелёный горошек!"],
  ["food5", "food", 300, "Как называется закуска из плавленого сыра, чеснока и майонеза (часто на крекере)?", ["Сырная закуска «Сыр с чесноком»", "Ухa", "Окрошка", "Холодец"], 1, "Плавленый сыр с чесноком и майонезом."],
  ["food6", "food", 300, "Какой слоёный торт готовят из коржей и крема и зовут именем французского полководца?", ["Наполеон", "Медовик", "Захер", "Прага"], 1, "Торт «Наполеон»."],
  ["food7", "food", 400, "Какой тортик делают из мёда и обжаренных коржей с кремом?", ["Медовик", "Наполеон", "Эстерхази", "Тирамису"], 1, "Медовик."],
  ["food8", "food", 400, "Как называется сладкий напиток, который варят из сухофруктов?", ["Узвар", "Кефир", "Сбитень из молока", "Квас из хлеба"], 1, "Узвар — традиционный компот из сухофруктов."],
  ["food9", "food", 500, "Сколько виноградин принято съедать в Испании в новогоднюю ночь?", ["12", "5", "7", "24"], 1, "12 виноградин — по одной на каждый месяц года."],
  ["food10", "food", 500, "Какое блюдо из теста и мяса хозяйки лепят всей семьёй в Сибири к новогодним праздникам, замораживая на морозе?", ["Пельмени", "Блины", "Чебуреки", "Вареники с вишней"], 1, "Сибирские пельмени."],
  ["songs1", "songs", 100, "Продолжи песню: «В лесу родилась ёлочка, в лесу она ...»", ["Росла", "Цвела", "Плыла", "Спала"], 1, "«В лесу она росла»."],
  ["songs2", "songs", 100, "Чем обычно украшают самую верхушку ёлки?", ["Звездой", "Кастрюлей", "Ботинком", "Тапочком"], 1, "Звёздочкой или шпицем."],
  ["songs3", "songs", 200, "Продолжи песню: «Маленькой ёлочке ...»", ["Холодно зимой", "Очень жарко летом", "Весело на солнце", "Летать хочется"], 1, "«Маленькой ёлочке холодно зимой»."],
  ["songs4", "songs", 200, "Что зажигают на ёлке, от чего она становится нарядной и светящейся?", ["Гирлянду", "Бензиновую горелку", "Керосиновую лампу", "Свечи под дулом ветра"], 1, "Электрическую гирлянду."],
  ["songs5", "songs", 300, "Из какого мультфильма песня «Если б не было зимы»?", ["«Зима в Простоквашино»", "«Чебурашка»", "«Маугли»", "«Ну, погоди!»"], 1, "Песня Кота Матроскина из «Зимы в Простоквашино»."],
  ["songs6", "songs", 300, "В каком фильме звучит песня «Три белых коня»?", ["«Чародеи»", "«Ирония судьбы»", "«Карнавальная ночь»", "«Морозко»"], 1, "«Чародеи»: «Три белых коня, три белых коня — декабрь, и январь, и февраль...»"],
  ["songs7", "songs", 400, "Из какого фильма песня «Снег кружится, летает, летает...»?", ["«Чародеи»", "«Один дома»", "«Гостья из будущего»", "«Приключения Электроника»"], 1, "Из фильма «Чародеи»."],
  ["songs8", "songs", 400, "Как называется песня: «Пять минут, пять минут — это много или мало...»?", ["«Пять минут»", "«Пять минут до года»", "«Часы идут»", "«Полночь»"], 1, "Песня «Пять минут» из «Карнавальной ночи»."],
  ["songs9", "songs", 500, "В каком мультфильме звучит «Песенка мамонтёнка»?", ["«Мама для мамонтёнка»", "«38 попугаев»", "«Крошка Енот»", "«Винни-Пух»"], 1, "«Мама для мамонтёнка» (1981)."],
  ["songs10", "songs", 500, "В песне «Jingle Bells» слово «bells» означает...", ["Колокольчики", "Бубны (карты)", "Банки", "Бусы"], 1, "Jingle Bells — «звенят колокольчики (бубенцы)»!"],
  ["trad1", "trad", 100, "Какие часы на Красной площади отсчитывают последние секунды года?", ["Куранты на Спасской башне", "Часы на вокзале", "Будильник с кукушкой", "Песочные часы"], 1, "Куранты на Спасской башне Московского Кремля."],
  ["trad2", "trad", 100, "На какой праздник наряжают ёлку?", ["Новый год", "Пасху", "1 Мая", "День знаний"], 1, "Новый год."],
  ["trad3", "trad", 200, "Что делают с бумажкой с загаданным желанием под бой курантов по новогодней примете?", ["Сжигают и пепел бросают в шампанское", "Отправляют по почте", "Пускают бумажку по воде в унитазе", "Вешают на мороз"], 1, "Сжигают и бросают пепел в бокал с шампанским."],
  ["trad4", "trad", 200, "Какое животное идёт по китайскому календарю сразу после Змеи?", ["Лошадь", "Кот", "Тигр", "Дракон"], 1, "После Змеи — Лошадь."],
  ["trad5", "trad", 300, "Что по новогодней примете нельзя делать на Новый год, чтобы весь год не быть в долгах?", ["Отдавать и занимать деньги в долг", "Смеяться за столом", "Есть мандарины", "Дарить подарки"], 1, "Не давать и не брать в долг в новогоднюю ночь."],
  ["trad6", "trad", 300, "В какой обуви (или предмете у камина) дети на Западе ждут подарки Санты?", ["В носке (рождественском чулке)", "В ластах для плавания", "В коньках на льду", "В галошах на крыше"], 1, "В специальном новогоднем носке-чулке у камина."],
  ["trad7", "trad", 400, "Когда празднуют «Старый Новый год»?", ["В ночь с 13 на 14 января", "В ночь с 1 на 2 января", "25 декабря", "В конце ноября"], 1, "Ночь с 13 на 14 января — по старому юлианскому календарю."],
  ["trad8", "trad", 400, "Какой русский царь ввёл празднование Нового года 1 января с украшением ёлок?", ["Пётр I", "Иван Грозный", "Николай II", "Александр III"], 1, "Пётр I — указом 1699 года."],
  ["trad9", "trad", 500, "Какого числа 1 января было бы по старому юлианскому календарю (когда празднуют Старый Новый год)?", ["13 января", "14 января", "12 января", "15 января"], 1, "Старый Новый год — 14 января по новому стилю (1 января по старому стилю празднуют в ночь с 13 на 14)."],
  ["trad10", "trad", 500, "В каком веке Пётр I ввёл празднование Нового года 1 января?", ["В XVII веке (1699/1700)", "В XIX веке", "В XX веке", "В XV веке"], 1, "1699 год — конец XVII века, первый праздник 1 января отметили в январе 1700 года."],
  ["world1", "world", 100, "В каком городе на Таймс-сквере падает огромный светящийся шар в Новый год?", ["Нью-Йорк", "Лондон", "Париж", "Токио"], 1, "Нью-Йорк, Таймс-сквер, США."],
  ["world2", "world", 100, "Под какие знаменитые часы Лондона встречают Новый год?", ["Биг-Бен", "Пизанские часы", "Эйфелевы часы", "Колокол Парижской богоматери"], 1, "Биг-Бен (Элизабет-тауэр)."],
  ["world3", "world", 200, "Что выбрасывают из окон или бьют у порога в Новый год в Дании?", ["Старую посуду (тарелки и чашки)", "Телевизоры", "Мягкие игрушки", "Подушки"], 1, "В Дании бьют старую посуду — чем больше осколков у двери, тем больше удачи и друзей."],
  ["world4", "world", 200, "Какой фрукт едят по одному штучке на каждый удар часов в Испании?", ["Виноград", "Апельсин целиком", "Киви", "Банан"], 1, "12 виноградин."],
  ["world5", "world", 300, "В какой стране на новогодний стол ставят кагами-мочи (два круглых рисовых пирожных)?", ["Япония", "Корея", "Вьетнам", "Таиланд"], 1, "Япония — кагами-мочи символизируют богов и достаток."],
  ["world6", "world", 300, "Как называется новогоднее украшение у входа в японский дом из сосны и бамбука?", ["Кадомацу", "Кимоно", "Оригами", "Суши"], 1, "Кадомацу."],
  ["world7", "world", 400, "Сколько раз бьют колокол в японских храмах в новогоднюю ночь (обряд дзёя-но канэ)?", ["108 раз", "12 раз", "100 раз", "50 раз"], 1, "108 раз — по числу земных желаний-страстей."],
  ["world8", "world", 400, "На какой площади Парижа и на каких полях гуляют толпы в Новый год под бой часов?", ["Елисейские Поля", "Красная площадь", "Площадь Тяньаньмэнь", "Сенатская площадь"], 1, "Елисейские Поля в Париже."],
  ["world9", "world", 500, "В какой стране встречают Новый год одними из первых на Земле — на островах Кирибати (часовой пояс UTC+14)?", ["В Тихом океане", "В Атлантическом океане", "В Индийском океане", "В Северном Ледовитом"], 1, "Кирибати — острова в Тихом океане."],
  ["world10", "world", 500, "В каком австралийском городе знаменитый новогодний салют запускают с Оперного театра и моста Харбор-Бридж?", ["Сидней", "Мельбурн", "Канберра", "Перт"], 1, "Сидней."],
  ["snow1", "snow", 100, "Что падает с неба зимой белое и пушистое?", ["Снег", "Песок", "Листья", "Капли дождя"], 1, "Снег!"],
  ["snow2", "snow", 100, "Из какого материала обычно лепят снеговика?", ["Из снега", "Из песка", "Из соломы", "Из льда из холодильника"], 1, "Из снега."],
  ["snow3", "snow", 200, "Какой овощ традиционно втыкают снеговику вместо носа?", ["Морковь", "Огурец", "Картофель", "Свёклу"], 1, "Морковку — «морковный нос»!"],
  ["snow4", "snow", 200, "Какой птиц «снегирь» (какой цвет грудки у снегиря)?", ["Ярко-красный", "Синий с зелёным", "Полосатый жёлтый", "Фиолетовый"], 1, "У снегиря красная грудка."],
  ["snow5", "snow", 300, "При какой температуре замерзает чистая вода?", ["При 0 градусах Цельсия", "При +10 градусах", "При −20 градусах", "При +5 градусах"], 1, "При 0 °C."],
  ["snow6", "snow", 300, "Как называется тёплая шапка с длинными ушами, завязанными под подбородком?", ["Ушанка", "Панама", "Кепка", "Берет"], 1, "Шапка-ушанка."],
  ["snow7", "snow", 400, "Что находится в центре снежинки, если смотреть на её симметрию — сколько основных лучей у классической снежинки?", ["Шесть", "Четыре", "Восемь", "Три"], 1, "Шесть лучей (шестиугольная симметрия)."],
  ["snow8", "snow", 400, "Как называется спорт, где бегут на лыжах и стреляют из винтовки на стрельбище?", ["Биатлон", "Фигурное катание", "Сноуборд", "Кёрлинг"], 1, "Биатлон."],
  ["snow9", "snow", 500, "В каком виде спорта спортсмены на коньках выметают лёд щётками перед камнем?", ["Кёрлинг", "Хоккей", "Бобслей", "Скелетон"], 1, "Кёрлинг."],
  ["snow10", "snow", 500, "В какой стране находится курорт Санкт-Мориц и горы Маттерхорн (Зимние Олимпиады)?", ["Швейцария", "Норвегия", "Чили", "Япония"], 1, "Швейцария — Маттерхорн в Альпах."],
  ["blitz1", "blitz", 100, "Что говорят за столом, когда чокаются бокалами, поздравляя с Новым годом?", ["С Новым годом!", "Приятного аппетита навсегда!", "До свидания!", "Спокойной ночи!"], 1, "С Новым годом!"],
  ["blitz2", "blitz", 100, "Как называется круглый бублик с дыркой, который любят есть с чаем?", ["Баранка (бублик)", "Сосиска", "Пельмень", "Котлета"], 1, "Бублик / баранка."],
  ["blitz3", "blitz", 200, "В сказке «Заюшкина избушка» кто выгнал лису из лубяной избушки и помог зайчику?", ["Петух", "Слон", "Кот", "Сорока"], 1, "Петух — петушок-золотой гребешок!"],
  ["blitz4", "blitz", 200, "В какой металлический держатель ставят горячий стакан чая в поезде?", ["Подстаканник", "Поднос", "Самовар", "Сахарница"], 1, "Подстаканник."],
  ["blitz5", "blitz", 300, "У Коли было 12 яблок, он съел половину и ещё одно. Сколько осталось?", ["5", "6", "4", "7"], 1, "Половина от 12 = 6, 12 − 6 − 1 = 5 яблок."],
  ["blitz6", "blitz", 300, "Что идёт то в гору, то под гору, а весь путь на месте стоит (загадка)?", ["Дорога", "Эскалатор", "Река в лесу", "Лестница"], 1, "Дорога."],
  ["blitz7", "blitz", 400, "Брат с сестрой разрезали праздничный торт на 8 равных кусков. Брат съел 3, сестра 2. Какую долю торта съели вместе?", ["5/8 (больше половины)", "1/2", "3/8", "Весь торт"], 1, "3 + 2 = 5 кусков из 8 — это 5/8."],
  ["blitz8", "blitz", 400, "Сколько минут в двух часах?", ["120", "60", "100", "180"], 1, "2 × 60 = 120 минут."],
  ["blitz9", "blitz", 500, "Петух стоит на одной ноге и весит 4 кг. Сколько он будет весить, если встанет на две ноги?", ["4 кг", "8 кг", "2 кг", "6 кг"], 1, "Вес петуха не меняется от количества ног — 4 кг!"],
  ["blitz10", "blitz", 500, "Какой зимний месяц самый короткий в году (28 или 29 дней)?", ["Февраль", "Декабрь", "Январь", "Все зимние одинаковые"], 1, "Февраль — 28 дней (в високосный — 29)."],

  // Дополнительные вопросы — расширенный набор
  ["kino11", "kino", 100, "Как называется фильм, в котором герои каждый год ходят в баню 31 декабря?", ["Ирония судьбы, или С лёгким паром!", "Карнавальная ночь", "Чародеи", "Морозко"], 1, "Это «Ирония судьбы, или С лёгким паром!»."],
  ["kino12", "kino", 200, "Как зовут главного героя мультфильма «Зима в Простоквашино»?", ["Дядя Фёдор", "Кот Леопольд", "Карлсон", "Крокодил Гена"], 1, "Главный герой — Дядя Фёдор."],
  ["kino13", "kino", 300, "Какой подарок получил мальчик в фильме «Чародеи»?", ["Волшебную палочку", "Летающий ковёр", "Золотое яблоко", "Волшебное кольцо"], 1, "В фильме важную роль играет волшебная палочка."],
  ["kino14", "kino", 400, "Кто сыграл роль товарища Огурцова в «Карнавальной ночи»?", ["Игорь Ильинский", "Юрий Никулин", "Евгений Леонов", "Андрей Миронов"], 1, "Товарища Огурцова сыграл Игорь Ильинский."],
  ["kino15", "kino", 500, "Как называется мультфильм о девочке, которая отправилась искать брата Кая?", ["Снежная королева", "Двенадцать месяцев", "Щелкунчик", "Снегурочка"], 1, "Это мультфильм «Снежная королева»."],

  ["ded11", "ded", 100, "Как зовут внучку Деда Мороза?", ["Снегурочка", "Метелица", "Морозинка", "Зимушка"], 1, "Её зовут Снегурочка."],
  ["ded12", "ded", 200, "Как обычно называют посох Деда Мороза?", ["Волшебный посох", "Золотой меч", "Снежный жезл", "Ледяное копьё"], 1, "У Деда Мороза волшебный посох."],
  ["ded13", "ded", 300, "В каком месяце отмечают день рождения Деда Мороза в России?", ["В ноябре", "В декабре", "В январе", "В феврале"], 1, "День рождения Деда Мороза отмечают 18 ноября."],
  ["ded14", "ded", 400, "В каком российском городе находится официальная резиденция Деда Мороза?", ["В Великом Устюге", "В Суздале", "В Мурманске", "В Архангельске"], 1, "Резиденция находится в Великом Устюге."],
  ["ded15", "ded", 500, "Как зовут финского рождественского волшебника?", ["Йоулупукки", "Санта-Клаус", "Пер Ноэль", "Бефана"], 1, "Финского волшебника зовут Йоулупукки."],

  ["food11", "food", 100, "Какой фрукт чаще всего ассоциируется с Новым годом в России?", ["Мандарин", "Банан", "Арбуз", "Персик"], 1, "Конечно, мандарин!"],
  ["food12", "food", 200, "Из какого овоща обычно делают классический винегрет?", ["Свёкла", "Огурец", "Перец", "Редис"], 1, "Свёкла придаёт винегрету характерный цвет."],
  ["food13", "food", 300, "Как называется салат с картофелем, горошком и майонезом, который часто готовят на Новый год?", ["Оливье", "Цезарь", "Греческий", "Мимоза"], 1, "Это салат оливье."],
  ["food14", "food", 400, "Какой напиток традиционно открывают под бой курантов?", ["Игристый напиток", "Какао", "Кефир", "Молочный коктейль"], 1, "Часто открывают бутылку игристого напитка."],
  ["food15", "food", 500, "Как называется сушёный виноград?", ["Изюм", "Курага", "Чернослив", "Финик"], 1, "Сушёный виноград — изюм."],

  ["songs11", "songs", 100, "Какой инструмент чаще всего украшает верхушку ёлки?", ["Звезда", "Колокольчик", "Снежинка", "Бант"], 1, "На верхушке часто размещают звезду."],
  ["songs12", "songs", 200, "Как называется песня со словами о маленькой ёлочке, которой холодно зимой?", ["В лесу родилась ёлочка", "Пять минут", "Кабы не было зимы", "Три белых коня"], 1, "Это песня «В лесу родилась ёлочка»."],
  ["songs13", "songs", 300, "Сколько ударов курантов обычно отсчитывают наступление Нового года?", ["12", "10", "6", "24"], 1, "Куранты бьют двенадцать раз."],
  ["songs14", "songs", 400, "Какой музыкальный инструмент часто изображают в руках у новогоднего эльфа?", ["Колокольчик", "Труба", "Барабан", "Скрипка"], 1, "Колокольчик — распространённый атрибут эльфов."],
  ["songs15", "songs", 500, "Как называется известный балет Петра Чайковского, который часто ставят зимой?", ["Щелкунчик", "Лебединое озеро", "Спящая красавица", "Жар-птица"], 1, "Это балет «Щелкунчик»."],

  ["trad11", "trad", 100, "Какой день наступает сразу после 31 декабря?", ["1 января", "2 января", "30 декабря", "1 февраля"], 1, "Первое января — первый день нового года."],
  ["trad12", "trad", 200, "Что обычно загадывают люди под бой курантов?", ["Желание", "Загадку", "Пароль", "Маршрут"], 1, "Под бой курантов загадывают желание."],
  ["trad13", "trad", 300, "Как называется украшение из переплетённых ветвей, которое вешают на дверь?", ["Рождественский венок", "Гирлянда", "Мишура", "Серпантин"], 1, "Это рождественский венок."],
  ["trad14", "trad", 400, "Какой календарь определяет дату китайского Нового года?", ["Лунно-солнечный", "Только солнечный", "Школьный", "Производственный"], 1, "Дата связана с традиционным лунно-солнечным календарём."],
  ["trad15", "trad", 500, "Как называется период между Новым годом и Крещением в русской традиции?", ["Святки", "Масленица", "Пасха", "Петров пост"], 1, "Этот период называют Святками."],

  ["world11", "world", 100, "В какой стране находится город Рованиеми, который связывают с Санта-Клаусом?", ["Финляндия", "Италия", "Канада", "Австралия"], 1, "Рованиеми находится в Финляндии."],
  ["world12", "world", 200, "В какой стране Новый год традиционно встречают первым среди крупных населённых стран?", ["Кирибати", "Франция", "Бразилия", "Египет"], 1, "Острова Кирибати находятся в одном из самых ранних часовых поясов."],
  ["world13", "world", 300, "Как называется японский обычай очищения дома перед Новым годом?", ["Оосодзи", "Ханами", "Кабуки", "Икебана"], 1, "Оосодзи — большая предновогодняя уборка."],
  ["world14", "world", 400, "В какой стране на Новый год принято съедать 12 виноградин под бой часов?", ["Испания", "Норвегия", "Китай", "Канада"], 1, "В Испании съедают по виноградине на каждый удар часов."],
  ["world15", "world", 500, "Как называется традиционный новогодний праздник в Шотландии?", ["Хогманай", "Октоберфест", "Дивали", "Ханука"], 1, "Шотландский Новый год называется Хогманай."],

  ["snow11", "snow", 100, "При какой температуре вода замерзает при обычном атмосферном давлении?", ["0 °C", "10 °C", "−10 °C", "100 °C"], 1, "Обычно вода замерзает при 0 °C."],
  ["snow12", "snow", 200, "Сколько лучей обычно изображают у снежинки в природе?", ["Шесть", "Четыре", "Пять", "Восемь"], 1, "Кристаллы снежинок обычно имеют шестилучевую симметрию."],
  ["snow13", "snow", 300, "Как называется сильный ветер со снегом?", ["Метель", "Роса", "Засуха", "Туман"], 1, "Сильный ветер со снегом — метель."],
  ["snow14", "snow", 400, "Как называется тонкий слой льда на дороге?", ["Гололёд", "Иней", "Наст", "Сугроб"], 1, "Это гололёд."],
  ["snow15", "snow", 500, "Как называется снежный обвал в горах?", ["Лавина", "Цунами", "Шторм", "Гейзер"], 1, "Снежный обвал — лавина."],

  ["blitz11", "blitz", 100, "Сколько месяцев в году?", ["12", "10", "11", "13"], 1, "В году 12 месяцев."],
  ["blitz12", "blitz", 200, "Что тяжелее: килограмм снега или килограмм мандаринов?", ["Одинаково", "Снег", "Мандарины", "Зависит от коробки"], 1, "И то и другое весит один килограмм."],
  ["blitz13", "blitz", 300, "На ёлке было 8 шаров. Три сняли. Сколько шаров осталось?", ["5", "3", "8", "11"], 1, "8 − 3 = 5 шаров."],
  ["blitz14", "blitz", 400, "Какое число получится, если сложить 12 и 15?", ["27", "25", "26", "28"], 1, "12 + 15 = 27."],
  ["blitz15", "blitz", 500, "У трёх саней по четыре полозья. Сколько всего полозьев?", ["12", "7", "9", "16"], 1, "3 × 4 = 12 полозьев."]

];

// Смешные ники как в ролике
window.FUN_NICKS = [
  'Батя','Бабушка','Дедушка','Тётя Оля','Дима','Лена','Тёща','Зять','Внучка',
  'Сват','Соседка','Сосед','Крёстный','Кум','Шурин','Свекровь','Братюня','Сестрёнка',
  'Мамуля','Папуля','Дядя Жора','Племянник','Кот Барсик','Сосед с перфоратором'
];
window.NY_EMOJIS = ['🎄','🎅','❄️','🎁','🍊','⭐','🥂','🔔','🦌','⛄','🎉','🧤'];

(function(){
  var byKey = {};
  window.QUESTIONS = window.QUIZ_RAW_ALL.map(function(r){
    return {id:r[0], cat:r[1], points:r[2], q:r[3], options:r[4], a:r[5]-1, note:r[6]||''};
  });
})();

</script>
  <script>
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

</script>
  <script>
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

</script>
  <script>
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

</script>
  <script>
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

</script>
  <script>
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

</script>
</body>
</html>
