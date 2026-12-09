import type { ShopRating } from '~/types/shop'

export interface ShopReview {
  id: string
  shopId: string
  userName: string
  userAvatar?: string | null
  rating: number
  title?: string
  comment: string
  photos: string[]
  createdAt: string
}

export interface AddReviewPayload {
  userName: string
  userAvatar?: string | null
  rating: number
  title?: string
  comment: string
  photos?: string[]
}

export const useShopReviews = () => {
  const reviewsByShop = useState<Record<string, ShopReview[]>>(
    'shop-reviews-map',
    () => ({}),
  )

  function ensureInitialized(shopId: string | number, initialRating?: ShopRating | null) {
    const key = String(shopId)
    if (reviewsByShop.value[key]) return

    if (initialRating && initialRating.totalReviews > 0) {
      const seededRating = Math.min(5, Math.max(1, Math.round(initialRating.average || 5)))
      reviewsByShop.value[key] = [
        {
          id: `seed-${key}-1`,
          shopId: key,
          userName: 'Nadia Pratama',
          userAvatar: null,
          rating: seededRating,
          title: 'Great atmosphere and quality',
          comment:
            'Tempatnya nyaman, pelayanannya ramah, dan kualitas produknya sangat memuaskan.',
          photos: [],
          createdAt: '2026-12-01T10:00:00.000Z',
        },
      ]
    } else {
      reviewsByShop.value[key] = []
    }
  }

  function getReviews(shopId: string | number, initialRating?: ShopRating | null): ShopReview[] {
    ensureInitialized(shopId, initialRating)
    return reviewsByShop.value[String(shopId)] ?? []
  }

  function getRatingStats(
    shopId: string | number,
    initialRating?: ShopRating | null,
  ): { average: number; total: number } {
    const list = getReviews(shopId, initialRating)
    if (list.length === 0) {
      return { average: 0, total: 0 }
    }
    const sum = list.reduce((acc, item) => acc + item.rating, 0)
    return {
      average: Number((sum / list.length).toFixed(1)),
      total: list.length,
    }
  }

  function addReview(
    shopId: string | number,
    payload: AddReviewPayload,
    initialRating?: ShopRating | null,
  ): ShopReview {
    ensureInitialized(shopId, initialRating)
    const key = String(shopId)
    const newReview: ShopReview = {
      id: `rev-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`,
      shopId: key,
      userName: payload.userName.trim() || 'Anonymous',
      userAvatar: payload.userAvatar ?? null,
      rating: payload.rating,
      title: payload.title?.trim() || undefined,
      comment: payload.comment.trim(),
      photos: payload.photos ?? [],
      createdAt: new Date().toISOString(),
    }

    reviewsByShop.value[key] = [newReview, ...(reviewsByShop.value[key] ?? [])]
    return newReview
  }

  return {
    reviewsByShop,
    getReviews,
    getRatingStats,
    addReview,
  }
}
