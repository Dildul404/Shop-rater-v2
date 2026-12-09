<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue'
import { Star, Upload, X } from 'lucide-vue-next'

const props = defineProps<{
  open: boolean
  shopName: string
}>()

const emit = defineEmits<{
  close: []
  submit: [
    payload: {
      rating: number
      title: string
      comment: string
      photos: string[]
    },
  ]
}>()

const rating = ref(5)
const hoveredRating = ref(0)
const title = ref('')
const comment = ref('')
const photos = ref<string[]>([])
const errorMessage = ref('')
const fileInputRef = ref<HTMLInputElement | null>(null)

const ratingLabels: Record<number, string> = {
  1: 'Poor — Not recommended',
  2: 'Fair — Below expectations',
  3: 'Good — Average experience',
  4: 'Very Good — Enjoyed it',
  5: 'Excellent — Highly recommended',
}

const activeRating = computed(() => hoveredRating.value || rating.value)
const activeRatingLabel = computed(() => ratingLabels[activeRating.value] ?? '')

function resetForm() {
  rating.value = 5
  hoveredRating.value = 0
  title.value = ''
  comment.value = ''
  photos.value = []
  errorMessage.value = ''
}

watch(
  () => props.open,
  (isOpen) => {
    if (isOpen) {
      resetForm()
    }
  },
)

function handleKeydown(e: KeyboardEvent) {
  if (e.key === 'Escape' && props.open) {
    emit('close')
  }
}

onMounted(() => {
  window.addEventListener('keydown', handleKeydown)
})

onBeforeUnmount(() => {
  window.removeEventListener('keydown', handleKeydown)
})

function handleFileChange(event: Event) {
  const input = event.target as HTMLInputElement
  if (!input.files?.length) return

  Array.from(input.files).forEach((file) => {
    if (!file.type.startsWith('image/')) return
    const reader = new FileReader()
    reader.onload = () => {
      if (typeof reader.result === 'string') {
        photos.value = [...photos.value, reader.result]
      }
    }
    reader.readAsDataURL(file)
  })

  input.value = ''
}

function removePhoto(index: number) {
  photos.value = photos.value.filter((_, i) => i !== index)
}

function handleSubmit() {
  errorMessage.value = ''

  if (rating.value < 1 || rating.value > 5) {
    errorMessage.value = 'Please select a star rating.'
    return
  }

  if (!comment.value.trim()) {
    errorMessage.value = 'Please write your review before submitting.'
    return
  }

  emit('submit', {
    rating: rating.value,
    title: title.value.trim(),
    comment: comment.value.trim(),
    photos: [...photos.value],
  })
}
</script>

