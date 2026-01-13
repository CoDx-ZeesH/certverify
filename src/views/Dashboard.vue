<script setup>
import { useAuthStore } from '../stores/auth';
import { useRouter, useRoute } from 'vue-router';
import { computed } from 'vue';
import { LayoutDashboard, FileBadge, FileText, Settings, LogOut, ShieldCheck } from 'lucide-vue-next';

const auth = useAuthStore()
const router = useRouter()
const route = useRoute()

const navItems = [
  { name: 'Overview', path: '/dashboard', icon: LayoutDashboard },
  { name: 'Certificates', path: '/dashboard/certificates', icon: FileBadge },
  { name: 'Templates', path: '/dashboard/templates', icon: FileText },
  { name: 'Organization', path: '/dashboard/settings', icon: ShieldCheck },
]

const currentPath = computed(() => route.path)

async function logout() {
  await auth.signOut()
  router.push('/')
}
</script>

<template>
  <div class="min-h-screen flex bg-gray-50">
    <!-- Sidebar -->
    <aside class="w-64 bg-slate-900 text-white flex flex-col shadow-xl z-10">
      <div class="p-6 border-b border-slate-800">
        <h2 class="text-2xl font-bold flex items-center gap-2">
          <FileBadge class="text-blue-500" /> CertVerify
        </h2>
      </div>
      
      <nav class="flex-1 p-4 flex flex-col gap-2">
        <router-link 
          v-for="item in navItems" 
          :key="item.path" 
          :to="item.path"
          class="flex items-center gap-3 px-4 py-3 rounded-lg text-slate-300 font-medium transition hover:bg-slate-800 hover:text-white"
          :class="{ 'bg-blue-600 text-white shadow-md': currentPath === item.path || (item.path !== '/dashboard' && currentPath.startsWith(item.path)) }"
        >
          <component :is="item.icon" class="w-5 h-5" />
          {{ item.name }}
        </router-link>
      </nav>

      <div class="p-4 border-t border-slate-800">
        <button @click="logout" class="flex items-center gap-3 px-4 py-3 w-full text-slate-400 hover:text-white hover:bg-slate-800 rounded-lg transition">
          <LogOut class="w-5 h-5" />
          Logout
        </button>
      </div>
    </aside>

    <!-- Main Content -->
    <div class="flex-1 flex flex-col h-screen overflow-hidden">
        <!-- Topbar -->
        <header class="h-16 bg-white shadow-sm flex items-center justify-between px-8 z-0">
           <div class="text-slate-500 text-sm">Organization Dashboard</div>
           <div class="flex items-center gap-4">
              <span class="font-bold text-slate-700">{{ auth.profile?.full_name || auth.user?.email }}</span>
              <div class="w-8 h-8 bg-blue-100 rounded-full flex items-center justify-center text-blue-600 font-bold">
                 {{ (auth.profile?.full_name?.[0] || auth.user?.email?.[0] || 'U').toUpperCase() }}
              </div>
           </div>
        </header>

        <main class="flex-1 overflow-y-auto p-8">
            <router-view />
        </main>
    </div>
  </div>
</template>
