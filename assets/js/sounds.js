// Quiz sound files
const SOUNDS = {
  correct: "/sounds/kbc/correct.mp3",
  wrong: "/sounds/kbc/wrong.mp3",
  bg: "/sounds/kbc/bg.mp3",
  timer: "/sounds/kbc/timer.mp3",
  beforeLevel: "/sounds/kbc/before_level.mp3",
};

// Team quiz sound files
const QUIZ_SOUNDS = {
  countdown: "/sounds/quiz/30s-countdown.mp3",
  correct: "/sounds/quiz/correct.mp3",
  wrong: "/sounds/quiz/wrong.mp3",
  newQuestion: "/sounds/quiz/new-question.mp3",
  roundComplete: "/sounds/quiz/round-complete.mp3",
};

// Audio instances for looping/continuous sounds
let bgAudio = null;
let timerAudio = null;
let beforeLevelAudio = null;

// Team quiz audio instances
let quizCountdownAudio = null;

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
  stopQuizCountdown();
}

// ============================================
// Team Quiz Sounds
// ============================================

export function playQuizCountdown() {
  stopQuizCountdown();
  quizCountdownAudio = createAudio(QUIZ_SOUNDS.countdown, { volume: 0.6 });
  quizCountdownAudio
    .play()
    .catch((e) => console.warn("Could not play countdown sound:", e));
}

export function stopQuizCountdown() {
  if (quizCountdownAudio) {
    quizCountdownAudio.pause();
    quizCountdownAudio.currentTime = 0;
    quizCountdownAudio = null;
  }
}

export function playQuizCorrect() {
  const audio = createAudio(QUIZ_SOUNDS.correct, { volume: 0.7 });
  audio.play().catch((e) => console.warn("Could not play quiz correct sound:", e));
}

export function playQuizWrong() {
  const audio = createAudio(QUIZ_SOUNDS.wrong, { volume: 0.7 });
  audio.play().catch((e) => console.warn("Could not play quiz wrong sound:", e));
}

export function playNewQuestion() {
  const audio = createAudio(QUIZ_SOUNDS.newQuestion, { volume: 0.6 });
  audio.play().catch((e) => console.warn("Could not play new question sound:", e));
}

export function playRoundComplete() {
  const audio = createAudio(QUIZ_SOUNDS.roundComplete, { volume: 0.7 });
  audio.play().catch((e) => console.warn("Could not play round complete sound:", e));
}