<template>
  <Teleport to="body">
    <div
      v-if="open"
      class="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 backdrop-blur-xs"
      role="dialog"
      aria-modal="true"
      aria-labelledby="write-review-title"
      @click.self="emit('close')"
    >
      <div
        class="max-h-[90vh] w-full max-w-lg overflow-y-auto rounded-2xl border border-neutral-200 bg-white p-6 shadow-xl"
      >
        <!-- Modal Header -->
        <div class="flex items-start justify-between gap-4 border-b border-neutral-100 pb-4">
          <div>
            <h2 id="write-review-title" class="text-lg font-bold text-neutral-900">
              Write a Review
            </h2>
            <!-- A. Shop Information -->
            <p class="mt-0.5 text-sm text-neutral-500">
              Reviewing <span class="font-semibold text-neutral-800">{{ shopName }}</span>
            </p>
          </div>

          <button
            type="button"
            aria-label="Close modal"
            class="rounded-lg p-1.5 text-neutral-400 transition hover:bg-neutral-100 hover:text-neutral-700"
            @click="emit('close')"
          >
            <X class="size-4" />
          </button>
        </div>

        <form class="mt-5 space-y-5" @submit.prevent="handleSubmit">
          <!-- Error Message -->
          <div
            v-if="errorMessage"
            role="alert"
            class="rounded-lg border border-neutral-300 bg-neutral-50 px-3.5 py-2.5 text-xs font-medium text-neutral-800"
          >
            {{ errorMessage }}
          </div>

          <!-- B. Your Rating -->
          <div class="space-y-2">
            <label class="block text-sm font-medium text-neutral-800">
              Your Rating
            </label>
            <div class="flex flex-wrap items-center gap-3">
              <div
                class="flex items-center gap-1"
                @mouseleave="hoveredRating = 0"
              >
                <button
                  v-for="star in 5"
                  :key="star"
                  type="button"
                  :aria-label="`Rate ${star} star${star > 1 ? 's' : ''}`"
                  class="rounded-md p-0.5 transition hover:scale-110 focus:outline-none"
                  @mouseenter="hoveredRating = star"
                  @click="rating = star"
                >
                  <Star
                    class="size-7 transition"
                    :class="
                      star <= activeRating
                        ? 'fill-amber-400 text-amber-400'
                        : 'text-neutral-300'
                    "
                  />
                </button>
              </div>
              <span class="text-xs font-medium text-neutral-600">
                {{ activeRatingLabel }}
              </span>
            </div>
          </div>

          <!-- C. Review Title (Optional) -->
          <div class="space-y-1.5">
            <label for="review-title" class="block text-sm font-medium text-neutral-800">
              Review Title <span class="text-xs font-normal text-neutral-400">(Optional)</span>
            </label>
            <input
              id="review-title"
              v-model="title"
              type="text"
              placeholder="Great Coffee and Service"
              class="w-full rounded-lg border border-neutral-200 bg-white px-3.5 py-2.5 text-sm text-neutral-900 placeholder:text-neutral-400 transition focus:border-neutral-900 focus:outline-none focus:ring-1 focus:ring-neutral-900"
            />
          </div>

          <!-- D. Your Review (Required) -->
          <div class="space-y-1.5">
            <label for="review-comment" class="block text-sm font-medium text-neutral-800">
              Your Review <span class="text-rose-500">*</span>
            </label>
            <textarea
              id="review-comment"
              v-model="comment"
              rows="4"
              placeholder="Tell us about your experience..."
              class="w-full resize-none rounded-lg border border-neutral-200 bg-white px-3.5 py-2.5 text-sm text-neutral-900 placeholder:text-neutral-400 transition focus:border-neutral-900 focus:outline-none focus:ring-1 focus:ring-neutral-900"
            />
          </div>

          <!-- E. Upload Photos (Optional) -->
          <div class="space-y-2">
            <label class="block text-sm font-medium text-neutral-800">
              Upload Photos <span class="text-xs font-normal text-neutral-400">(Optional)</span>
            </label>

            <input
              ref="fileInputRef"
              type="file"
              accept="image/*"
              multiple
              class="hidden"
              @change="handleFileChange"
            />

            <button
              type="button"
              class="flex w-full items-center justify-center gap-2 rounded-xl border border-dashed border-neutral-300 bg-neutral-50/70 px-4 py-4 text-sm text-neutral-600 transition hover:border-neutral-400 hover:bg-neutral-100/70"
              @click="fileInputRef?.click()"
            >
              <Upload class="size-4 text-neutral-500" />
              <span>Choose photos from your device</span>
            </button>

            <!-- Photo Previews -->
            <div v-if="photos.length > 0" class="grid grid-cols-3 gap-2.5 pt-1 sm:grid-cols-4">
              <div
                v-for="(photo, index) in photos"
                :key="index"
                class="group relative aspect-square overflow-hidden rounded-lg border border-neutral-200 bg-neutral-100"
              >
                <img
                  :src="photo"
                  :alt="`Review photo ${index + 1}`"
                  class="h-full w-full object-cover"
                />
                <button
                  type="button"
                  aria-label="Remove photo"
                  class="absolute right-1 top-1 flex size-6 items-center justify-center rounded-full bg-neutral-900/80 text-white transition hover:bg-neutral-900"
                  @click="removePhoto(index)"
                >
                  <X class="size-3.5" />
                </button>
              </div>
            </div>
          </div>

          <!-- F. Action Buttons -->
          <div class="flex items-center justify-end gap-2.5 border-t border-neutral-100 pt-4">
            <button
              type="button"
              class="rounded-lg border border-neutral-200 bg-white px-4 py-2 text-sm font-medium text-neutral-700 transition hover:bg-neutral-50"
              @click="emit('close')"
            >
              Cancel
            </button>
            <button
              type="submit"
              class="rounded-lg bg-neutral-900 px-4 py-2 text-sm font-medium text-white transition hover:bg-neutral-800"
            >
              Submit Review
            </button>
          </div>
        </form>
      </div>
    </div>
  </Teleport>
</template>
