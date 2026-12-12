<script setup lang="ts">
import { computed, ref } from 'vue'
import {
  Search,
  SlidersHorizontal,
  Laptop,
  Shirt,
  Sparkles,
  Utensils,
  Home,
  Star,
  X,
} from 'lucide-vue-next'
import type { Shop } from '~/types/shop'

useHead({
  title: 'Explore Shop — Shop Rater',
})

const { shops, status } = useGetShops()

const searchQuery = ref('')
const selectedCategory = ref('All Shops')
const selectedLocation = ref('Not Selected')
const minRating = ref<number>(0)
const sortBy = ref<'rating-desc' | 'newest'>('rating-desc')
const showFilterPanel = ref(false)

const categories = [
  { label: 'All Shops', icon: null },
  { label: 'Electronics', icon: Laptop },
  { label: 'Fashion', icon: Shirt },
  { label: 'Beauty', icon: Sparkles },
  { label: 'Food & Beverage', icon: Utensils },
  { label: 'Home & Living', icon: Home },
] as const

const locations = computed(() => [
  "Not Selected",
  ...new Set(shops.value.map((item) => item.address.city))
])

const ratingOptions = [
  { label: 'All Ratings', value: 0 },
  { label: '4.5+ Stars', value: 4.5 },
  { label: '4.0+ Stars', value: 4.0 },
  { label: '3.5+ Stars', value: 3.5 },
] as const

const hasActiveFilters = computed(
  () =>
    searchQuery.value.trim() !== '' ||
    selectedCategory.value !== 'All Shops' ||
    selectedLocation.value !== 'Not Selected' ||
    minRating.value > 0 ,
)

function resetFilters() {
  searchQuery.value = ''
  selectedCategory.value = 'All Shops'
  selectedCategory.value = 'Not Selected'
  minRating.value = 0
}

function getShopTimestamp(shop: Shop): number {
  const raw = (shop as Shop & { createdAt?: string }).createdAt
  if (raw) {
    const parsed = Date.parse(raw)
    if (!Number.isNaN(parsed)) return parsed
  }
  return Number(shop.id) || 0
}

const filteredShops = computed<Shop[]>(() => {
  const list = shops.value ?? []
  const query = searchQuery.value.trim().toLowerCase()

  const filtered = list.filter((shop) => {
    // Filter by category
    if (selectedCategory.value !== 'All Shops') {
      const catName = shop.category?.name?.toLowerCase() ?? ''
      if (catName !== selectedCategory.value.toLowerCase()) {
        return false
      }
    }

    // Filter by location
    if (selectedLocation.value !== 'Not Selected') {
      const locName = shop.address?.city?.toLowerCase() ?? ''
      if (locName !== selectedLocation.value.toLowerCase()) {
        return false
      }
    }

    // Filter by name
    if (query) {
      const name = shop.name?.toLowerCase() ?? ''
      if (!name.includes(query)) {
        return false
      }
    }

    // Filter by minimum rating
    if (minRating.value > 0) {
      const avg = shop.rating?.average ?? 0
      if (avg < minRating.value) {
        return false
      }
    }

    return true
  })

  return [...filtered].sort((a, b) => {
    if (sortBy.value === 'rating-desc') {
      return (b.rating?.average ?? 0) - (a.rating?.average ?? 0)
    }
    return getShopTimestamp(b) - getShopTimestamp(a)
  })
})
</script>

