<template>
  <svg
    class="fz-buho"
    :style="{ width: `${tamano}px`, height: `${tamano}px` }"
    viewBox="0 0 120 120"
    aria-hidden="true"
  >
    <path class="fz-buho-ala" style="--signo: 1" d="M30 70 Q18 88 28 104 Q38 96 40 80 Z" />
    <path class="fz-buho-ala" style="--signo: -1" d="M90 70 Q102 88 92 104 Q82 96 80 80 Z" />
    <polygon class="fz-buho-cuerpo" points="28,38 34,10 46,30" />
    <polygon class="fz-buho-cuerpo" points="92,38 86,10 74,30" />
    <ellipse class="fz-buho-cuerpo" cx="60" cy="72" rx="36" ry="40" />
    <g class="fz-buho-ojos">
      <circle class="fz-buho-disco" cx="46" cy="56" r="16" />
      <circle class="fz-buho-disco" cx="74" cy="56" r="16" />
      <circle class="fz-buho-iris" cx="46" cy="56" r="9" />
      <circle class="fz-buho-iris" cx="74" cy="56" r="9" />
      <circle class="fz-buho-pupila" cx="46" cy="56" r="4" />
      <circle class="fz-buho-pupila" cx="74" cy="56" r="4" />
    </g>
    <polygon class="fz-buho-pico" points="56,68 64,68 60,78" />
    <path class="fz-buho-pecho" d="M46 92 Q60 100 74 92 Q60 106 46 92 Z" />
  </svg>
</template>

<script setup>
defineProps({
  tamano: { type: Number, default: 150 },
})
</script>

<style scoped>
.fz-buho {
  transform-origin: center bottom;
  animation: fz-buho-salto 2.4s ease-out infinite;
}

.fz-buho-cuerpo,
.fz-buho-ala {
  fill: #141414;
}

.fz-buho-ala {
  transform-box: fill-box;
  transform-origin: top center;
  animation: fz-buho-aleteo 2.4s ease-out infinite;
}

.fz-buho-disco {
  fill: #2a2a2a;
}

.fz-buho-iris {
  fill: #ffc94a;
}

.fz-buho-pupila {
  fill: #0a0a0a;
}

.fz-buho-pico {
  fill: #d9a21b;
}

.fz-buho-pecho {
  fill: #2a2a2a;
}

.fz-buho-ojos {
  transform-box: fill-box;
  transform-origin: center;
  animation: fz-buho-parpadeo 5s infinite;
}

@keyframes fz-buho-salto {
  0%, 100% { transform: translateY(0) scale(1, 1) rotate(0); }
  8% { transform: translateY(2px) scale(1.08, 0.92) rotate(0); }
  22% { transform: translateY(-48px) scale(0.96, 1.05) rotate(-6deg); }
  34% { transform: translateY(0) scale(1.1, 0.9) rotate(3deg); }
  42% { transform: translateY(0) scale(1, 1) rotate(0); }
  58% { transform: translateX(-10px) rotate(-4deg); }
  70% { transform: translateX(8px) rotate(3deg); }
  82% { transform: translateX(0) rotate(0); }
}

@keyframes fz-buho-aleteo {
  0%, 8%, 42%, 100% { transform: rotate(0); }
  22% { transform: rotate(calc(var(--signo) * 38deg)); }
  30% { transform: rotate(calc(var(--signo) * -10deg)); }
}

@keyframes fz-buho-parpadeo {
  0%, 90%, 100% { transform: scaleY(1); }
  94% { transform: scaleY(0.08); }
}
</style>
