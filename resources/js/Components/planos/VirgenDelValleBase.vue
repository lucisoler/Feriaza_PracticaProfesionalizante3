<template>
  <!--
    Virgen del Valle (ruta 95 / ruta 5), sobre el plano de 1024 x 1024
    (tamaño de public/planos/virgen-del-valle.jpg).
  -->
  <g aria-hidden="true">
    <rect width="1024" height="1024" fill="#f4efe0" />
    <image :href="foto" x="0" y="0" width="1024" height="1024" preserveAspectRatio="xMidYMid meet" />

    <g transform="translate(974 80)" fill="#1e2316">
      <path d="M0 -22 L8 6 L0 0 L-8 6 Z" />
      <text y="22" text-anchor="middle" font-size="16" font-weight="700">N</text>
    </g>
  </g>
</template>

<script setup>
import { fotosPlano } from '../../planosFotos.js'
const foto = fotosPlano['virgen-del-valle']
</script>
