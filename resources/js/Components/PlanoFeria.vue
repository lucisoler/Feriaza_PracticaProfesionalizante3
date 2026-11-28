<template>
  <div>
    <div class="mb-2 flex gap-2" role="group" aria-label="Vista del lugar">
      <button type="button" class="fz-boton-chico" :aria-pressed="vista === 'plano'" @click="vista = 'plano'">Plano</button>
      <button type="button" class="fz-boton-chico" :aria-pressed="vista === 'satelite'" @click="vista = 'satelite'">Satélite</button>
    </div>
    <div class="fz-plano" :class="{ 'fz-plano-ajustado': ajustado }">
    <div class="fz-plano-relativo">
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

      <!-- Sección que se está dibujando o que espera nombre -->
      <path
        v-if="trazoDedo"
        :d="dPoligono(trazoDedo)"
        fill="#d9a21b" fill-opacity="0.18" stroke="#d9a21b" stroke-width="3" stroke-dasharray="8 5"
        pointer-events="none"
      />
      <rect
        v-else-if="rectDibujo"
        :x="rectDibujo.x" :y="rectDibujo.y" :width="rectDibujo.ancho" :height="rectDibujo.alto"
        fill="#d9a21b" fill-opacity="0.18" stroke="#d9a21b" stroke-width="3" stroke-dasharray="8 5"
        pointer-events="none"
      />

      <!-- Mangos para mover y redimensionar la sección elegida -->
      <g v-if="modo === 'editar' && seccionConMangos" pointer-events="all">
        <rect
          v-for="m in mangosDe(seccionConMangos)"
          :key="m.tipo"
          :x="m.x - 6" :y="m.y - 6" width="12" height="12"
          fill="#fff" stroke="#d9a21b" stroke-width="2"
          :style="{ cursor: m.cursor }"
          @pointerdown.stop="alPresionarMango(seccionConMangos, m.tipo, $event)"
        />
      </g>
    </svg>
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
const SATELITALES = {
  'plaza-central': '/planos/plaza-central-satelite.jpg',
  'pulmon-verde': '/planos/pulmon-verde-satelite.jpg',
  'virgen-del-valle': '/planos/virgen-del-valle-satelite.jpg',
}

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

const emit = defineEmits(['elegir-mesa', 'elegir-seccion', 'agregar-mesa', 'mover-mesa', 'actualizar-seccion', 'dibujar-seccion', 'deseleccionar'])

// Cada plano en la página necesita su propio id de patrón
const idRayas = `fz-rayas-${Math.random().toString(36).slice(2, 8)}`
const svg = ref(null)
// Vista activa: el plano de mesas o el mapa satelital del lugar
const vista = ref('plano')

const base = computed(() => BASES[props.lugar.slug] ?? null)
const fotoSatelital = computed(() => SATELITALES[props.lugar.slug] ?? SATELITALES['plaza-central'])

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
  return props.modo === 'editar' || props.modo === 'ver'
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

const arrastre = ref(null) // { id, inicio, actual, movio }
const dibujo = ref(null)   // { inicio, actual }
const arrastreSeccion = ref(null) // { id, tipo, inicio, original, actual, movio }
const seccionMovida = ref(null)

watch(() => props.lugar.secciones, () => { seccionMovida.value = null })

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
  if (props.modo !== 'editar' || !props.seccionActiva) {
    return null
  }
  return props.lugar.secciones.find(s => s.id === props.seccionActiva) ?? null
})

