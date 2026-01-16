<script setup>
import { useAuthStore } from '../stores/auth';
import { useRouter, useRoute } from 'vue-router';
import { computed, ref, onMounted } from 'vue';
import { supabase } from '../lib/supabase';
import { LayoutDashboard, FileBadge, FileText, Settings, LogOut, ShieldCheck, Menu, X } from 'lucide-vue-next';

const auth = useAuthStore()
const router = useRouter()
const route = useRoute()
const isSidebarOpen = ref(false)

const isOrgOwner = ref(false)

const navItems = computed(() => {
  if (isOrgOwner.value) {
    return [
      { name: 'Overview', path: '/dashboard', icon: LayoutDashboard },
      { name: 'Certificates', path: '/dashboard/certificates', icon: FileBadge },
      { name: 'Templates', path: '/dashboard/templates', icon: FileText },
      { name: 'Organization', path: '/dashboard/settings', icon: ShieldCheck },
    ]
  } else {
    // User View
    return [
      { name: 'My Certificates', path: '/dashboard', icon: FileBadge },
    ]
  }
})

onMounted(async () => {
  // Check if user owns an org
  if (auth.user) {
    const { data } = await supabase.from('organizations').select('id').eq('owner_id', auth.user.id).single()
    isOrgOwner.value = !!data
  }
})

const currentPath = computed(() => route.path)

async function logout() {
  await auth.signOut()
  router.push('/')
}
</script>

<template>
  <div class="min-h-screen flex bg-gray-50 relative">
    
    <!-- Mobile Overlay -->
    <div 
        v-if="isSidebarOpen" 
        @click="isSidebarOpen = false"
        class="fixed inset-0 bg-black/50 z-20 lg:hidden"
    ></div>

    <!-- Sidebar -->
    <aside 
        class="fixed lg:static inset-y-0 left-0 w-64 bg-slate-900 text-white flex flex-col shadow-xl z-30 transition-transform duration-300 lg:translate-x-0"
        :class="isSidebarOpen ? 'translate-x-0' : '-translate-x-full'"
    >
      <div class="p-6 border-b border-slate-800 flex justify-between items-center">
        <h2 class="text-2xl font-bold flex items-center gap-2">
          <FileBadge class="text-blue-500" /> CertVerify
        </h2>
        <button @click="isSidebarOpen = false" class="lg:hidden text-slate-400 hover:text-white">
            <X class="w-6 h-6" />
        </button>
      </div>
      
      <nav class="flex-1 p-4 flex flex-col gap-2">
        <router-link 
          v-for="item in navItems" 
          :key="item.path" 
          :to="item.path"
          @click="isSidebarOpen = false"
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
        <header class="h-16 bg-white shadow-sm flex items-center justify-between px-4 lg:px-8 z-10">
           <div class="flex items-center gap-4">
               <button @click="isSidebarOpen = true" class="lg:hidden text-slate-500 hover:text-slate-700">
                   <Menu class="w-6 h-6" />
               </button>
               <div class="text-slate-500 text-sm hidden sm:block">Organization Dashboard</div>
           </div>
           
           <div class="flex items-center gap-4">
              <span class="font-bold text-slate-700 hidden sm:block">{{ auth.profile?.full_name || auth.user?.email }}</span>
              <div class="w-8 h-8 bg-blue-100 rounded-full flex items-center justify-center text-blue-600 font-bold">
                 {{ (auth.profile?.full_name?.[0] || auth.user?.email?.[0] || 'U').toUpperCase() }}
              </div>
           </div>
        </header>

        <main class="flex-1 overflow-y-auto p-4 lg:p-8">
            <router-view />
        </main>
    </div>
  </div>
</template>
