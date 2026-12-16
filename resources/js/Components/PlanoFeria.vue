<template>
  <div>
    <div class="mb-2 flex gap-2" role="group" aria-label="Vista del lugar">
      <button type="button" class="fz-boton-chico" :aria-pressed="vista === 'plano'" @click="vista = 'plano'">Plano</button>
      <button type="button" class="fz-boton-chico" :aria-pressed="vista === 'satelite'" @click="vista = 'satelite'">Satélite</button>
    </div>
    <div class="fz-plano" :class="{ 'fz-plano-ajustado': ajustado }">
    <div class="fz-plano-relativo" @keydown.escape="menuFiguraAbierto = false">
    <div v-if="esEditor" class="fz-plano-barra" role="toolbar" aria-label="Herramientas del plano">
      <button type="button" title="Seleccionar área" :aria-pressed="modo === 'editar'" @click="emit('cambiar-modo', 'editar')">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14l6 2-2 6-4-8z"/></svg>
      </button>
      <button type="button" title="Añadir mesa" :aria-pressed="modo === 'agregar'" @click="emit('cambiar-modo', 'agregar')">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><rect x="3" y="8" width="18" height="10" rx="1"/><path d="M12 8V4M8 12h8"/></svg>
      </button>
      <button type="button" title="Rectángulo" :aria-pressed="modo === 'dibujar'" @click="emit('cambiar-modo', 'dibujar')">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><rect x="4" y="6" width="16" height="12" rx="1"/></svg>
      </button>
      <button type="button" title="Óvalo ancho" :aria-pressed="modo === 'dibujar-ovalo'" @click="emit('cambiar-modo', 'dibujar-ovalo')">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><ellipse cx="12" cy="12" rx="9" ry="5"/></svg>
      </button>
      <button type="button" title="Triángulo" :aria-pressed="modo === 'dibujar-triangulo'" @click="emit('cambiar-modo', 'dibujar-triangulo')">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M12 4l9 16H3z"/></svg>
      </button>
      <button type="button" title="Lápiz: dibujar área" :aria-pressed="modo === 'dibujar-lapiz' || modo === 'dibujar-dedo'" @click="emit('cambiar-modo', 'dibujar-lapiz')">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M4 20l4.5-1L19 8.5 15.5 5 5 15.5 4 20z"/><path d="M13 7.5 16.5 11"/></svg>
      </button>
      <button type="button" title="Girar o inclinar área" :aria-pressed="modo === 'girar'" :disabled="!seccionActiva && !borrador" @click="emit('cambiar-modo', 'girar')">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M20 12a8 8 0 1 1-2.2-5.5"/><path d="M20 4v6h-6"/></svg>
      </button>
    </div>
    <svg
      ref="svg"
      :viewBox="`0 0 ${lugar.ancho} ${lugar.alto}`"
      class="fz-plano-svg"
      :class="`fz-plano-${modo}`"
      role="group"
      :aria-label="`Plano de ${lugar.nombre}`"
      @pointerdown="alPresionarFondo"
      @pointermove="alMover"
      @pointerup="alSoltar"
      @pointerleave="cancelarArrastre"
      @click="alTocarFondo"
    >
      <defs>
        <!-- Zonas no disponibles: negro con rayas grises -->
        <pattern :id="idRayas" width="12" height="12" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">
          <rect width="12" height="12" fill="#151515" />
          <rect width="4" height="12" fill="#7d7d7d" />
        </pattern>
      </defs>

      <!-- Foto del plano o la vista satélite; las secciones y mesas van encima en las dos vistas -->
      <image
        v-if="vista === 'satelite'"
        :href="fotoSatelital"
        x="0"
        y="0"
        :width="lugar.ancho"
        :height="lugar.alto"
        preserveAspectRatio="xMidYMid meet"
      />
      <component v-else :is="base" />

      <!-- Secciones -->
      <g v-for="s in lugar.secciones" :key="`s${s.id}`" class="fz-plano-seccion" @pointerdown.stop="alPresionarSeccion(s, $event)" @click.stop="alTocarSeccion(s, $event)">
        <path
          v-if="puntosDe(s)"
          :d="dPoligono(puntosDe(s))"
          :fill="s.disponible ? colorSeccion(s) : `url(#${idRayas})`"
          :fill-opacity="s.disponible ? 0.2 : 0.94"
          :stroke="s.id === seccionActiva ? '#d9a21b' : (s.disponible ? colorSeccion(s) : '#151515')"
          :stroke-width="s.id === seccionActiva ? 4 : 2"
          :stroke-dasharray="s.id === seccionActiva ? '8 5' : null"
        >
          <title>{{ s.nombre }}{{ s.disponible ? ` · ${nombreCategoria(s)}` : ' · no disponible' }}</title>
        </path>
        <rect
          v-else
          :x="rectDe(s).x" :y="rectDe(s).y" :width="rectDe(s).ancho" :height="rectDe(s).alto" rx="4"
          :fill="s.disponible ? colorSeccion(s) : `url(#${idRayas})`"
          :fill-opacity="s.disponible ? 0.2 : 0.94"
          :stroke="s.id === seccionActiva ? '#d9a21b' : (s.disponible ? colorSeccion(s) : '#151515')"
          :stroke-width="s.id === seccionActiva ? 4 : 2"
          :stroke-dasharray="s.id === seccionActiva ? '8 5' : null"
        >
          <title>{{ s.nombre }}{{ s.disponible ? ` · ${nombreCategoria(s)}` : ' · no disponible' }}</title>
        </rect>
        <text
          v-if="!s.disponible"
          :x="rectDe(s).x + rectDe(s).ancho / 2" :y="rectDe(s).y + rectDe(s).alto / 2"
          class="fz-plano-etiqueta-bloqueada" text-anchor="middle" dominant-baseline="middle"
        >{{ s.nombre }}</text>
        <text
          v-else-if="mesasDe(s).length === 0"
          :x="rectDe(s).x + rectDe(s).ancho / 2" :y="rectDe(s).y + rectDe(s).alto / 2"
          class="fz-plano-etiqueta" text-anchor="middle" dominant-baseline="middle"
        >{{ s.nombre }}</text>
      </g>

      <!-- Mesas -->
      <g
        v-for="p in mesasVisibles"
        :key="`p${p.id}`"
        class="fz-plano-mesa"
        :class="{ 'fz-plano-mesa-activa': esClickeable(p) }"
        :transform="`translate(${pos(p).x} ${pos(p).y})`"
        :opacity="atenuada(p) ? 0.3 : 1"
        :role="esClickeable(p) ? 'button' : null"
        :tabindex="esClickeable(p) ? 0 : null"
        :aria-label="etiquetaMesa(p)"
        :aria-pressed="modo === 'elegir' ? seleccionado === p.id : null"
        @pointerdown.stop="alPresionarMesa(p, $event)"
        @click.stop="alTocarMesa(p)"
        @keydown.enter.prevent="alTocarMesa(p, true)"
        @keydown.space.prevent="alTocarMesa(p, true)"
      >
        <rect
          :x="-MESA_W / 2" :y="-MESA_H / 2" :width="MESA_W" :height="MESA_H" rx="3"
          :fill="estilo(p).fill" :stroke="estilo(p).stroke" :stroke-width="estilo(p).ancho"
        />
        <text y="0.5" text-anchor="middle" dominant-baseline="middle" :fill="estilo(p).texto" class="fz-plano-numero">{{ p.numero }}</text>
        <title>{{ etiquetaMesa(p) }}</title>
      </g>

      <!-- Figura que se está dibujando -->
      <path
        v-if="poligonoDibujoActivo"
        :d="dPoligono(poligonoDibujoActivo)"
        fill="#d9a21b" fill-opacity="0.18" stroke="#d9a21b" stroke-width="3" stroke-dasharray="8 5"
        pointer-events="none"
      />
      <rect
        v-else-if="rectDibujoActivo"
        :x="rectDibujoActivo.x" :y="rectDibujoActivo.y" :width="rectDibujoActivo.ancho" :height="rectDibujoActivo.alto"
        fill="#d9a21b" fill-opacity="0.18" stroke="#d9a21b" stroke-width="3" stroke-dasharray="8 5"
        pointer-events="none"
      />

      <!-- Figura recién aparecida (pendiente de guardar): se puede clickear, mover y rotar -->
      <g
        v-if="esEditor && borrador && !dibujo"
        class="fz-plano-borrador"
        :class="`fz-plano-borrador-${accionBorradorActual}`"
        @pointerdown.stop="alPresionarBorrador($event)"
        @click.stop="alTocarBorrador"
      >
        <path
          v-if="puntosBorrador"
          :d="dPoligono(puntosBorrador)"
          fill="#d9a21b" fill-opacity="0.22" stroke="#d9a21b" stroke-width="3" stroke-dasharray="8 5"
        />
        <rect
          v-else-if="rectBorrador"
          :x="rectBorrador.x" :y="rectBorrador.y" :width="rectBorrador.ancho" :height="rectBorrador.alto" rx="4"
          fill="#d9a21b" fill-opacity="0.22" stroke="#d9a21b" stroke-width="3" stroke-dasharray="8 5"
        />
      </g>

      <!-- Mangos para mover, redimensionar y girar la figura o sección elegida -->
      <g v-if="esEditor && figuraConMangos" pointer-events="all">
        <line
          :x1="mangoRotar.cx" :y1="mangoRotar.cy" :x2="mangoRotar.x" :y2="mangoRotar.y"
          stroke="#d9a21b" stroke-width="2"
        />
        <circle
          :cx="mangoRotar.x" :cy="mangoRotar.y" r="9"
          :fill="figuraConMangos.modo === 'rotar' ? '#d9a21b' : '#fff'"
          :stroke="figuraConMangos.modo === 'rotar' ? '#1e2316' : '#d9a21b'"
          stroke-width="2"
          style="cursor: grab"
          @pointerdown.stop="alPresionarMango(figuraConMangos, 'rotar', $event)"
        />
        <template v-if="figuraConMangos.modo === 'mover'">
          <rect
            v-for="m in mangosDe(figuraConMangos.rect)"
            :key="m.tipo"
            :x="m.x - 6" :y="m.y - 6" width="12" height="12"
            fill="#fff" stroke="#d9a21b" stroke-width="2"
            :style="{ cursor: m.cursor }"
            @pointerdown.stop="alPresionarMango(figuraConMangos, m.tipo, $event)"
          />
        </template>
      </g>
    </svg>
      <!-- Menú rápido al hacer click sobre una figura (recién aparecida o seleccionada) -->
      <div
        v-if="esEditor && menuFiguraAbierto && figuraMenu"
        class="fz-plano-menu-figura"
        :style="estiloMenuFigura"
        role="toolbar"
        aria-label="Opciones de la figura"
        @pointerdown.stop
        @click.stop
      >
        <button
          type="button"
          class="fz-plano-menu-boton"
          :aria-pressed="figuraMenu.modo === 'rotar'"
          @click="activarAccionFigura('rotar')"
        >
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path d="M20 12a8 8 0 1 1-2.2-5.5" /><path d="M20 4v6h-6" />
          </svg>
          <span>Rotar figura</span>
        </button>
        <button
          type="button"
          class="fz-plano-menu-boton"
          :aria-pressed="figuraMenu.modo === 'mover'"
          @click="activarAccionFigura('mover')"
        >
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
            <path d="M5 9l-3 3 3 3M9 5l3-3 3 3M15 19l-3 3-3-3M19 9l3 3-3 3M2 12h20M12 2v20" />
          </svg>
          <span>Mover figura</span>
        </button>
      </div>
      <!-- Cuadro con los datos de la mesa seleccionada, ubicado encima de la mesa -->
      <div
        v-if="puestoSeleccionado && $slots.globo"
        class="fz-plano-globo-posicion"
        :style="estiloGlobo"
      >
        <slot name="globo" :puesto="puestoSeleccionado" />
      </div>
    </div>
    </div>
  </div>