function mangosDe(s) {
  const r = rectDe(s)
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

const rectDibujo = computed(() => {
  if (dibujo.value?.tipo === 'rect') {
    const { inicio: a, actual: b } = dibujo.value
    return { x: Math.min(a.x, b.x), y: Math.min(a.y, b.y), ancho: Math.abs(a.x - b.x), alto: Math.abs(a.y - b.y) }
  }
  if (dibujo.value?.tipo === 'dedo') {
    return null
  }
  if (props.borrador?.puntos?.length >= 3) {
    return null
  }
  return props.borrador
})

const trazoDedo = computed(() => {
  if (dibujo.value?.tipo === 'dedo' && dibujo.value.puntos.length >= 2) {
    return dibujo.value.puntos
  }
  if (props.borrador?.puntos?.length >= 3) {
    return props.borrador.puntos
  }
  return null
})

function alPresionarMesa(p, evento) {
  if (props.modo !== 'editar') return
  svg.value.setPointerCapture(evento.pointerId)
  arrastre.value = { id: p.id, inicio: punto(evento), actual: { x: p.x, y: p.y }, desde: { x: p.x, y: p.y }, movio: false }
}

function empezarArrastreSeccion(s, tipo, evento) {
  svg.value.setPointerCapture(evento.pointerId)
  const original = { ...rectDe(s) }
  arrastreSeccion.value = {
    id: s.id,
    tipo,
    inicio: punto(evento),
    original,
    actual: { ...original },
    movio: false,
  }
}

function alPresionarSeccion(s, evento) {
  if (props.modo !== 'editar') return
  empezarArrastreSeccion(s, 'mover', evento)
}

function alPresionarMango(s, tipo, evento) {
  empezarArrastreSeccion(s, tipo, evento)
}

function alPresionarFondo(evento) {
  if (props.modo !== 'dibujar' && props.modo !== 'dibujar-dedo') return
  svg.value.setPointerCapture(evento.pointerId)
  const inicio = punto(evento)
  dibujo.value = props.modo === 'dibujar-dedo'
    ? { tipo: 'dedo', puntos: [inicio] }
    : { tipo: 'rect', inicio, actual: inicio }
}

function alMover(evento) {
  if (arrastre.value) {
    const actual = punto(evento)
    const a = arrastre.value
    const dx = actual.x - a.inicio.x
    const dy = actual.y - a.inicio.y
    if (Math.abs(dx) + Math.abs(dy) > 3) a.movio = true
    a.actual = { x: a.desde.x + dx, y: a.desde.y + dy }
  } else if (arrastreSeccion.value) {
    const actual = punto(evento)
    const a = arrastreSeccion.value
    const dx = actual.x - a.inicio.x
    const dy = actual.y - a.inicio.y
    if (Math.abs(dx) + Math.abs(dy) > 3) a.movio = true
    a.actual = aplicarRect(a.tipo, a.original, dx, dy)
  } else if (dibujo.value?.tipo === 'rect') {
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
      ignorarClick = true
      emit('mover-mesa', { id: a.id, ...a.actual })
    }
  } else if (arrastreSeccion.value) {
    const a = arrastreSeccion.value
    arrastreSeccion.value = null
    if (a.movio) {
      seccionMovida.value = { id: a.id, ...a.actual }
      ignorarClick = true
      emit('actualizar-seccion', { id: a.id, ...a.actual })
    }
  } else if (dibujo.value?.tipo === 'rect') {
    const r = rectDibujo.value
    dibujo.value = null
    ignorarClick = true
    if (r.ancho >= 20 && r.alto >= 20) emit('dibujar-seccion', r)
  } else if (dibujo.value?.tipo === 'dedo') {
    const puntos = dibujo.value.puntos
    dibujo.value = null
    ignorarClick = true
    if (puntos.length < 3) return
    const caja = cajaDePuntos(puntos)
    if (caja.ancho >= 20 && caja.alto >= 20) {
      emit('dibujar-seccion', { ...caja, puntos })
    }
  }
}

function cancelarArrastre() {
  arrastre.value = null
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
  if (props.modo === 'agregar') return
  if (esClickeable(p)) emit('elegir-mesa', p)
}

function alTocarFondo(evento) {
  if (ignorarClick) {
    ignorarClick = false
    return
  }
  // Fuera de una sección: el servidor responde que las mesas van dentro de una
  if (props.modo === 'agregar') emit('agregar-mesa', punto(evento))
  else if (props.modo === 'editar' || props.modo === 'ver') emit('deseleccionar')
}

function alTocarSeccion(s, evento) {
  if (ignorarClick) {
    ignorarClick = false
    return
  }
  if (props.modo === 'agregar') {
    emit('agregar-mesa', punto(evento))
  } else if (props.modo === 'editar') {
    emit('elegir-seccion', s)
  } else if (props.modo === 'ver') {
    emit('deseleccionar')
  }
}
</script>
