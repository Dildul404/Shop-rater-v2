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
  GalleryVerticalEnd,
  Home,
  Upload,
  Store,
  Search,
  Heart,
  User,
} from 'lucide-vue-next'

const route = useRoute()
const { user, isLoggedIn } = useAuth()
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
          <SidebarMenuButton
            size="lg"
            as-child
            :tooltip="isLoggedIn ? (user?.name ?? 'User') : 'Login'"
          >
            <NuxtLink to="/login">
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
            </NuxtLink>
          </SidebarMenuButton>
        </SidebarMenuItem>
      </SidebarMenu>
    </SidebarFooter>
    <SidebarRail />
  </Sidebar>
</template>
