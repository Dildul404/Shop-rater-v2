<script setup lang="ts">
import { computed } from 'vue'
import type { Shop } from '~/types/shop'

const route = useRoute()
const { shops } = useGetShops()

const idParam = computed(() => {
  const raw = route.params.id
  return Array.isArray(raw) ? raw[0] : raw
})

const matchedShop = computed<Shop | null>(() => {
  if (!shops.value?.length || !idParam.value) return null
  return (
    shops.value.find(
      (s) => String(s.id) === idParam.value || s.slug === idParam.value,
    ) ?? null
  )
})
</script>

<template>
  <ComponentShopDetail :shop="matchedShop" :slug="idParam" />
</template>
