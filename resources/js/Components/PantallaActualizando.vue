<template>
  <Transition name="fz-actualizando">
    <div v-if="visible" class="fz-actualizando-fondo" role="status" aria-live="polite">
      <div class="fz-actualizando-caja">
        <BuhoFeriaza :tamano="130" />
        <p class="fz-actualizando-texto">Actualizando la página, esperanos un momento</p>
      </div>
    </div>
  </Transition>
</template>

<script setup>
import { onMounted, onUnmounted, ref } from 'vue'
import { router } from '@inertiajs/vue3'
import BuhoFeriaza from './BuhoFeriaza.vue'

const TIEMPO_MINIMO_MS = 450

const visible = ref(false)
let visitasActivas = 0
let mostradoEn = 0
let temporizadorCierre = null
let quitarStart = null
let quitarFinish = null

function esVisitaSilenciosa(visit) {
  return Boolean(visit?.prefetch || (visit?.only?.length === 1 && visit.only[0] === 'avisos'))
}

function alIniciar(evento) {
  if (esVisitaSilenciosa(evento.detail?.visit)) {
    return
  }

  visitasActivas += 1
  clearTimeout(temporizadorCierre)
  temporizadorCierre = null

  if (!visible.value) {
    visible.value = true
    mostradoEn = Date.now()
  }
}

function alTerminar(evento) {
  if (esVisitaSilenciosa(evento.detail?.visit) || visitasActivas === 0) {
    return
  }

  visitasActivas -= 1
  if (visitasActivas > 0) {
    return
  }

  const restante = Math.max(0, TIEMPO_MINIMO_MS - (Date.now() - mostradoEn))
  temporizadorCierre = setTimeout(() => {
    if (visitasActivas === 0) {
      visible.value = false
    }
  }, restante)
}

onMounted(() => {
  quitarStart = router.on('start', alIniciar)
  quitarFinish = router.on('finish', alTerminar)
})

onUnmounted(() => {
  quitarStart?.()
  quitarFinish?.()
  clearTimeout(temporizadorCierre)
})
</script>

<style scoped>
.fz-actualizando-fondo {
  position: fixed;
  inset: 0;
  z-index: 60;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 1.5rem;
  background: color-mix(in srgb, var(--color-polvo) 78%, transparent);
  -webkit-backdrop-filter: blur(5px);
  backdrop-filter: blur(5px);
}

.fz-actualizando-caja {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.9rem;
  text-align: center;
}

.fz-actualizando-texto {
  margin: 0;
  padding: 0.55rem 1.2rem;
  border-radius: 999px;
  background: var(--color-superficie);
  border: 2px solid var(--color-quebracho);
  color: var(--color-quebracho);
  font-family: var(--font-serif);
  font-weight: 800;
  font-size: 1.1rem;
  box-shadow: 0 4px 14px rgba(0, 0, 0, 0.14);
}

.fz-actualizando-enter-active,
.fz-actualizando-leave-active {
  transition: opacity 0.18s ease;
}

.fz-actualizando-enter-from,
.fz-actualizando-leave-to {
  opacity: 0;
}
</style>