</template>

<script setup>
import { computed, ref, watch } from 'vue'
import PlazaCentralBase from './planos/PlazaCentralBase.vue'
import PulmonVerdeBase from './planos/PulmonVerdeBase.vue'
import VirgenDelValleBase from './planos/VirgenDelValleBase.vue'
import { fotosSatelite } from '../planosFotos.js'

const MESA_W = 26
const MESA_H = 18
const BASES = {
  'plaza-central': PlazaCentralBase,
  'pulmon-verde': PulmonVerdeBase,
  'virgen-del-valle': VirgenDelValleBase,
}

const props = defineProps({
  // { nombre, slug, ancho, alto, secciones: [...], puestos: [...] }
  lugar: { type: Object, required: true },
  categorias: { type: Array, default: () => [] },
  // ver | elegir (feriante) | editar | agregar | dibujar (coordinador)
  modo: { type: String, default: 'ver' },
  // Ids de las mesas ocupadas en el día que se está viendo
  ocupados: { type: Array, default: () => [] },
  // En modo "elegir", solo se pueden tocar las mesas de las secciones de esta categoría
  categoriaPermitida: { type: Number, default: null },
  seleccionado: { type: Number, default: null },
  seccionActiva: { type: Number, default: null },
  // Sección recién dibujada que todavía no se guardó
  borrador: { type: Object, default: null },
  // Texto extra por mesa para el título emergente (ej.: nombre del feriante)
  detalles: { type: Object, default: () => ({}) },
  // Muestra el plano completo sin recortarlo en pantallas angostas
  ajustado: { type: Boolean, default: false },
})

