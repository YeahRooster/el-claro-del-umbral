// Motor de Paisaje Sonoro Natural (Web Audio API — 100% autocontenido, cálido y sin sobreestimulación)
(function () {
  class NatureAudioEngine {
    constructor() {
      this.ctx = null;
      this.masterGain = null;
      this.sceneFilter = null;
      this.windGain = null;
      this.streamGain = null;
      this.muted = false;
      this.started = false;
      this.mode = 'day'; // 'day' | 'gate' | 'cabin' | 'night'
      this.timers = [];
    }

    init() {
      if (this.started) {
        if (this.ctx && this.ctx.state === 'suspended') {
          this.ctx.resume().catch(() => {});
        }
        return;
      }

      const AudioCtx = window.AudioContext || window.webkitAudioContext;
      if (!AudioCtx) return;

      this.ctx = new AudioCtx();
      this.started = true;

      // Master gain con fade-in suave
      this.masterGain = this.ctx.createGain();
      this.masterGain.gain.setValueAtTime(0.0001, this.ctx.currentTime);
      this.masterGain.gain.exponentialRampToValueAtTime(0.55, this.ctx.currentTime + 1.8);
      this.masterGain.connect(this.ctx.destination);

      // Filtro global de escena (permite amortiguar el sonido al entrar a la cabaña)
      this.sceneFilter = this.ctx.createBiquadFilter();
      this.sceneFilter.type = 'lowpass';
      this.sceneFilter.frequency.setValueAtTime(14000, this.ctx.currentTime);
      this.sceneFilter.connect(this.masterGain);

      this.setupWindBed();
      this.setupStreamBed();
      this.scheduleLoops();
    }

    createNoiseBuffer(seconds = 4) {
      const rate = this.ctx.sampleRate;
      const length = rate * seconds;
      const buffer = this.ctx.createBuffer(1, length, rate);
      const data = buffer.getChannelData(0);
      // Ruido rosa suave (más orgánico que el ruido blanco)
      let b0 = 0, b1 = 0, b2 = 0, b3 = 0, b4 = 0, b5 = 0, b6 = 0;
      for (let i = 0; i < length; i++) {
        const white = Math.random() * 2 - 1;
        b0 = 0.99886 * b0 + white * 0.0555179;
        b1 = 0.99332 * b1 + white * 0.0750759;
        b2 = 0.96900 * b2 + white * 0.1538520;
        b3 = 0.86650 * b3 + white * 0.3104856;
        b4 = 0.55000 * b4 + white * 0.5329522;
        b5 = -0.7616 * b5 - white * 0.0168980;
        data[i] = (b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362) * 0.04;
        b6 = white * 0.115926;
      }
      return buffer;
    }

    setupWindBed() {
      const noise = this.ctx.createBufferSource();
      noise.buffer = this.createNoiseBuffer(5);
      noise.loop = true;

      const filter = this.ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.setValueAtTime(380, this.ctx.currentTime);
      filter.Q.setValueAtTime(0.85, this.ctx.currentTime);

      // LFO lento para simular ráfagas suaves de brisa entre las hojas
      const lfo = this.ctx.createOscillator();
      const lfoGain = this.ctx.createGain();
      lfo.frequency.setValueAtTime(0.11, this.ctx.currentTime);
      lfoGain.gain.setValueAtTime(160, this.ctx.currentTime);
      lfo.connect(lfoGain);
      lfoGain.connect(filter.frequency);
      lfo.start();

      this.windGain = this.ctx.createGain();
      this.windGain.gain.setValueAtTime(0.16, this.ctx.currentTime);

      noise.connect(filter);
      filter.connect(this.windGain);
      this.windGain.connect(this.sceneFilter);
      noise.start();
    }

    setupStreamBed() {
      const noise = this.ctx.createBufferSource();
      noise.buffer = this.createNoiseBuffer(4);
      noise.loop = true;

      const filter = this.ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.setValueAtTime(920, this.ctx.currentTime);
      filter.Q.setValueAtTime(1.4, this.ctx.currentTime);

      const lfo = this.ctx.createOscillator();
      const lfoGain = this.ctx.createGain();
      lfo.frequency.setValueAtTime(0.35, this.ctx.currentTime);
      lfoGain.gain.setValueAtTime(220, this.ctx.currentTime);
      lfo.connect(lfoGain);
      lfoGain.connect(filter.frequency);
      lfo.start();

      this.streamGain = this.ctx.createGain();
      this.streamGain.gain.setValueAtTime(0.0001, this.ctx.currentTime);

      noise.connect(filter);
      filter.connect(this.streamGain);
      this.streamGain.connect(this.sceneFilter);
      noise.start();
    }

    setMode(newMode) {
      this.mode = newMode;
      if (!this.started || !this.ctx) return;

      const now = this.ctx.currentTime;
      // Filtro interior de cabaña vs exterior abierto
      const targetCutoff = newMode === 'cabin' ? 620 : newMode === 'night' ? 8500 : 14000;
      this.sceneFilter.frequency.cancelScheduledValues(now);
      this.sceneFilter.frequency.setTargetAtTime(targetCutoff, now, 0.55);

      // Nivel de brisa
      const targetWind = newMode === 'night' ? 0.12 : newMode === 'cabin' ? 0.08 : 0.17;
      this.windGain.gain.setTargetAtTime(targetWind, now, 0.6);

      // Nivel de arroyo (suave junto a la compuerta y en el claro nocturno restaurado)
      const targetStream = newMode === 'night' ? 0.14 : newMode === 'gate' ? 0.09 : 0.0001;
      this.streamGain.gain.setTargetAtTime(targetStream, now, 0.8);
    }

    toggleMute() {
      this.muted = !this.muted;
      if (this.ctx && this.masterGain) {
        const now = this.ctx.currentTime;
        this.masterGain.gain.cancelScheduledValues(now);
        this.masterGain.gain.setTargetAtTime(this.muted ? 0.0001 : 0.55, now, 0.15);
      }
      return this.muted;
    }

    connectPanned(node, panValue) {
      if (typeof this.ctx.createStereoPanner === 'function') {
        const panner = this.ctx.createStereoPanner();
        panner.pan.setValueAtTime(panValue, this.ctx.currentTime);
        node.connect(panner);
        panner.connect(this.sceneFilter);
      } else {
        node.connect(this.sceneFilter);
      }
    }

    // Canto melódico de pajaritos de bosque (solo de día o amortiguado desde la cabaña)
    playBirdCall() {
      if (!this.ctx || this.muted) return;
      if (this.mode === 'night') return;

      const now = this.ctx.currentTime;
      const pan = (Math.random() * 1.4) - 0.7;
      const species = Math.floor(Math.random() * 3);

      if (species === 0) {
        // Dos o tres trinos cortos ascendentes
        const notes = 2 + Math.floor(Math.random() * 2);
        const baseFreq = 2600 + Math.random() * 1100;
        for (let i = 0; i < notes; i++) {
          const t = now + i * (0.14 + Math.random() * 0.06);
          const osc = this.ctx.createOscillator();
          const gain = this.ctx.createGain();
          osc.type = 'sine';
          osc.frequency.setValueAtTime(baseFreq, t);
          osc.frequency.exponentialRampToValueAtTime(baseFreq * (1.22 + Math.random() * 0.14), t + 0.065);
          osc.frequency.exponentialRampToValueAtTime(baseFreq * 0.94, t + 0.11);

          gain.gain.setValueAtTime(0.0001, t);
          gain.gain.linearRampToValueAtTime(0.045, t + 0.018);
          gain.gain.exponentialRampToValueAtTime(0.0001, t + 0.12);

          osc.connect(gain);
          this.connectPanned(gain, pan);
          osc.start(t);
          osc.stop(t + 0.13);
        }
      } else if (species === 1) {
        // Silbido dulce descendente (tipo zorzal/calandria suave)
        const baseFreq = 3200 + Math.random() * 700;
        const osc = this.ctx.createOscillator();
        const gain = this.ctx.createGain();
        osc.type = 'triangle';
        osc.frequency.setValueAtTime(baseFreq, now);
        osc.frequency.exponentialRampToValueAtTime(baseFreq * 0.72, now + 0.24);
        osc.frequency.exponentialRampToValueAtTime(baseFreq * 0.85, now + 0.34);

        gain.gain.setValueAtTime(0.0001, now);
        gain.gain.linearRampToValueAtTime(0.032, now + 0.04);
        gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.36);

        osc.connect(gain);
        this.connectPanned(gain, pan);
        osc.start(now);
        osc.stop(now + 0.38);
      } else {
        // Gorjeo rápido con vibrato suave
        const baseFreq = 3600 + Math.random() * 900;
        const osc = this.ctx.createOscillator();
        const vib = this.ctx.createOscillator();
        const vibGain = this.ctx.createGain();
        const gain = this.ctx.createGain();

        osc.type = 'sine';
        osc.frequency.setValueAtTime(baseFreq, now);
        vib.frequency.setValueAtTime(28, now);
        vibGain.gain.setValueAtTime(180, now);
        vib.connect(vibGain);
        vibGain.connect(osc.frequency);

        gain.gain.setValueAtTime(0.0001, now);
        gain.gain.linearRampToValueAtTime(0.034, now + 0.025);
        gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.26);

        osc.connect(gain);
        this.connectPanned(gain, pan);
        osc.start(now);
        vib.start(now);
        osc.stop(now + 0.28);
        vib.stop(now + 0.28);
      }
    }

    // Grillos nocturnos realistas (ráfagas rítmicas de 3-4 pulsos a ~4.4 kHz)
    playCricketBurst() {
      if (!this.ctx || this.muted) return;
      if (this.mode !== 'night') return;

      const now = this.ctx.currentTime;
      const pan = (Math.random() * 1.5) - 0.75;
      const carrierFreq = 4150 + Math.random() * 650;
      const pulses = 3 + Math.floor(Math.random() * 2);

      for (let i = 0; i < pulses; i++) {
        const t = now + i * 0.062;
        const osc = this.ctx.createOscillator();
        const gain = this.ctx.createGain();

        osc.type = 'sine';
        osc.frequency.setValueAtTime(carrierFreq, t);

        gain.gain.setValueAtTime(0.0001, t);
        gain.gain.linearRampToValueAtTime(0.024, t + 0.008);
        gain.gain.exponentialRampToValueAtTime(0.0001, t + 0.044);

        osc.connect(gain);
        this.connectPanned(gain, pan);
        osc.start(t);
        osc.stop(t + 0.048);
      }
    }

    // Ulular lejano y muy suave de búho en la noche
    playDistantNightOwl() {
      if (!this.ctx || this.muted) return;
      if (this.mode !== 'night') return;

      const now = this.ctx.currentTime;
      const pan = Math.random() > 0.5 ? 0.55 : -0.55;
      const pattern = [
        { offset: 0, dur: 0.34, freq: 390 },
        { offset: 0.55, dur: 0.22, freq: 360 },
        { offset: 0.88, dur: 0.48, freq: 340 }
      ];

      pattern.forEach((n) => {
        const t = now + n.offset;
        const osc = this.ctx.createOscillator();
        const gain = this.ctx.createGain();
        osc.type = 'sine';
        osc.frequency.setValueAtTime(n.freq, t);
        osc.frequency.exponentialRampToValueAtTime(n.freq * 0.91, t + n.dur);

        gain.gain.setValueAtTime(0.0001, t);
        gain.gain.linearRampToValueAtTime(0.026, t + 0.07);
        gain.gain.exponentialRampToValueAtTime(0.0001, t + n.dur);

        osc.connect(gain);
        this.connectPanned(gain, pan);
        osc.start(t);
        osc.stop(t + n.dur + 0.02);
      });
    }

    // Efectos suaves para interacciones del juego
    playSfx(type) {
      if (!this.ctx || this.muted) return;
      const now = this.ctx.currentTime;

      if (type === 'chime' || type === 'orb') {
        const notes = type === 'orb' ? [523.25, 659.25, 783.99, 1046.5] : [587.33, 880];
        notes.forEach((freq, i) => {
          const t = now + i * 0.075;
          const osc = this.ctx.createOscillator();
          const gain = this.ctx.createGain();
          osc.type = 'sine';
          osc.frequency.setValueAtTime(freq, t);
          gain.gain.setValueAtTime(0.0001, t);
          gain.gain.linearRampToValueAtTime(0.055, t + 0.015);
          gain.gain.exponentialRampToValueAtTime(0.0001, t + 0.45);
          osc.connect(gain);
          gain.connect(this.masterGain);
          osc.start(t);
          osc.stop(t + 0.48);
        });
      } else if (type === 'click') {
        const osc = this.ctx.createOscillator();
        const gain = this.ctx.createGain();
        osc.type = 'triangle';
        osc.frequency.setValueAtTime(320, now);
        osc.frequency.exponentialRampToValueAtTime(160, now + 0.05);
        gain.gain.setValueAtTime(0.05, now);
        gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.06);
        osc.connect(gain);
        gain.connect(this.masterGain);
        osc.start(now);
        osc.stop(now + 0.07);
      } else if (type === 'paper') {
        const src = this.ctx.createBufferSource();
        src.buffer = this.createNoiseBuffer(0.35);
        const filter = this.ctx.createBiquadFilter();
        filter.type = 'bandpass';
        filter.frequency.setValueAtTime(1500, now);
        const gain = this.ctx.createGain();
        gain.gain.setValueAtTime(0.0001, now);
        gain.gain.linearRampToValueAtTime(0.09, now + 0.04);
        gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.25);
        src.connect(filter);
        filter.connect(gain);
        gain.connect(this.masterGain);
        src.start(now);
        src.stop(now + 0.28);
      }
    }

    scheduleLoops() {
      // Loop de pájaros diurnos (intervalos naturales de 2.2 a 5.5 s)
      const birdLoop = () => {
        if (this.mode !== 'night') {
          this.playBirdCall();
        }
        const nextMs = 2200 + Math.random() * 3400;
        this.timers.push(setTimeout(birdLoop, nextMs));
      };
      this.timers.push(setTimeout(birdLoop, 1200));

      // Dos coros de grillos nocturnos desfasados para sensación orgánica
      const cricketLoopA = () => {
        if (this.mode === 'night') {
          this.playCricketBurst();
        }
        const nextMs = 750 + Math.random() * 550;
        this.timers.push(setTimeout(cricketLoopA, nextMs));
      };
      const cricketLoopB = () => {
        if (this.mode === 'night') {
          this.playCricketBurst();
        }
        const nextMs = 1100 + Math.random() * 900;
        this.timers.push(setTimeout(cricketLoopB, nextMs));
      };
      this.timers.push(setTimeout(cricketLoopA, 900));
      this.timers.push(setTimeout(cricketLoopB, 1450));

      // Búho lejano ocasional en la noche (cada 16-26 s)
      const owlLoop = () => {
        if (this.mode === 'night') {
          this.playDistantNightOwl();
        }
        const nextMs = 16000 + Math.random() * 10000;
        this.timers.push(setTimeout(owlLoop, nextMs));
      };
      this.timers.push(setTimeout(owlLoop, 9000));
    }
  }

  window.NatureAudio = new NatureAudioEngine();
})();