<template>
  <section class="w-full space-y-6">
    <!-- Page Header -->
    <div>
      <h1 class="text-2xl font-bold tracking-tight text-neutral-900 md:text-3xl">
        Explore Shop
      </h1>
      <p class="mt-1 text-sm text-neutral-500">
        Discover and find the best shops for you.
      </p>
    </div>

    <!-- Search Bar & Filter Button -->
    <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
      <div class="relative flex-1">
        <Search class="pointer-events-none absolute left-3.5 top-1/2 size-4 -translate-y-1/2 text-neutral-400" />
        <input v-model="searchQuery" type="text" placeholder="Search shops by name..."
          class="w-full rounded-lg border border-neutral-200 bg-white py-2.5 pl-10 pr-9 text-sm text-neutral-900 placeholder:text-neutral-400 transition focus:border-neutral-900 focus:outline-none focus:ring-1 focus:ring-neutral-900" />
        <button v-if="searchQuery" type="button" aria-label="Clear search"
          class="absolute right-3 top-1/2 -translate-y-1/2 text-neutral-400 transition hover:text-neutral-700"
          @click="searchQuery = ''">
          <X class="size-4" />
        </button>
      </div>

      <button type="button"
        class="inline-flex items-center justify-center gap-2 rounded-lg bg-neutral-900 px-4 py-2.5 text-sm font-medium text-white transition hover:bg-neutral-800"
        @click="showFilterPanel = !showFilterPanel">
        <SlidersHorizontal class="size-4" />
        <span>Filter</span>
        <span v-if="minRating > 0"
          class="ml-0.5 flex size-4 items-center justify-center rounded-full bg-white text-[10px] font-bold text-neutral-900">
          1
        </span>
      </button>
    </div>

    <!-- Collapsible Rating Filter Panel -->
    <div v-if="showFilterPanel" class="rounded-xl border border-neutral-200 bg-white p-4 shadow-sm">
      <table class="w-full">
        <tr>
          <td class="w-1/11">
            <span class="mr-1 text-xs font-semibold uppercase tracking-wider text-neutral-500">
              Minimum Rating
            </span>
          </td>
          <td class="w-0 pr-10">:</td>
          <td class="w-3/4">
            <button v-for="option in ratingOptions" :key="option.value" type="button" :class="[
              'inline-flex items-center gap-1.5 rounded-full px-3 py-1.5 text-xs font-medium transition',
              minRating === option.value
                ? 'bg-neutral-900 text-white'
                : 'border border-neutral-200 bg-white text-neutral-700 hover:bg-neutral-50',
            ]" @click="minRating = option.value">
              <Star v-if="option.value > 0" class="size-3.5"
                :class="minRating === option.value ? 'fill-amber-400 text-amber-400' : 'fill-amber-400 text-amber-400'" />
              <span>{{ option.label }}</span>
            </button>
          </td>
          <td class="min-w-1/4">
            <button v-if="hasActiveFilters" type="button"
              class="text-xs font-medium text-neutral-600 underline-offset-4 transition hover:text-neutral-900 hover:underline"
              @click="resetFilters">
              Reset all filters
            </button>
          </td>
        </tr>
      </table>
    </div>

    <!-- Category Filter Pills -->
    <div class="flex flex-wrap items-center gap-2">
      <button v-for="category in categories" :key="category.label" type="button" :class="[
        'inline-flex items-center gap-1.5 rounded-full px-3.5 py-1.5 text-xs font-medium transition sm:text-sm',
        selectedCategory === category.label
          ? 'bg-neutral-900 text-white shadow-sm'
          : 'border border-neutral-200 bg-white text-neutral-700 hover:bg-neutral-50',
      ]" @click="selectedCategory = category.label">
        <component :is="category.icon" v-if="category.icon" class="size-3.5" />
        <span>{{ category.label }}</span>
      </button>
    </div>
    <div class="flex flex-wrap items-center gap-2">
      <button v-for="location in locations" :key="location" type="button" :class="[
        'inline-flex items-center gap-1.5 rounded-full px-3.5 py-1.5 text-xs font-medium transition sm:text-sm',
        selectedLocation === location
          ? 'bg-neutral-900 text-white shadow-sm'
          : 'border border-neutral-200 bg-white text-neutral-700 hover:bg-neutral-50',
      ]" @click="selectedLocation = location">
        <span>{{ location }}</span>
      </button>
    </div>

    <!-- Results Count & Sort -->
    <div class="flex flex-wrap items-center justify-between gap-3 border-b border-neutral-100 pb-3">
      <p class="text-sm text-neutral-500">
        <template v-if="status === 'pending'">
          Loading shops...
        </template>
        <template v-else>
          Showing <span class="font-semibold text-neutral-900">{{ filteredShops.length }}</span> of
          <span class="font-semibold text-neutral-900">{{ shops?.length ?? 0 }}</span> shops
        </template>
      </p>

      <div class="flex items-center gap-2">
        <label for="explore-sort" class="text-sm text-neutral-500">
          Sort by:
        </label>
        <select id="explore-sort" v-model="sortBy"
          class="rounded-lg border border-neutral-200 bg-white px-3 py-1.5 text-sm font-medium text-neutral-800 transition focus:border-neutral-900 focus:outline-none focus:ring-1 focus:ring-neutral-900">
          <option value="rating-desc">Rating Highest</option>
          <option value="newest">Newest</option>
        </select>
      </div>
    </div>

    <!-- Loading Skeleton (konsisten dengan List Shop) -->
    <div v-if="status === 'pending'" class="grid grid-cols-2 gap-4 md:grid-cols-3 lg:grid-cols-4 lg:gap-6">
      <div v-for="n in 8" :key="n"
        class="flex flex-col overflow-hidden rounded-2xl border border-neutral-200 bg-white shadow-sm">
        <div class="w-full animate-pulse bg-neutral-200" style="aspect-ratio: 6 / 4" />
        <div class="flex flex-col gap-2 p-2 pt-2.5">
          <div class="h-4 w-3/4 animate-pulse rounded bg-neutral-200" />
          <div class="h-3 w-full animate-pulse rounded bg-neutral-100" />
          <div class="h-3 w-5/6 animate-pulse rounded bg-neutral-100" />
          <div class="mt-2 h-7 w-full animate-pulse rounded bg-neutral-100" />
        </div>
      </div>
    </div>

    <!-- Empty State -->
    <div v-else-if="filteredShops.length === 0"
      class="flex flex-col items-center justify-center rounded-2xl border border-dashed border-neutral-200 bg-white py-16 text-center">
      <p class="text-sm font-medium text-neutral-700">
        No shops found matching your criteria.
      </p>
      <p class="mt-1 text-xs text-neutral-400">
        Try adjusting your search or category filter.
      </p>
      <button v-if="hasActiveFilters" type="button"
        class="mt-4 rounded-lg bg-neutral-900 px-4 py-2 text-xs font-medium text-white transition hover:bg-neutral-800"
        @click="resetFilters">
        Reset Filters
      </button>
    </div>

    <!-- Shop Grid menggunakan Card yang sama persis dengan List Shop -->
    <div v-else class="grid grid-cols-2 gap-4 md:grid-cols-3 lg:grid-cols-4 lg:gap-6">
      <ComponentShopCard v-for="shop in filteredShops" :key="shop.id" :shop="shop" />
    </div>
  </section>
</template>