const emit = defineEmits(['elegir-mesa', 'elegir-seccion', 'agregar-mesa', 'mover-mesa', 'actualizar-seccion', 'dibujar-seccion', 'actualizar-borrador', 'deseleccionar', 'cambiar-modo'])

const MODOS_EDITOR = ['editar', 'agregar', 'dibujar', 'dibujar-ovalo', 'dibujar-triangulo', 'dibujar-lapiz', 'dibujar-dedo', 'girar']
const esEditor = computed(() => MODOS_EDITOR.includes(props.modo))

// Cada plano en la página necesita su propio id de patrón
const idRayas = `fz-rayas-${Math.random().toString(36).slice(2, 8)}`
const svg = ref(null)
// Vista activa: el plano de mesas o el mapa satelital del lugar
const vista = ref('plano')

const base = computed(() => BASES[props.lugar.slug] ?? null)
const fotoSatelital = computed(() => fotosSatelite[props.lugar.slug] ?? fotosSatelite['plaza-central'])

// Mesa seleccionada, para ubicar sobre ella el cuadro con sus datos
const puestoSeleccionado = computed(() =>
  props.lugar.puestos.find(p => p.id === props.seleccionado && p.x !== null && p.y !== null) ?? null
)

// El cuadro va encima de la mesa (o debajo si está arriba de todo) y se corre si está cerca del borde
const estiloGlobo = computed(() => {
  const p = puestoSeleccionado.value
  if (!p) return {}
  const izquierda = (p.x / props.lugar.ancho) * 100
  const arriba = (p.y / props.lugar.alto) * 100
  const encimaDeLaMesa = p.y / props.lugar.alto > 0.3
  const corrimiento = izquierda < 20 ? '0%' : izquierda > 80 ? '-100%' : '-50%'
  const vertical = encimaDeLaMesa ? 'calc(-100% - 12px)' : '12px'
  return {
    left: `${izquierda}%`,
    top: `${arriba}%`,
    transform: `translate(${corrimiento}, ${vertical})`,
  }
})
const ocupadosSet = computed(() => new Set(props.ocupados))
const seccionesPorId = computed(() => Object.fromEntries(props.lugar.secciones.map(s => [s.id, s])))
const categoriasPorId = computed(() => Object.fromEntries(props.categorias.map(c => [c.id, c])))

