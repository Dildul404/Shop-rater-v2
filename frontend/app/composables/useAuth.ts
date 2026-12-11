import { onMounted } from 'vue'

export interface AuthUser {
  id?: number
  name: string
  email: string
  role?: string
  avatar?: string | null
  status?: string
}

interface AuthResponse {
  message: string
  user: AuthUser
}

const AUTH_STORAGE_KEY = 'shop-rater:auth-user'

export const useAuth = () => {
  const config = useRuntimeConfig()
  const user = useState<AuthUser | null>('auth-user', () => null)
  const isLoggedIn = computed(() => user.value !== null)
  const initialized = useState<boolean>('auth-user-init', () => false)

  if (import.meta.client) {
    onMounted(() => {
      if (initialized.value) return
      initialized.value = true
      try {
        const raw = localStorage.getItem(AUTH_STORAGE_KEY) ?? sessionStorage.getItem(AUTH_STORAGE_KEY)
        if (raw) {
          const parsed = JSON.parse(raw) as AuthUser
          if (parsed && parsed.email) {
            user.value = parsed
          }
        }
      } catch {
        // Ignore storage errors
      }
    })
  }

  function setAuthUser(authUser: AuthUser, remember = true) {
    user.value = authUser
    if (import.meta.client) {
      try {
        const serialized = JSON.stringify(authUser)
        if (remember) {
          localStorage.setItem(AUTH_STORAGE_KEY, serialized)
          sessionStorage.removeItem(AUTH_STORAGE_KEY)
        } else {
          sessionStorage.setItem(AUTH_STORAGE_KEY, serialized)
          localStorage.removeItem(AUTH_STORAGE_KEY)
        }
      } catch {
        // Ignore storage errors
      }
    }
  }

  async function login(email: string, password: string, rememberMe = true): Promise<AuthResponse> {
    const res = await $fetch<AuthResponse>(`${config.public.apiBase}/api/auth/login`, {
      method: 'POST',
      body: { email: email.trim(), password },
    })
    setAuthUser(res.user, rememberMe)
    return res
  }

  async function register(email: string, password: string, name?: string): Promise<AuthResponse> {
    const res = await $fetch<AuthResponse>(`${config.public.apiBase}/api/auth/register`, {
      method: 'POST',
      body: { email: email.trim(), password, name: name?.trim() || undefined },
    })
    setAuthUser(res.user)
    return res
  }

  function logout() {
    user.value = null
    if (import.meta.client) {
      try {
        localStorage.removeItem(AUTH_STORAGE_KEY)
        sessionStorage.removeItem(AUTH_STORAGE_KEY)
      } catch {
        // Ignore storage errors
      }
    }
  }

  /**
   * Memeriksa apakah user sudah login sebelum melakukan interaksi rating.
   * Mengembalikan `true` jika sudah login, atau langsung redirect ke `/login` dan mengembalikan `false`.
   */
  function requireAuthForRating(): boolean {
    if (isLoggedIn.value) return true

    navigateTo('/login')
    return false
  }

  return {
    user,
    isLoggedIn,
    login,
    register,
    logout,
    requireAuthForRating,
  }
}
