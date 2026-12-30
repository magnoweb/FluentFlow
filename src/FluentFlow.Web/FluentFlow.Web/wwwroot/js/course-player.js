window.FluentFlow = window.FluentFlow || {};

// ── Aula de um curso (LessonPlayer.razor) ─────────────────────────────────────
// O <video> usa os controlos do browser; aqui ficam a retoma, os avisos ao .NET,
// o áudio das frases e os atalhos. Só toca uma coisa de cada vez. Tempos em segundos.
(function () {
    const REPORT_EVERY = 5;
    const state = { ref: null, root: null, video: null, phrase: null, queue: null, lastReport: 0, lastTime: 0, handlers: null };

    function invoke(method, ...args) {
        if (state.ref) state.ref.invokeMethodAsync(method, ...args).catch(() => { /* componente já descartado */ });
    }

    function pauseMedia(except) {
        if (!state.root) return;
        state.root.querySelectorAll('video, audio').forEach(m => { if (m !== except && !m.paused) m.pause(); });
    }

    // ── Áudio das frases ───────────────────────────────────────────────────────
    function stopPhrase(notify) {
        const audio = state.phrase;
        state.phrase = null;
        state.queue = null;
        if (!audio) return;
        audio.pause();
        audio.removeAttribute('src');
        if (notify) invoke('OnPhraseChanged', null);
    }

    function playNext(rate) {
        const item = state.queue && state.queue.shift();
        if (!item) {
            stopPhrase(true);
            return;
        }
        const audio = state.phrase || new Audio();
        state.phrase = audio;
        audio.onended = () => { if (state.phrase === audio) playNext(rate); };
        audio.onerror = () => {
            if (state.phrase !== audio) return;
            stopPhrase(true);
            invoke('OnPhraseError', item.id);
        };
        audio.src = item.url;
        audio.playbackRate = rate || 1;
        invoke('OnPhraseChanged', item.id);
        audio.play().catch(() => { /* rede: trata o onerror; interrompido: já há outra frase */ });
    }

    /** Toca uma lista de frases: [{ id, url }]. */
    FluentFlow.coursePlayPhrases = function (items, rate) {
        stopPhrase(false);
        pauseMedia(null);
        state.queue = items.slice();
        playNext(rate);
    };

    FluentFlow.courseStopPhrases = function () { stopPhrase(true); };

    /** Pára as frases e os áudios do painel; o vídeo continua. */
    FluentFlow.courseStopAudio = function () {
        stopPhrase(true);
        pauseMedia(state.video);
    };

    // ── Voz do browser ─────────────────────────────────────────────────────────

    /** Lê o texto e só acaba no fim. Sem voz para a língua (ou se ela não arrancar), acaba logo. */
    FluentFlow.courseSpeak = function (text, lang) {
        const synth = window.speechSynthesis;
        if (!synth) return Promise.resolve();
        return new Promise(resolve => {
            const voices = synth.getVoices();
            const code = v => v.lang.replace('_', '-').toLowerCase();
            const fits = voices.filter(v => code(v).split('-')[0] === lang.split('-')[0].toLowerCase());
            // Na primeira vez a lista pode ainda vir vazia: tenta-se só com a língua
            if (voices.length && !fits.length) { resolve(); return; }

            const speech = new SpeechSynthesisUtterance(text);
            speech.voice = fits.find(v => code(v) === 'pt-br') || fits[0] || null; // o curso está em português do Brasil
            speech.lang = speech.voice ? speech.voice.lang : lang === 'pt' ? 'pt-BR' : lang;
            let guard = setTimeout(finish, 1500);
            function finish() { clearTimeout(guard); speech.onend = speech.onerror = null; resolve(); }
            speech.onstart = () => { clearTimeout(guard); guard = setTimeout(finish, 3000 + text.length * 150); };
            speech.onend = speech.onerror = finish;
            FluentFlow._speech = speech; // sem referência, o Chrome pode deitá-la fora a meio e nunca avisar o fim
            synth.cancel();
            synth.speak(speech);
        });
    };

    FluentFlow.courseStopSpeaking = function () { if (window.speechSynthesis) window.speechSynthesis.cancel(); };

    // ── Página ─────────────────────────────────────────────────────────────────

    /** Liga a página: atalhos e regra de tocar uma coisa de cada vez. */
    FluentFlow.courseOpen = function (rootId, dotNetRef) {
        FluentFlow.courseClose();
        state.ref = dotNetRef;
        const root = state.root = document.getElementById(rootId);

        const onPlay = e => {
            pauseMedia(e.target);
            stopPhrase(true);
        };
        const onHidden = () => {
            // Ao fechar o separador já não há tempo para gravar: grava-se ao escondê-lo
            const v = state.video;
            if (document.visibilityState === 'hidden' && v && v.readyState > 0 && v.currentTime > 0) invoke('OnCoursePaused', v.currentTime);
        };
        const onKey = e => {
            const v = state.video;
            if (!v || e.ctrlKey || e.altKey || e.metaKey || e.shiftKey) return;
            // Campos, botões, separadores e leitores com foco usam as suas próprias teclas
            const el = document.activeElement;
            if (el && el.closest && el.closest('input, textarea, select, button, a, audio, video, [role="tab"], [role="dialog"]')) return;
            if (e.key === ' ' || e.key === 'k') {
                e.preventDefault();
                if (v.paused) v.play().catch(() => { }); else v.pause();
            } else if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') {
                e.preventDefault();
                const target = v.currentTime + (e.key === 'ArrowLeft' ? -5 : 5);
                v.currentTime = Math.max(0, Math.min(target, v.duration || target));
            }
        };

        if (root) root.addEventListener('play', onPlay, true);
        document.addEventListener('visibilitychange', onHidden);
        document.addEventListener('keydown', onKey);
        state.handlers = { root, onPlay, onHidden, onKey };
    };

    FluentFlow.courseClose = function () {
        FluentFlow.courseUnloadVideo();
        const h = state.handlers;
        if (h) {
            if (h.root) h.root.removeEventListener('play', h.onPlay, true);
            document.removeEventListener('visibilitychange', h.onHidden);
            document.removeEventListener('keydown', h.onKey);
        }
        state.handlers = state.root = state.ref = null;
    };

    // ── Vídeo ──────────────────────────────────────────────────────────────────
    function attach(video) {
        // O mesmo elemento pode servir várias aulas; os avisos só contam enquanto for o actual
        if (video.ffAttached) return;
        video.ffAttached = true;
        const current = () => state.video === video;
        video.addEventListener('timeupdate', () => {
            // Depois de um erro o browser devolve 0: a posição a retomar é a última conhecida
            if (current() && video.readyState > 1) state.lastTime = video.currentTime;
            if (!current() || video.paused || Math.abs(video.currentTime - state.lastReport) < REPORT_EVERY) return;
            state.lastReport = video.currentTime;
            invoke('OnCourseTime', video.currentTime, isFinite(video.duration) ? video.duration : 0);
        });
        video.addEventListener('pause', () => {
            // No fim, quem grava é o 'ended'
            if (current() && !video.ended && video.readyState > 0) invoke('OnCoursePaused', video.currentTime);
        });
        video.addEventListener('ended', () => { if (current()) invoke('OnCourseEnded'); });
        video.addEventListener('error', () => { if (current() && video.getAttribute('src')) invoke('OnCourseError'); });
    }

    /** Carrega o vídeo na posição indicada. play: continuar a tocar (links renovados a meio). */
    FluentFlow.courseLoadVideo = function (videoId, url, startSec, rate, play) {
        const video = document.getElementById(videoId);
        if (!video) return;
        state.video = video;
        attach(video);
        state.lastReport = state.lastTime = startSec;
        video.defaultPlaybackRate = rate || 1;
        video.onloadedmetadata = () => {
            video.onloadedmetadata = null;
            if (startSec > 0) video.currentTime = Math.min(startSec, Math.max((video.duration || startSec) - 1, 0));
            if (play) video.play().catch(() => { });
        };
        video.src = url;
    };

    FluentFlow.courseSetRate = function (rate) {
        if (state.video) state.video.defaultPlaybackRate = state.video.playbackRate = rate;
    };

    FluentFlow.courseSeek = function (sec, play) {
        if (!state.video) return;
        state.video.currentTime = sec;
        if (play) state.video.play().catch(() => { });
    };

    /** @returns {{ time: number, playing: boolean }} time = última posição conhecida, ou -1 sem vídeo */
    FluentFlow.courseGetState = function () {
        const v = state.video;
        return { time: v ? state.lastTime : -1, playing: !!v && !v.paused };
    };

    /** Pára tudo antes de mudar de aula. */
    FluentFlow.courseUnloadVideo = function () {
        const video = state.video;
        state.video = null;
        stopPhrase(false);
        pauseMedia(null);
        if (!video) return;
        // Sem isto o browser continuaria a descarregar o vídeo anterior
        video.onloadedmetadata = null;
        video.removeAttribute('src');
        video.load();
    };
})();
