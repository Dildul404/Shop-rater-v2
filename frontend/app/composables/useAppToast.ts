import { toast } from 'vue-sonner'

export interface ToastOptions {
  description?: string
  duration?: number
  action?: {
    label: string
    onClick: () => void
  }
}

/**
 * Utilitas notifikasi toast (Sonner) dengan helper berbagai kondisi
 */
export const appToast = {
  /**
   * Menampilkan toast sukses (misal: upload/simpan berhasil)
   */
  success(message: string, options?: ToastOptions) {
    return toast.success(message, {
      description: options?.description,
      duration: options?.duration ?? 4000,
      action: options?.action,
    })
  },

  /**
   * Menampilkan toast error (misal: gagal upload, network error, server 500)
   */
  error(message: string, options?: ToastOptions) {
    return toast.error(message, {
      description: options?.description,
      duration: options?.duration ?? 5000,
      action: options?.action,
    })
  },

  /**
   * Menampilkan toast peringatan (misal: input wajib masih kosong / belum lengkap)
   */
  warning(message: string, options?: ToastOptions) {
    return toast.warning(message, {
      description: options?.description,
      duration: options?.duration ?? 4500,
      action: options?.action,
    })
  },

  /**
   * Menampilkan toast info
   */
  info(message: string, options?: ToastOptions) {
    return toast.info(message, {
      description: options?.description,
      duration: options?.duration ?? 4000,
      action: options?.action,
    })
  },

  /**
   * Menampilkan toast loading yang dapat di-dismiss atau di-update
   */
  loading(message: string, options?: ToastOptions) {
    return toast.loading(message, {
      description: options?.description,
      duration: options?.duration,
    })
  },

  /**
   * Menangani Promise dengan toast state otomatis (loading -> success / error)
   */
  promise<T>(
    promise: Promise<T> | (() => Promise<T>),
    data: {
      loading: string
      success: string | ((result: T) => string)
      error: string | ((err: any) => string)
      description?: string | ((data: any) => string)
    },
  ) {
    return toast.promise(promise, data)
  },

  /**
   * Tutup toast berdasarkan ID atau tutup semua
   */
  dismiss(id?: string | number) {
    toast.dismiss(id)
  },
}

export const useAppToast = () => appToast
