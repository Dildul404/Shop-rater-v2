import { onMounted } from 'vue'

export interface AuthUser {
  name: string
  email: string
  avatar?: string | null
}

const AUTH_STORAGE_KEY = 'shop-rater:auth-user'

export const useAuth = () => {
  const user = useState<AuthUser | null>('auth-user', () => null)
  const isLoggedIn = computed(() => user.value !== null)
  const initialized = useState<boolean>('auth-user-init', () => false)

  if (import.meta.client) {
    onMounted(() => {
      if (initialized.value) return
      initialized.value = true
      try {
        const raw = localStorage.getItem(AUTH_STORAGE_KEY)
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

  function login(email: string, name?: string) {
    const fallbackName = email.split('@')[0] || 'User'
    const authUser: AuthUser = {
      name: name?.trim() || fallbackName,
      email: email.trim(),
      avatar: null,
    }
    user.value = authUser
    if (import.meta.client) {
      try {
        localStorage.setItem(AUTH_STORAGE_KEY, JSON.stringify(authUser))
      } catch {
        // Ignore storage errors
      }
    }
  }

  function logout() {
    user.value = null
    if (import.meta.client) {
      try {
        localStorage.removeItem(AUTH_STORAGE_KEY)
      } catch {
        // Ignore storage errors
      }
    }
  }

  return {
    user,
    isLoggedIn,
    login,
    logout,
  }
}
