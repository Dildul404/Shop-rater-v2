<script lang="ts" setup>
import type { ToasterProps } from 'vue-sonner'
import {
  CircleCheckIcon,
  InfoIcon,
  Loader2Icon,
  OctagonXIcon,
  TriangleAlertIcon,
  XIcon,
} from 'lucide-vue-next'
import { computed } from 'vue'
import { Toaster as Sonner } from 'vue-sonner'
import { cn } from '~/utils/utils'

const props = withDefaults(defineProps<ToasterProps>(), {
  position: 'top-right',
  richColors: false,
  closeButton: true,
})

// Buang class & toastOptions supaya tidak menimpa konfigurasi di template
const delegatedProps = computed(() => {
  const { class: _class, toastOptions: _toastOptions, ...rest } = props
  return rest
})
</script>

<template>
  <Sonner
    v-bind="delegatedProps"
    :class="cn('toaster group', props.class)"
    :toast-options="{
      classes: {
        toast:
          'glossy-toast group flex items-start gap-3 rounded-2xl p-4 shadow-xl text-neutral-900 border transition-all duration-300',
        title: 'text-sm font-semibold text-neutral-900 tracking-tight',
        description: 'text-xs text-neutral-600 font-normal leading-relaxed mt-0.5',
        actionButton:
          'rounded-lg bg-neutral-900 px-3 py-1.5 text-xs font-semibold text-white transition hover:bg-neutral-800 shadow-sm',
        cancelButton:
          'rounded-lg bg-white/60 backdrop-blur-md px-3 py-1.5 text-xs font-medium text-neutral-700 transition hover:bg-white/90 border border-white/40',
        closeButton:
          '!bg-white/60 !border-white/40 !text-neutral-500 hover:!text-neutral-900 !backdrop-blur-md transition-colors',
        success: 'glossy-toast-success',
        error: 'glossy-toast-error',
        warning: 'glossy-toast-warning',
        info: 'glossy-toast-info',
      },
    }"
  >
    <template #success-icon>
      <div class="flex size-7 shrink-0 items-center justify-center rounded-xl bg-emerald-500/15 text-emerald-600 backdrop-blur-sm border border-emerald-500/20 shadow-sm">
        <CircleCheckIcon class="size-4" />
      </div>
    </template>
    <template #info-icon>
      <div class="flex size-7 shrink-0 items-center justify-center rounded-xl bg-sky-500/15 text-sky-600 backdrop-blur-sm border border-sky-500/20 shadow-sm">
        <InfoIcon class="size-4" />
      </div>
    </template>
    <template #warning-icon>
      <div class="flex size-7 shrink-0 items-center justify-center rounded-xl bg-amber-500/15 text-amber-600 backdrop-blur-sm border border-amber-500/20 shadow-sm">
        <TriangleAlertIcon class="size-4" />
      </div>
    </template>
    <template #error-icon>
      <div class="flex size-7 shrink-0 items-center justify-center rounded-xl bg-rose-500/15 text-rose-600 backdrop-blur-sm border border-rose-500/20 shadow-sm">
        <OctagonXIcon class="size-4" />
      </div>
    </template>
    <template #loading-icon>
      <div class="flex size-7 shrink-0 items-center justify-center rounded-xl bg-neutral-900/10 text-neutral-900 backdrop-blur-sm border border-neutral-900/15 shadow-sm">
        <Loader2Icon class="size-4 animate-spin" />
      </div>
    </template>
    <template #close-icon>
      <XIcon class="size-3.5" />
    </template>
  </Sonner>
</template>

<style>
/* Glossy / Glassmorphism toast style */
.glossy-toast {
  background: rgba(255, 255, 255, 0.72) !important;
  backdrop-filter: blur(16px) saturate(180%) !important;
  -webkit-backdrop-filter: blur(16px) saturate(180%) !important;
  border: 1px solid rgba(255, 255, 255, 0.65) !important;
  box-shadow:
    0 10px 30px -5px rgba(0, 0, 0, 0.08),
    0 0 0 1px rgba(0, 0, 0, 0.04),
    inset 0 1px 1px 0 rgba(255, 255, 255, 0.8) !important;
}

.dark .glossy-toast {
  background: rgba(23, 23, 23, 0.75) !important;
  backdrop-filter: blur(16px) saturate(180%) !important;
  -webkit-backdrop-filter: blur(16px) saturate(180%) !important;
  border: 1px solid rgba(255, 255, 255, 0.12) !important;
  box-shadow:
    0 10px 30px -5px rgba(0, 0, 0, 0.4),
    inset 0 1px 1px 0 rgba(255, 255, 255, 0.1) !important;
  color: #f5f5f5 !important;
}

/* Variant Accents */
.glossy-toast-success {
  border-left: 3px solid #10b981 !important;
  background: linear-gradient(135deg, rgba(16, 185, 129, 0.08) 0%, rgba(255, 255, 255, 0.75) 40%) !important;
}

.glossy-toast-error {
  border-left: 3px solid #f43f5e !important;
  background: linear-gradient(135deg, rgba(244, 63, 94, 0.08) 0%, rgba(255, 255, 255, 0.75) 40%) !important;
}

.glossy-toast-warning {
  border-left: 3px solid #f59e0b !important;
  background: linear-gradient(135deg, rgba(245, 158, 11, 0.08) 0%, rgba(255, 255, 255, 0.75) 40%) !important;
}

.glossy-toast-info {
  border-left: 3px solid #0ea5e9 !important;
  background: linear-gradient(135deg, rgba(14, 165, 233, 0.08) 0%, rgba(255, 255, 255, 0.75) 40%) !important;
}
</style>