// Mesas sin posición (no deberían quedar) no se dibujan
const mesasVisibles = computed(() => props.lugar.puestos.filter(p => p.x !== null && p.y !== null))

function mesasDe(seccion) {
  return mesasVisibles.value.filter(p => p.seccion_id === seccion.id)
}

function colorSeccion(s) {
  return categoriasPorId.value[s.categoria_id]?.color ?? '#8a8a7a'
}

function nombreCategoria(s) {
  return categoriasPorId.value[s.categoria_id]?.nombre ?? 'sin categoría'
}

// ---------- Estado de cada mesa ----------

function bloqueada(p) {
  const s = seccionesPorId.value[p.seccion_id]
  return !p.habilitado || !s || !s.disponible
}

function deOtraCategoria(p) {
  return seccionesPorId.value[p.seccion_id]?.categoria_id !== props.categoriaPermitida
}

function elegible(p) {
  return !bloqueada(p) && !ocupadosSet.value.has(p.id) && !deOtraCategoria(p)
}

function atenuada(p) {
  return props.modo === 'elegir' && !bloqueada(p) && deOtraCategoria(p)
}

function esClickeable(p) {
  if (props.modo === 'elegir') return elegible(p)
  return props.modo === 'editar' || props.modo === 'ver' || props.modo === 'girar'
}

// Texto oscuro sobre colores claros y blanco sobre los oscuros
function colorTexto(hex) {
  const n = parseInt(hex.slice(1), 16)
  const luz = (0.299 * (n >> 16) + 0.587 * ((n >> 8) & 255) + 0.114 * (n & 255)) / 255
  return luz > 0.6 ? '#1e2316' : '#ffffff'
}

function estilo(p) {
  if (props.seleccionado === p.id) {
    return { fill: '#d9a21b', stroke: '#1e2316', ancho: 2.5, texto: '#1e2316' }
  }
  if (bloqueada(p)) {
    return { fill: `url(#${idRayas})`, stroke: '#151515', ancho: 1.5, texto: '#ffffff' }
  }
  if (ocupadosSet.value.has(p.id)) {
    return { fill: '#a8a49a', stroke: '#6f6b62', ancho: 1.5, texto: '#33302a' }
  }
  const color = colorSeccion(seccionesPorId.value[p.seccion_id])
  return { fill: color, stroke: '#1e2316', ancho: 1, texto: colorTexto(color) }
}

function etiquetaMesa(p) {
  const s = seccionesPorId.value[p.seccion_id]
  let estado = 'libre'
  if (bloqueada(p)) estado = 'no disponible'
  else if (ocupadosSet.value.has(p.id)) estado = 'ocupada'
  else if (props.modo === 'elegir' && deOtraCategoria(p)) estado = 'de otra categoría'
  const extra = props.detalles[p.id] ? ` · ${props.detalles[p.id]}` : ''
  return `Mesa ${p.numero}${s ? `, ${s.nombre}` : ''}, ${estado}${extra}`
}

// ---------- Interacción ----------

// Posición en unidades del plano a partir del puntero
function punto(evento) {
  const ctm = svg.value?.getScreenCTM()
  if (!ctm) {
    return { x: 0, y: 0 }
  }
  const pt = new DOMPoint(evento.clientX, evento.clientY).matrixTransform(ctm.inverse())
  return {
    x: Math.round(Math.min(Math.max(pt.x, 0), props.lugar.ancho)),
    y: Math.round(Math.min(Math.max(pt.y, 0), props.lugar.alto)),
  }
}

// Mesas movidas que esperan la respuesta del servidor, para que no "salten" atrás
const movidas = ref({})
watch(() => props.lugar.puestos, () => { movidas.value = {} })

const arrastre = ref(null) // { id, pointerId, inicio, actual, movio }
const dibujo = ref(null)   // { inicio, actual }
const arrastreSeccion = ref(null) // { id, tipo, pointerId, inicio, original, actual, movio }
const seccionMovida = ref(null)
const arrastreBorrador = ref(null) // { tipo, pointerId, inicio, original, poligono, teniaPuntos, actual, movio }
const borradorMovido = ref(null)
const accionBorrador = ref('mover') // 'mover' | 'rotar'
const menuFiguraAbierto = ref(false)

watch(() => props.lugar.secciones, () => { seccionMovida.value = null })
watch(() => props.borrador, (nuevo, anterior) => {
  borradorMovido.value = null
  if (!nuevo) {
    menuFiguraAbierto.value = false
    accionBorrador.value = 'mover'
  } else if (!anterior) {
    accionBorrador.value = 'mover'
  }
})
watch(() => props.modo, m => {
  if (m === 'girar') {
    accionBorrador.value = 'rotar'
  } else if (m === 'editar') {
    accionBorrador.value = 'mover'
  } else if (m === 'agregar' || m === 'ver' || m === 'elegir') {
    menuFiguraAbierto.value = false
  }
})
watch(() => props.seccionActiva, id => {
  if (!id && !props.borrador) {
    menuFiguraAbierto.value = false
  }
})

function rectDe(s) {
  if (arrastreSeccion.value?.id === s.id) {
    return arrastreSeccion.value.actual
  }
  if (seccionMovida.value?.id === s.id) {
    return seccionMovida.value
  }
  return { x: s.x, y: s.y, ancho: s.ancho, alto: s.alto }
}

