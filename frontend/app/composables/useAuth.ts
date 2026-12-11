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
const REMEMBERED_ACCOUNTS_KEY = 'shop-rater:remembered-accounts'

export const useAuth = () => {
  const config = useRuntimeConfig()
  const user = useState<AuthUser | null>('auth-user', () => null)
  const rememberedAccounts = useState<AuthUser[]>('auth-remembered-accounts', () => [])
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
        const rawAccounts = localStorage.getItem(REMEMBERED_ACCOUNTS_KEY)
        if (rawAccounts) {
          const parsedAccounts = JSON.parse(rawAccounts) as AuthUser[]
          if (Array.isArray(parsedAccounts)) {
            rememberedAccounts.value = parsedAccounts.filter((a) => a && a.email)
          }
        }
      } catch {
        // Ignore storage errors
      }
    })
  }

  function saveRememberedAccount(authUser: AuthUser) {
    const filtered = rememberedAccounts.value.filter(
      (a) => a.email.toLowerCase() !== authUser.email.toLowerCase(),
    )
    rememberedAccounts.value = [authUser, ...filtered]
    if (import.meta.client) {
      try {
        localStorage.setItem(REMEMBERED_ACCOUNTS_KEY, JSON.stringify(rememberedAccounts.value))
      } catch {
        // Ignore storage errors
      }
    }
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
    if (rememberMe) {
      saveRememberedAccount(res.user)
    }
    return res
  }

  function switchAccount(email: string): boolean {
    const target = rememberedAccounts.value.find(
      (a) => a.email.toLowerCase() === email.toLowerCase(),
    )
    if (!target) return false
    setAuthUser(target, true)
    return true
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
    rememberedAccounts,
    isLoggedIn,
    login,
    register,
    switchAccount,
    logout,
    requireAuthForRating,
  }
}
