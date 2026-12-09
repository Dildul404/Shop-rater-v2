<script setup lang="ts">
import { MessageSquare } from 'lucide-vue-next'
import type { ShopReview } from '~/composables/useShopReviews'

defineProps<{
  reviews: ShopReview[]
  averageRating: number
  totalReviews: number
}>()

const { getStars } = useStarRating()

function getInitials(name: string): string {
  const parts = name.trim().split(/\s+/)
  if (parts.length === 1) return (parts[0]?.slice(0, 2) ?? 'U').toUpperCase()
  return `${parts[0]?.[0] ?? ''}${parts[1]?.[0] ?? ''}`.toUpperCase()
}

function formatDate(iso: string): string {
  const d = new Date(iso)
  if (Number.isNaN(d.getTime())) return ''
  return d.toLocaleDateString('en-US', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
  })
}
</script>

<template>
  <div class="mt-6 rounded-2xl border border-neutral-200 bg-white p-6">
    <!-- Header Customer Reviews -->
    <div class="flex flex-col justify-between gap-4 border-b border-neutral-100 pb-5 sm:flex-row sm:items-center">
      <div>
        <h3 class="text-lg font-bold text-neutral-900">Customer Reviews</h3>
        <p class="mt-0.5 text-sm text-neutral-500">
          {{ totalReviews }} {{ totalReviews === 1 ? 'review' : 'reviews' }}
        </p>
      </div>

      <div class="flex items-center gap-3">
        <span class="text-3xl font-extrabold text-neutral-900">
          {{ averageRating.toFixed(1) }}
        </span>
        <div class="flex flex-col gap-0.5">
          <div class="flex items-center gap-0.5">
            <template v-for="(star, i) in getStars(averageRating)" :key="i">
              <svg v-if="star === 'full'" class="size-4 text-amber-400" viewBox="0 0 24 24" fill="currentColor">
                <path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01z" />
              </svg>
              <svg v-else-if="star === 'half'" class="size-4 text-amber-400" viewBox="0 0 24 24" fill="currentColor">
                <defs>
                  <linearGradient :id="`cust-half-${i}`">
                    <stop offset="50%" stop-color="currentColor" />
                    <stop offset="50%" stop-color="#d1d5db" />
                  </linearGradient>
                </defs>
                <path
                  :fill="`url(#cust-half-${i})`"
                  d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01z"
                />
              </svg>
              <svg v-else class="size-4 text-neutral-300" viewBox="0 0 24 24" fill="currentColor">
                <path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01z" />
              </svg>
            </template>
          </div>
          <span class="text-xs text-neutral-500">Average rating</span>
        </div>
      </div>
    </div>

    <!-- Empty State -->
    <div
      v-if="reviews.length === 0"
      class="flex flex-col items-center justify-center py-12 text-center"
    >
      <div class="mb-3 flex size-11 items-center justify-center rounded-full bg-neutral-100 text-neutral-500">
        <MessageSquare class="size-5" />
      </div>
      <h4 class="text-base font-semibold text-neutral-900">
        No Reviews Yet
      </h4>
      <p class="mt-1 text-sm text-neutral-500">
        Be the first to share your experience with this shop.
      </p>
    </div>

    <!-- Daftar Ulasan -->
    <div v-else class="mt-5 space-y-4">
      <article
        v-for="review in reviews"
        :key="review.id"
        class="rounded-xl border border-neutral-200 bg-neutral-50/40 p-4 sm:p-5"
      >
        <div class="flex flex-wrap items-start justify-between gap-3">
          <div class="flex items-center gap-3">
            <!-- Avatar -->
            <img
              v-if="review.userAvatar"
              :src="review.userAvatar"
              :alt="review.userName"
              class="size-10 rounded-full border border-neutral-200 object-cover"
            />
            <div
              v-else
              class="flex size-10 shrink-0 items-center justify-center rounded-full bg-neutral-900 text-xs font-semibold text-white"
            >
              {{ getInitials(review.userName) }}
            </div>

            <div>
              <p class="text-sm font-semibold text-neutral-900">
                {{ review.userName }}
              </p>
              <p class="text-xs text-neutral-400">
                {{ formatDate(review.createdAt) }}
              </p>
            </div>
          </div>

          <!-- Star Rating -->
          <div class="flex items-center gap-0.5">
            <template v-for="(star, i) in getStars(review.rating)" :key="i">
              <svg v-if="star === 'full'" class="size-4 text-amber-400" viewBox="0 0 24 24" fill="currentColor">
                <path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01z" />
              </svg>
              <svg v-else class="size-4 text-neutral-300" viewBox="0 0 24 24" fill="currentColor">
                <path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01z" />
              </svg>
            </template>
          </div>
        </div>

        <h4 v-if="review.title" class="mt-3 text-sm font-semibold text-neutral-900">
          {{ review.title }}
        </h4>

        <p class="mt-1.5 whitespace-pre-line text-sm leading-relaxed text-neutral-700">
          {{ review.comment }}
        </p>

        <!-- Supporting Photos -->
        <div v-if="review.photos.length > 0" class="mt-3 flex flex-wrap gap-2.5">
          <img
            v-for="(photo, idx) in review.photos"
            :key="idx"
            :src="photo"
            :alt="`Review photo ${idx + 1}`"
            class="size-20 rounded-lg border border-neutral-200 object-cover"
          />
        </div>
      </article>
    </div>
  </div>
</template>