function puntosDe(s) {
  if (arrastreSeccion.value?.id === s.id && arrastreSeccion.value.actual.puntos) {
    return arrastreSeccion.value.actual.puntos
  }
  if (!Array.isArray(s.puntos) || s.puntos.length < 3) {
    return null
  }
  const r = rectDe(s)
  if (r.x === s.x && r.y === s.y && r.ancho === s.ancho && r.alto === s.alto) {
    return s.puntos
  }
  const sx = s.ancho ? r.ancho / s.ancho : 1
  const sy = s.alto ? r.alto / s.alto : 1
  return s.puntos.map(p => ({
    x: r.x + (p.x - s.x) * sx,
    y: r.y + (p.y - s.y) * sy,
  }))
}

function poligonoDe(s) {
  const p = puntosDe(s)
  if (p) {
    return p
  }
  const r = rectDe(s)
  return [
    { x: r.x, y: r.y },
    { x: r.x + r.ancho, y: r.y },
    { x: r.x + r.ancho, y: r.y + r.alto },
    { x: r.x, y: r.y + r.alto },
  ]
}

function rotarPunto(p, cx, cy, rad) {
  const dx = p.x - cx
  const dy = p.y - cy
  return {
    x: cx + dx * Math.cos(rad) - dy * Math.sin(rad),
    y: cy + dx * Math.sin(rad) + dy * Math.cos(rad),
  }
}

function ovaloDeRect(r, n = 28) {
  const cx = r.x + r.ancho / 2
  const cy = r.y + r.alto / 2
  const rx = r.ancho / 2
  const ry = r.alto / 2
  const pts = []
  for (let i = 0; i < n; i++) {
    const a = (i / n) * Math.PI * 2
    pts.push({ x: Math.round(cx + rx * Math.cos(a)), y: Math.round(cy + ry * Math.sin(a)) })
  }
  return pts
}

function trianguloDeRect(r) {
  return [
    { x: Math.round(r.x + r.ancho / 2), y: r.y },
    { x: r.x + r.ancho, y: r.y + r.alto },
    { x: r.x, y: r.y + r.alto },
  ]
}

function dPoligono(puntos) {
  return puntos.map((p, i) => `${i === 0 ? 'M' : 'L'}${p.x} ${p.y}`).join(' ') + ' Z'
}

function cajaDePuntos(puntos) {
  const xs = puntos.map(p => p.x)
  const ys = puntos.map(p => p.y)
  const x = Math.min(...xs)
  const y = Math.min(...ys)
  return { x, y, ancho: Math.max(...xs) - x, alto: Math.max(...ys) - y }
}

const seccionConMangos = computed(() => {
  if ((props.modo !== 'editar' && props.modo !== 'girar') || !props.seccionActiva) {
    return null
  }
  return props.lugar.secciones.find(s => s.id === props.seccionActiva) ?? null
})

const accionBorradorActual = computed(() => {
  if (props.modo === 'girar') return 'rotar'
  return accionBorrador.value
})

const borradorActivo = computed(() => {
  if (arrastreBorrador.value) return arrastreBorrador.value.actual
  if (borradorMovido.value) return borradorMovido.value
  return props.borrador
})

const rectBorrador = computed(() => {
  const b = borradorActivo.value
  if (!b) return null
  return { x: b.x, y: b.y, ancho: b.ancho, alto: b.alto }
})

const puntosBorrador = computed(() => {
  const b = borradorActivo.value
  return b?.puntos?.length >= 3 ? b.puntos : null
})

const figuraConMangos = computed(() => {
  if (props.borrador && !dibujo.value && rectBorrador.value) {
    return { tipo: 'borrador', rect: rectBorrador.value, modo: accionBorradorActual.value }
  }
  if (seccionConMangos.value) {
    return {
      tipo: 'seccion',
      seccion: seccionConMangos.value,
      rect: rectDe(seccionConMangos.value),
      modo: props.modo === 'girar' ? 'rotar' : 'mover',
    }
  }
  return null
})

const figuraMenu = computed(() => figuraConMangos.value)

const estiloMenuFigura = computed(() => {
  const fig = figuraMenu.value
  if (!fig) return {}
  const r = fig.rect
  const izquierda = ((r.x + r.ancho / 2) / props.lugar.ancho) * 100
  const corrimiento = izquierda < 18 ? '0%' : izquierda > 82 ? '-100%' : '-50%'
  const topPct = r.y / props.lugar.alto
  const bottomPct = (r.y + r.alto) / props.lugar.alto

  if (topPct >= 0.25) {
    return {
      left: `${izquierda}%`,
      top: `${topPct * 100}%`,
      transform: `translate(${corrimiento}, calc(-100% - 10px))`,
    }
  }
  if (bottomPct <= 0.82) {
    return {
      left: `${izquierda}%`,
      top: `${bottomPct * 100}%`,
      transform: `translate(${corrimiento}, 10px)`,
    }
  }
  return {
    left: `${izquierda}%`,
    top: `${((r.y + r.alto / 2) / props.lugar.alto) * 100}%`,
    transform: `translate(${corrimiento}, -50%)`,
  }
})

const mangoRotar = computed(() => {
  const fig = figuraConMangos.value
  if (!fig) {
    return { cx: 0, cy: 0, x: 0, y: 0 }
  }
  const r = fig.rect
  const cx = r.x + r.ancho / 2
  const cy = r.y + r.alto / 2
  return { cx, cy, x: cx, y: r.y - 28 }
})

