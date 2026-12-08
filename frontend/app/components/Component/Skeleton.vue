<script setup lang="ts">
import type { Shop } from '~/types/shop'

withDefaults(
  defineProps<{
    title: string
    shops?: Shop[]
    loading?: boolean
  }>(),
  {
    shops: () => [],
    loading: false,
  },
)
</script>

<template>
  <section class="py-10">
    <h2 class="mb-6 text-xl font-bold text-neutral-900">{{ title }}</h2>

    <!-- Skeleton loading -->
    <div v-if="loading" class="grid grid-cols-2 gap-4 md:grid-cols-3 lg:grid-cols-4 lg:gap-6">
      <div
        v-for="n in 8"
        :key="n"
        class="flex flex-col overflow-hidden rounded-2xl border border-neutral-200 bg-white shadow-sm"
      >
        <div class="w-full animate-pulse bg-neutral-200" style="aspect-ratio: 6 / 4" />
        <div class="flex flex-col gap-2 p-2 pt-2.5">
          <div class="h-4 w-3/4 animate-pulse rounded bg-neutral-200" />
          <div class="h-3 w-full animate-pulse rounded bg-neutral-100" />
          <div class="h-3 w-5/6 animate-pulse rounded bg-neutral-100" />
          <div class="mt-2 h-7 w-full animate-pulse rounded bg-neutral-100" />
        </div>
      </div>
    </div>

    <!-- Data kosong -->
    <div v-else-if="!shops || shops.length === 0" class="py-20 text-center text-neutral-400">
      Belum ada toko tersedia.
    </div>

    <!-- Grid shops -->
    <div v-else class="grid grid-cols-2 gap-4 md:grid-cols-3 lg:grid-cols-4 lg:gap-6">
      <ComponentShopCard v-for="shop in shops" :key="shop.id" :shop="shop" />
    </div>
  </section>
</template>
