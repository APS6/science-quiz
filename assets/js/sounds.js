// Quiz sound files
const SOUNDS = {
  correct: "/sounds/quiz/correct.mp3",
  wrong: "/sounds/quiz/wrong.mp3",
  bg: "/sounds/quiz/bg.mp3",
  timer: "/sounds/quiz/timer.mp3",
  beforeLevel: "/sounds/quiz/before_level.mp3",
};

// Audio instances for looping/continuous sounds
let bgAudio = null;
let timerAudio = null;
let beforeLevelAudio = null;

function createAudio(src, options = {}) {
  const audio = new Audio(src);
  audio.loop = options.loop || false;
  audio.volume = options.volume !== undefined ? options.volume : 1;
  return audio;
}

export function playCorrectSound() {
  const audio = createAudio(SOUNDS.correct);
  audio.play().catch((e) => console.warn("Could not play correct sound:", e));
}

export function playWrongSound() {
  const audio = createAudio(SOUNDS.wrong);
  audio.play().catch((e) => console.warn("Could not play wrong sound:", e));
}

export function playBgMusic() {
  stopBgMusic(); // Stop any existing bg music
  bgAudio = createAudio(SOUNDS.bg, { loop: true, volume: 0.3 });
  bgAudio.play().catch((e) => console.warn("Could not play bg music:", e));
}

export function stopBgMusic() {
  if (bgAudio) {
    bgAudio.pause();
    bgAudio.currentTime = 0;
    bgAudio = null;
  }
}

export function playTimerSound() {
  stopTimerSound(); // Stop any existing timer sound
  timerAudio = createAudio(SOUNDS.timer, { loop: true, volume: 0.5 });
  timerAudio
    .play()
    .catch((e) => console.warn("Could not play timer sound:", e));
}

export function stopTimerSound() {
  if (timerAudio) {
    timerAudio.pause();
    timerAudio.currentTime = 0;
    timerAudio = null;
  }
}

export function playBeforeLevelSound() {
  stopBeforeLevelSound(); // Stop any existing before level sound
  beforeLevelAudio = createAudio(SOUNDS.beforeLevel, { volume: 0.5 });
  beforeLevelAudio
    .play()
    .catch((e) => console.warn("Could not play before level sound:", e));
}

export function stopBeforeLevelSound() {
  if (beforeLevelAudio) {
    beforeLevelAudio.pause();
    beforeLevelAudio.currentTime = 0;
    beforeLevelAudio = null;
  }
}

export function stopAllSounds() {
  stopBgMusic();
  stopTimerSound();
  stopBeforeLevelSound();
}
