<template>
  <!--
    Plaza Central de Juan José Castelli, sobre el plano de 1024 x 1024
    (tamaño de public/planos/plaza-central.jpg). La imagen llena el viewBox
    para que las secciones coincidan con las calles.
  -->
  <g aria-hidden="true">
    <rect width="1024" height="1024" fill="#f4efe0" />
    <image :href="foto" x="0" y="0" width="1024" height="1024" preserveAspectRatio="xMidYMid meet" />

    <!-- Norte -->
    <g transform="translate(974 80)" fill="#1e2316">
      <path d="M0 -22 L8 6 L0 0 L-8 6 Z" />
      <text y="22" text-anchor="middle" font-size="16" font-weight="700">N</text>
    </g>
  </g>
</template>

<script setup>
import { fotosPlano } from '../../planosFotos.js'
const foto = fotosPlano['plaza-central']
</script>