function mangosDe(r) {
  const x2 = r.x + r.ancho
  const y2 = r.y + r.alto
  const mx = r.x + r.ancho / 2
  const my = r.y + r.alto / 2
  return [
    { tipo: 'nw', x: r.x, y: r.y, cursor: 'nwse-resize' },
    { tipo: 'n', x: mx, y: r.y, cursor: 'ns-resize' },
    { tipo: 'ne', x: x2, y: r.y, cursor: 'nesw-resize' },
    { tipo: 'e', x: x2, y: my, cursor: 'ew-resize' },
    { tipo: 'se', x: x2, y: y2, cursor: 'nwse-resize' },
    { tipo: 's', x: mx, y: y2, cursor: 'ns-resize' },
    { tipo: 'sw', x: r.x, y: y2, cursor: 'nesw-resize' },
    { tipo: 'w', x: r.x, y: my, cursor: 'ew-resize' },
  ]
}

function aplicarRect(tipo, original, dx, dy) {
  let { x, y, ancho, alto } = original
  if (tipo === 'mover') {
    x += dx
    y += dy
  } else {
    if (tipo.includes('w')) {
      x += dx
      ancho -= dx
    }
    if (tipo.includes('e')) {
      ancho += dx
    }
    if (tipo.includes('n')) {
      y += dy
      alto -= dy
    }
    if (tipo.includes('s')) {
      alto += dy
    }
  }
  if (ancho < 20) {
    if (tipo.includes('w')) {
      x -= 20 - ancho
    }
    ancho = 20
  }
  if (alto < 20) {
    if (tipo.includes('n')) {
      y -= 20 - alto
    }
    alto = 20
  }
  x = Math.min(Math.max(0, x), props.lugar.ancho - ancho)
  y = Math.min(Math.max(0, y), props.lugar.alto - alto)
  return { x: Math.round(x), y: Math.round(y), ancho: Math.round(ancho), alto: Math.round(alto) }
}

function pos(p) {
  if (arrastre.value?.id === p.id) return arrastre.value.actual
  if (movidas.value[p.id]) return movidas.value[p.id]
  const a = arrastreSeccion.value
  if (a?.id === p.seccion_id && a.tipo === 'rotar' && a.mesasRotadas) {
    const m = a.mesasRotadas.find(mesa => mesa.id === p.id)
    if (m) {
      return { x: m.x, y: m.y }
    }
  }
  if (a?.id === p.seccion_id && a.tipo === 'mover') {
    return { x: p.x + (a.actual.x - a.original.x), y: p.y + (a.actual.y - a.original.y) }
  }
  if (seccionMovida.value?.id === p.seccion_id) {
    const s = props.lugar.secciones.find(sec => sec.id === p.seccion_id)
    if (s) {
      return { x: p.x + (seccionMovida.value.x - s.x), y: p.y + (seccionMovida.value.y - s.y) }
    }
  }
  return { x: p.x, y: p.y }
}

const rectDibujoActivo = computed(() => {
  if (['rect', 'ovalo', 'triangulo'].includes(dibujo.value?.tipo)) {
    const { inicio: a, actual: b } = dibujo.value
    return { x: Math.min(a.x, b.x), y: Math.min(a.y, b.y), ancho: Math.abs(a.x - b.x), alto: Math.abs(a.y - b.y) }
  }
  return null
})

const poligonoDibujoActivo = computed(() => {
  if (dibujo.value?.tipo === 'dedo' && dibujo.value.puntos.length >= 2) {
    return dibujo.value.puntos
  }
  if (dibujo.value?.tipo === 'ovalo' && rectDibujoActivo.value) {
    return ovaloDeRect(rectDibujoActivo.value)
  }
  if (dibujo.value?.tipo === 'triangulo' && rectDibujoActivo.value) {
    return trianguloDeRect(rectDibujoActivo.value)
  }
  return null
})

function activarAccionFigura(accion) {
  menuFiguraAbierto.value = false
  if (props.borrador) {
    accionBorrador.value = accion
  }
  emit('cambiar-modo', accion === 'rotar' ? 'girar' : 'editar')
}

function capturarPuntero(pointerId) {
  try {
    svg.value?.setPointerCapture(pointerId)
  } catch {
    // Algunos navegadores ignoran la captura si el puntero ya se soltó
  }
}

function marcarIgnorarClick() {
  ignorarClick = true
  setTimeout(() => {
    ignorarClick = false
  }, 0)
}

function limitarPoligonoAlPlano(puntos, extraPuntos = null) {
  const caja = cajaDePuntos(puntos)
  let dx = 0
  let dy = 0
  if (caja.x < 0) dx = -caja.x
  else if (caja.x + caja.ancho > props.lugar.ancho) dx = props.lugar.ancho - (caja.x + caja.ancho)
  if (caja.y < 0) dy = -caja.y
  else if (caja.y + caja.alto > props.lugar.alto) dy = props.lugar.alto - (caja.y + caja.alto)

  const ajustados = puntos.map(p => ({
    x: Math.round(Math.min(Math.max(p.x + dx, 0), props.lugar.ancho)),
    y: Math.round(Math.min(Math.max(p.y + dy, 0), props.lugar.alto)),
  }))

  const extra = extraPuntos
    ? extraPuntos.map(p => ({
        ...p,
        x: Math.round(Math.min(Math.max(p.x + dx, 0), props.lugar.ancho)),
        y: Math.round(Math.min(Math.max(p.y + dy, 0), props.lugar.alto)),
      }))
    : null

  return { ...cajaDePuntos(ajustados), puntos: ajustados, extra }
}

