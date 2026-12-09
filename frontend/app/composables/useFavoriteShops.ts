import { onMounted, watch } from 'vue'

const STORAGE_KEY = 'shop-rater:favorite-shops'

export const useFavoriteShops = () => {
  const favoriteIds = useState<string[]>('favorite-shop-ids', () => [])
  const initialized = useState<boolean>('favorite-shop-ids-init', () => false)

  if (import.meta.client) {
    onMounted(() => {
      if (initialized.value) return
      initialized.value = true
      try {
        const raw = localStorage.getItem(STORAGE_KEY)
        if (raw) {
          const parsed = JSON.parse(raw)
          if (Array.isArray(parsed)) {
            favoriteIds.value = parsed.map((id) => String(id))
          }
        }
      } catch {
        // Ignore storage read errors
      }
    })

    watch(
      favoriteIds,
      (ids) => {
        if (!initialized.value) return
        try {
          localStorage.setItem(STORAGE_KEY, JSON.stringify(ids))
        } catch {
          // Ignore storage write errors
        }
      },
      { deep: true },
    )
  }

  function isFavorite(shopId: string | number): boolean {
    return favoriteIds.value.includes(String(shopId))
  }

  function addFavorite(shopId: string | number): void {
    const key = String(shopId)
    if (!favoriteIds.value.includes(key)) {
      favoriteIds.value = [...favoriteIds.value, key]
    }
  }

  function removeFavorite(shopId: string | number): void {
    const key = String(shopId)
    favoriteIds.value = favoriteIds.value.filter((id) => id !== key)
  }

  function toggleFavorite(shopId: string | number): void {
    if (isFavorite(shopId)) {
      removeFavorite(shopId)
    } else {
      addFavorite(shopId)
    }
  }

  return {
    favoriteIds,
    isFavorite,
    addFavorite,
    removeFavorite,
    toggleFavorite,
  }
}
