<template>
  <div class="fz-mapa-satelital border border-borde rounded overflow-hidden bg-black">
    <img
      :src="imagen"
      :alt="`Vista satelital de ${lugar.nombre}`"
      class="block w-full h-auto"
    />
    <p class="p-2 text-sm bg-white">
      {{ lugar.nombre }}: {{ lugar.direccion }}.
      <a :href="enlace" target="_blank" rel="noopener" class="underline">Abrir en Google Maps</a>
    </p>
  </div>
</template>

<script setup>
import { computed } from 'vue'

const LUGARES = {
  'plaza-central': {
    nombre: 'Plaza Central',
    direccion: 'Av. San Martín 500, H3705 Juan José Castelli, Chaco, Argentina',
    imagen: '/planos/plaza-central-satelite.jpg',
  },
  'pulmon-verde': {
    nombre: 'Pulmón Verde',
    direccion: 'H3705 Juan José Castelli, Chaco',
    imagen: '/planos/pulmon-verde-satelite.jpg',
  },
  'virgen-del-valle': {
    nombre: 'Virgen del Valle',
    direccion: 'Ruta 95 y Ruta 5, Virgen del Valle, Juan José Castelli, Chaco',
    imagen: '/planos/virgen-del-valle-satelite.jpg',
  },
}

const props = defineProps({
  slug: { type: String, required: true },
})

const lugar = computed(() => LUGARES[props.slug] ?? LUGARES['plaza-central'])

const imagen = computed(() => lugar.value.imagen)

const enlace = computed(() =>
  `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(lugar.value.direccion)}&t=k`,
)
</script>