function alPresionarMesa(p, evento) {
  if (props.modo !== 'editar') return
  arrastre.value = { id: p.id, pointerId: evento.pointerId, inicio: punto(evento), actual: { x: p.x, y: p.y }, desde: { x: p.x, y: p.y }, movio: false }
}

function empezarArrastreSeccion(s, tipo, evento) {
  const original = { ...rectDe(s) }
  arrastreSeccion.value = {
    id: s.id,
    tipo,
    pointerId: evento.pointerId,
    inicio: punto(evento),
    original,
    actual: { ...original },
    poligono: poligonoDe(s),
    mesas: props.lugar.puestos.filter(p => p.seccion_id === s.id).map(p => ({ id: p.id, x: p.x, y: p.y })),
    movio: false,
  }
}

function empezarArrastreBorrador(tipo, evento) {
  const b = borradorActivo.value
  if (!b) return
  const original = { x: b.x, y: b.y, ancho: b.ancho, alto: b.alto }
  const teniaPuntos = Array.isArray(b.puntos) && b.puntos.length >= 3
  const poligono = teniaPuntos
    ? b.puntos.map(p => ({ ...p }))
    : [
        { x: original.x, y: original.y },
        { x: original.x + original.ancho, y: original.y },
        { x: original.x + original.ancho, y: original.y + original.alto },
        { x: original.x, y: original.y + original.alto },
      ]
  arrastreBorrador.value = {
    tipo,
    pointerId: evento.pointerId,
    inicio: punto(evento),
    original,
    actual: teniaPuntos ? { ...original, puntos: poligono } : { ...original },
    poligono,
    teniaPuntos,
    movio: false,
  }
}

function alPresionarBorrador(evento) {
  if (!esEditor.value) return
  empezarArrastreBorrador(accionBorradorActual.value, evento)
}

function alPresionarSeccion(s, evento) {
  if (props.modo === 'girar') {
    empezarArrastreSeccion(s, 'rotar', evento)
    return
  }
  if (props.modo !== 'editar') return
  empezarArrastreSeccion(s, 'mover', evento)
}

function alPresionarMango(fig, tipo, evento) {
  if (fig.tipo === 'borrador') {
    empezarArrastreBorrador(tipo, evento)
    return
  }
  empezarArrastreSeccion(fig.seccion, tipo, evento)
}

function alPresionarFondo(evento) {
  menuFiguraAbierto.value = false
  const modosFigura = {
    dibujar: 'rect',
    'dibujar-ovalo': 'ovalo',
    'dibujar-triangulo': 'triangulo',
    'dibujar-lapiz': 'dedo',
    'dibujar-dedo': 'dedo',
  }
  const tipo = modosFigura[props.modo]
  if (!tipo) return
  capturarPuntero(evento.pointerId)
  const inicio = punto(evento)
  dibujo.value = tipo === 'dedo'
    ? { tipo: 'dedo', puntos: [inicio] }
    : { tipo, inicio, actual: inicio }
}

function alMover(evento) {
  if (arrastre.value) {
    const actual = punto(evento)
    const a = arrastre.value
    const dx = actual.x - a.inicio.x
    const dy = actual.y - a.inicio.y
    if (!a.movio && Math.abs(dx) + Math.abs(dy) > 3) {
      a.movio = true
      menuFiguraAbierto.value = false
      capturarPuntero(a.pointerId)
    }
    a.actual = { x: a.desde.x + dx, y: a.desde.y + dy }
  } else if (arrastreBorrador.value) {
    const actual = punto(evento)
    const a = arrastreBorrador.value
    const dx = actual.x - a.inicio.x
    const dy = actual.y - a.inicio.y
    if (!a.movio && Math.abs(dx) + Math.abs(dy) > 3) {
      a.movio = true
      menuFiguraAbierto.value = false
      capturarPuntero(a.pointerId)
    }
    if (a.tipo === 'rotar') {
      const cx = a.original.x + a.original.ancho / 2
      const cy = a.original.y + a.original.alto / 2
      const rad = Math.atan2(actual.y - cy, actual.x - cx) - Math.atan2(a.inicio.y - cy, a.inicio.x - cx)
      const rotados = a.poligono.map(p => rotarPunto(p, cx, cy, rad))
      const { x, y, ancho, alto, puntos } = limitarPoligonoAlPlano(rotados)
      a.actual = { x, y, ancho, alto, puntos }
    } else {
      const rect = aplicarRect(a.tipo, a.original, dx, dy)
      if (a.teniaPuntos) {
        const sx = a.original.ancho ? rect.ancho / a.original.ancho : 1
        const sy = a.original.alto ? rect.alto / a.original.alto : 1
        const puntos = a.poligono.map(p => ({
          x: Math.round(rect.x + (p.x - a.original.x) * sx),
          y: Math.round(rect.y + (p.y - a.original.y) * sy),
        }))
        a.actual = { ...rect, puntos }
      } else {
        a.actual = rect
      }
    }
  } else if (arrastreSeccion.value) {
    const actual = punto(evento)
    const a = arrastreSeccion.value
    const dx = actual.x - a.inicio.x
    const dy = actual.y - a.inicio.y
    if (!a.movio && Math.abs(dx) + Math.abs(dy) > 3) {
      a.movio = true
      menuFiguraAbierto.value = false
      capturarPuntero(a.pointerId)
    }
    if (a.tipo === 'rotar') {
      const cx = a.original.x + a.original.ancho / 2
      const cy = a.original.y + a.original.alto / 2
      const rad = Math.atan2(actual.y - cy, actual.x - cx) - Math.atan2(a.inicio.y - cy, a.inicio.x - cx)
      const rotados = a.poligono.map(p => rotarPunto(p, cx, cy, rad))
      const mesasRot = a.mesas.map(m => ({ id: m.id, ...rotarPunto(m, cx, cy, rad) }))
      const { x, y, ancho, alto, puntos, extra } = limitarPoligonoAlPlano(rotados, mesasRot)
      a.actual = { x, y, ancho, alto, puntos }
      a.mesasRotadas = extra
    } else {
      a.actual = aplicarRect(a.tipo, a.original, dx, dy)
    }
  } else if (dibujo.value?.tipo === 'rect' || dibujo.value?.tipo === 'ovalo' || dibujo.value?.tipo === 'triangulo') {
    dibujo.value.actual = punto(evento)
  } else if (dibujo.value?.tipo === 'dedo') {
    const p = punto(evento)
    const ultimo = dibujo.value.puntos[dibujo.value.puntos.length - 1]
    if (Math.abs(p.x - ultimo.x) + Math.abs(p.y - ultimo.y) >= 6) {
      dibujo.value.puntos.push(p)
    }
  }
}

