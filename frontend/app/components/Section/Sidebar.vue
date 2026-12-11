<script setup lang="ts">
import {
  Sidebar,
  SidebarContent,
  SidebarFooter,
  SidebarGroup,
  SidebarGroupContent,
  SidebarGroupLabel,
  SidebarHeader,
  SidebarMenu,
  SidebarMenuButton,
  SidebarMenuItem,
  SidebarRail,
} from '@/components/ui/sidebar'
import {
  PopoverContent,
  PopoverPortal,
  PopoverRoot,
  PopoverTrigger,
} from 'reka-ui'
import {
  GalleryVerticalEnd,
  Home,
  Upload,
  Store,
  Search,
  Heart,
  User,
  LogIn,
  LogOut,
  Check,
  ChevronsUpDown,
} from 'lucide-vue-next'

const route = useRoute()
const { user, rememberedAccounts, isLoggedIn, switchAccount, logout } = useAuth()
const popoverOpen = ref(false)

function handleSwitch(email: string) {
  switchAccount(email)
  popoverOpen.value = false
}

function handleLogout() {
  logout()
  popoverOpen.value = false
}
</script>

<template>
  <Sidebar collapsible="icon" v-bind="$attrs">
    <SidebarHeader>
      <SidebarMenu>
        <SidebarMenuItem>
          <SidebarMenuButton size="lg">
            <div class="flex aspect-square size-8 items-center justify-center rounded-lg bg-sidebar-primary text-sidebar-primary-foreground">
              <GalleryVerticalEnd class="size-4" />
            </div>
            <div class="grid flex-1 text-left text-sm leading-tight">
              <span class="truncate font-semibold">Shop Rater</span>
              <span class="truncate text-xs">Platform</span>
            </div>
          </SidebarMenuButton>
        </SidebarMenuItem>
      </SidebarMenu>
    </SidebarHeader>

    <SidebarContent>
      <SidebarGroup>
        <SidebarGroupLabel>Platform</SidebarGroupLabel>
        <SidebarGroupContent>
          <SidebarMenu>
            <SidebarMenuItem>
              <SidebarMenuButton as-child tooltip="Home" :is-active="route.path === '/'">
                <NuxtLink to="/">
                  <Home />
                  <span>Home</span>
                </NuxtLink>
              </SidebarMenuButton>
            </SidebarMenuItem>
            <SidebarMenuItem>
              <SidebarMenuButton as-child tooltip="Upload Shop" :is-active="route.path === '/upload-shop'">
                <NuxtLink to="/upload-shop">
                  <Upload />
                  <span>Upload Shop</span>
                </NuxtLink>
              </SidebarMenuButton>
            </SidebarMenuItem>
            <SidebarMenuItem>
              <SidebarMenuButton as-child tooltip="Shop Detail" :is-active="route.path.startsWith('/shop-detail')">
                <NuxtLink to="/shop-detail">
                  <Store />
                  <span>Shop Detail</span>
                </NuxtLink>
              </SidebarMenuButton>
            </SidebarMenuItem>
            <SidebarMenuItem>
              <SidebarMenuButton as-child tooltip="Explore Shops" :is-active="route.path === '/explore'">
                <NuxtLink to="/explore">
                  <Search />
                  <span>Explore Shop</span>
                </NuxtLink>
              </SidebarMenuButton>
            </SidebarMenuItem>
            <SidebarMenuItem>
              <SidebarMenuButton as-child tooltip="Favorite Shops" :is-active="route.path === '/favorites'">
                <NuxtLink to="/favorites">
                  <Heart />
                  <span>Favorite Shops</span>
                </NuxtLink>
              </SidebarMenuButton>
            </SidebarMenuItem>
          </SidebarMenu>
        </SidebarGroupContent>
      </SidebarGroup>
    </SidebarContent>

    <SidebarFooter>
      <SidebarMenu>
        <SidebarMenuItem>
          <PopoverRoot v-model:open="popoverOpen">
            <PopoverTrigger as-child>
              <SidebarMenuButton
                size="lg"
                :tooltip="isLoggedIn ? (user?.name ?? 'User') : 'Account'"
              >
                <div class="flex aspect-square size-8 shrink-0 items-center justify-center overflow-hidden rounded-lg bg-sidebar-accent text-sidebar-accent-foreground">
                  <img
                    v-if="user?.avatar"
                    :src="user.avatar"
                    :alt="user.name"
                    class="size-full object-cover"
                  />
                  <User v-else class="size-4" />
                </div>
                <div class="grid flex-1 text-left text-sm leading-tight">
                  <span class="truncate font-semibold">
                    {{ isLoggedIn ? user?.name : 'Guest' }}
                  </span>
                  <span class="truncate text-xs text-muted-foreground">
                    {{ isLoggedIn ? user?.email : 'Sign in to account' }}
                  </span>
                </div>
                <ChevronsUpDown class="ml-auto size-4 shrink-0 text-muted-foreground" />
              </SidebarMenuButton>
            </PopoverTrigger>

            <PopoverPortal>
              <PopoverContent
                side="right"
                align="end"
                :side-offset="8"
                class="z-50 w-60 rounded-xl border border-neutral-200 bg-white p-1.5 shadow-lg outline-none"
              >
                <!-- Switch Account (Remembered Emails) -->
                <template v-if="rememberedAccounts.length > 0">
                  <div class="px-2 py-1.5 text-xs font-medium text-neutral-500">
                    Switch Account
                  </div>
                  <div class="max-h-40 space-y-0.5 overflow-y-auto">
                    <button
                      v-for="acc in rememberedAccounts"
                      :key="acc.email"
                      type="button"
                      class="flex w-full items-center gap-2 rounded-lg px-2 py-1.5 text-left text-sm transition hover:bg-neutral-100"
                      @click="handleSwitch(acc.email)"
                    >
                      <div class="flex size-6 shrink-0 items-center justify-center overflow-hidden rounded-md bg-neutral-100 text-neutral-700">
                        <img
                          v-if="acc.avatar"
                          :src="acc.avatar"
                          :alt="acc.name"
                          class="size-full object-cover"
                        />
                        <User v-else class="size-3.5" />
                      </div>
                      <div class="min-w-0 flex-1">
                        <p class="truncate text-xs font-medium text-neutral-900">{{ acc.name }}</p>
                        <p class="truncate text-[11px] text-neutral-500">{{ acc.email }}</p>
                      </div>
                      <Check
                        v-if="isLoggedIn && user?.email.toLowerCase() === acc.email.toLowerCase()"
                        class="size-3.5 shrink-0 text-neutral-900"
                      />
                    </button>
                  </div>
                  <div class="my-1.5 h-px bg-neutral-200" />
                </template>

                <!-- Login (saat belum login) -->
                <NuxtLink
                  v-if="!isLoggedIn"
                  to="/login"
                  class="flex w-full items-center gap-2 rounded-lg px-2 py-1.5 text-sm font-medium text-neutral-800 transition hover:bg-neutral-100"
                  @click="popoverOpen = false"
                >
                  <LogIn class="size-4" />
                  <span>Login</span>
                </NuxtLink>

                <!-- Logout (saat sudah login) -->
                <button
                  v-else
                  type="button"
                  class="flex w-full items-center gap-2 rounded-lg px-2 py-1.5 text-sm font-medium text-rose-600 transition hover:bg-rose-50"
                  @click="handleLogout"
                >
                  <LogOut class="size-4" />
                  <span>Logout</span>
                </button>
              </PopoverContent>
            </PopoverPortal>
          </PopoverRoot>
        </SidebarMenuItem>
      </SidebarMenu>
    </SidebarFooter>
    <SidebarRail />
  </Sidebar>
</template>
