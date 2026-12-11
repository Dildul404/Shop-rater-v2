<script setup lang="ts">
import { ref } from 'vue'
import { toast } from 'vue-sonner'
import {
  GalleryVerticalEnd,
  Mail,
  Lock,
  Eye,
  EyeOff,
  Loader2,
} from 'lucide-vue-next'

const email = ref('')
const password = ref('')
const showPassword = ref(false)
const isSubmitting = ref(false)
const errorMessage = ref('')

const togglePasswordVisibility = () => {
  showPassword.value = !showPassword.value
}

const { register } = useAuth()

const handleRegister = async () => {
  errorMessage.value = ''

  if (!email.value.trim() || !password.value.trim()) {
    errorMessage.value = 'Email dan password wajib diisi.'
    return
  }

  isSubmitting.value = true

  try {
    const res = await register(email.value, password.value)
    toast.success('Account created successfully', {
      description: `Welcome, ${res.user.name}`,
    })
    await navigateTo('/')
  } catch (err: any) {
    const msg = err?.data?.error || err?.message || 'Gagal membuat akun.'
    errorMessage.value = msg
    toast.error('Registrasi gagal', { description: msg })
  } finally {
    isSubmitting.value = false
  }
}
</script>

<template>
  <div
    class="mx-auto flex w-full flex-col gap-6 rounded-xl border border-neutral-200 bg-white p-6 shadow-sm sm:p-8"
    style="max-width: 26rem"
  >
    <!-- Brand Logo & Name -->
    <div class="flex items-center gap-3">
      <div class="flex size-9 items-center justify-center rounded-lg bg-neutral-900 text-white">
        <GalleryVerticalEnd class="size-4" />
      </div>
      <div class="flex flex-col gap-0.5 leading-tight">
        <span class="text-sm font-semibold tracking-tight text-neutral-900">
          Shop Rater
        </span>
        <span class="text-xs text-neutral-500">
          Platform
        </span>
      </div>
    </div>

    <!-- Heading & Description -->
    <div class="flex flex-col gap-2">
      <h1 class="text-2xl font-semibold tracking-tight text-neutral-900">
        Create an Account
      </h1>
      <p class="text-sm text-neutral-500">
        Sign up to start exploring and reviewing shops.
      </p>
    </div>

    <!-- Validation Feedback (Local UI Only) -->
    <div
      v-if="errorMessage"
      role="alert"
      class="rounded-lg border border-neutral-300 bg-neutral-50 px-3.5 py-2.5 text-xs font-medium text-neutral-800"
    >
      {{ errorMessage }}
    </div>

    <!-- Register Form -->
    <form class="flex flex-col gap-5" @submit.prevent="handleRegister">
      <!-- Email Input -->
      <div class="flex flex-col gap-2">
        <label
          for="register-email"
          class="block text-sm font-medium text-neutral-800"
        >
          Email
        </label>
        <div class="relative">
          <Mail
            class="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-neutral-400"
          />
          <input
            id="register-email"
            v-model="email"
            type="email"
            autocomplete="email"
            placeholder="name@example.com"
            class="w-full rounded-lg border border-neutral-200 bg-white py-2.5 pl-9 pr-3 text-sm text-neutral-900 placeholder:text-neutral-400 transition focus:border-neutral-900 focus:outline-none focus:ring-1 focus:ring-neutral-900"
          />
        </div>
      </div>

      <!-- Password Input -->
      <div class="flex flex-col gap-2">
        <label
          for="register-password"
          class="block text-sm font-medium text-neutral-800"
        >
          Password
        </label>
        <div class="relative">
          <Lock
            class="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-neutral-400"
          />
          <input
            id="register-password"
            v-model="password"
            :type="showPassword ? 'text' : 'password'"
            autocomplete="new-password"
            placeholder="Create a password"
            class="w-full rounded-lg border border-neutral-200 bg-white py-2.5 pl-9 pr-10 text-sm text-neutral-900 placeholder:text-neutral-400 transition focus:border-neutral-900 focus:outline-none focus:ring-1 focus:ring-neutral-900"
          />
          <button
            type="button"
            :aria-label="showPassword ? 'Hide password' : 'Show password'"
            class="absolute top-1/2 -translate-y-1/2 rounded-md p-1 text-neutral-400 transition hover:text-neutral-700 focus:outline-none focus:ring-1 focus:ring-neutral-400"
            style="right: 0.625rem"
            @click="togglePasswordVisibility"
          >
            <EyeOff v-if="showPassword" class="size-4" />
            <Eye v-else class="size-4" />
          </button>
        </div>
      </div>

      <!-- Register Button -->
      <button
        type="submit"
        :disabled="isSubmitting"
        class="inline-flex w-full items-center justify-center gap-2 rounded-lg bg-neutral-900 px-4 py-2.5 text-sm font-semibold text-white transition hover:bg-neutral-800 focus:outline-none focus:ring-2 focus:ring-neutral-900 focus:ring-offset-2 disabled:pointer-events-none disabled:opacity-60"
      >
        <Loader2 v-if="isSubmitting" class="size-4 animate-spin" />
        <span>{{ isSubmitting ? 'Creating account...' : 'Sign up' }}</span>
      </button>
    </form>

    <!-- Footer -->
    <p class="text-center text-sm text-neutral-500">
      Already have an account?
      <NuxtLink
        to="/login"
        class="font-medium text-neutral-900 underline-offset-4 transition hover:underline"
      >
        Sign in
      </NuxtLink>
    </p>
  </div>
</template>