function alSoltar() {
  if (arrastre.value) {
    const a = arrastre.value
    arrastre.value = null
    if (a.movio) {
      movidas.value = { ...movidas.value, [a.id]: a.actual }
      marcarIgnorarClick()
      emit('mover-mesa', { id: a.id, ...a.actual })
    }
  } else if (arrastreBorrador.value) {
    const a = arrastreBorrador.value
    arrastreBorrador.value = null
    if (a.movio) {
      borradorMovido.value = a.actual
      marcarIgnorarClick()
      emit('actualizar-borrador', a.actual)
    }
  } else if (arrastreSeccion.value) {
    const a = arrastreSeccion.value
    arrastreSeccion.value = null
    if (a.movio) {
      seccionMovida.value = { id: a.id, ...a.actual }
      marcarIgnorarClick()
      const payload = { id: a.id, ...a.actual }
      if (a.tipo === 'rotar') {
        payload.puestos = a.mesasRotadas
      }
      emit('actualizar-seccion', payload)
    }
  } else if (dibujo.value?.tipo === 'rect' || dibujo.value?.tipo === 'ovalo' || dibujo.value?.tipo === 'triangulo') {
    const r = rectDibujoActivo.value
    const tipo = dibujo.value.tipo
    dibujo.value = null
    marcarIgnorarClick()
    if (!r || r.ancho < 20 || r.alto < 20) return
    if (tipo === 'ovalo') emit('dibujar-seccion', { ...r, puntos: ovaloDeRect(r) })
    else if (tipo === 'triangulo') emit('dibujar-seccion', { ...cajaDePuntos(trianguloDeRect(r)), puntos: trianguloDeRect(r) })
    else emit('dibujar-seccion', r)
  } else if (dibujo.value?.tipo === 'dedo') {
    const puntos = dibujo.value.puntos
    dibujo.value = null
    marcarIgnorarClick()
    if (puntos.length < 3) return
    const caja = cajaDePuntos(puntos)
    if (caja.ancho >= 20 && caja.alto >= 20) {
      emit('dibujar-seccion', { ...caja, puntos })
    }
  }
}

function cancelarArrastre() {
  arrastre.value = null
  arrastreBorrador.value = null
  arrastreSeccion.value = null
  dibujo.value = null
}

// Después de arrastrar, el navegador igual dispara un click: se descarta
let ignorarClick = false

function alTocarMesa(p, teclado = false) {
  if (ignorarClick && !teclado) {
    ignorarClick = false
    return
  }
  menuFiguraAbierto.value = false
  if (props.modo === 'agregar') return
  if (esClickeable(p)) emit('elegir-mesa', p)
}

function alTocarBorrador() {
  if (ignorarClick) {
    ignorarClick = false
    return
  }
  menuFiguraAbierto.value = true
}

function alTocarFondo(evento) {
  if (ignorarClick) {
    ignorarClick = false
    return
  }
  menuFiguraAbierto.value = false
  // Fuera de una sección: el servidor responde que las mesas van dentro de una
  if (props.modo === 'agregar') emit('agregar-mesa', punto(evento))
  else if (props.modo === 'editar' || props.modo === 'girar' || props.modo === 'ver') emit('deseleccionar')
}

function alTocarSeccion(s, evento) {
  if (ignorarClick) {
    ignorarClick = false
    return
  }
  if (props.modo === 'agregar') {
    emit('agregar-mesa', punto(evento))
  } else if (props.modo === 'editar' || props.modo === 'girar') {
    emit('elegir-seccion', s)
    menuFiguraAbierto.value = true
  } else if (props.modo === 'ver') {
    emit('deseleccionar')
  }
}
</script>
