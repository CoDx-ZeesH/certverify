<script setup>
import { ref } from 'vue'
import { useAuthStore } from '../stores/auth'
import { useRouter } from 'vue-router'
import { ShieldCheck } from 'lucide-vue-next';
const isLogin = ref(true) // Always login mode
const email = ref('')
const password = ref('')
const fullName = ref('')
const errorMsg = ref('')
const auth = useAuthStore()
const router = useRouter()

async function submit() {
  errorMsg.value = ''
  try {
    if (isLogin.value) {
      await auth.signIn(email.value, password.value)
    } else {
      await auth.signUp(email.value, password.value, fullName.value)
    }
    router.push('/dashboard')
  } catch (e) {
    errorMsg.value = e.message
  }
}
</script>

<template>
  <div class="min-h-screen bg-black text-white font-mono flex flex-col relative overflow-hidden items-center justify-center p-6">
    
    <!-- Grid Background -->
    <div class="absolute inset-0 z-0">
      <div class="absolute inset-0 bg-[linear-gradient(to_right,#0f2a15_1px,transparent_1px),linear-gradient(to_bottom,#0f2a15_1px,transparent_1px)] bg-[size:4rem_4rem] [mask-image:radial-gradient(ellipse_60%_50%_at_50%_50%,#000_70%,transparent_100%)] opacity-40"></div>
    </div>

    <!-- Glowing Orb Effect -->
    <div class="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[600px] h-[600px] bg-green-900/20 rounded-full blur-[120px] pointer-events-none"></div>

    <!-- Header / Logo -->
    <div class="relative z-10 mb-8 animate-in fade-in slide-in-from-top-4 duration-700">
       <router-link to="/" class="text-3xl font-bold tracking-widest text-green-500 uppercase flex items-center gap-2 drop-shadow-[0_0_10px_rgba(34,197,94,0.5)]">
           <ShieldCheck class="w-8 h-8" /> CertVerify
       </router-link>
    </div>

    <div class="relative z-10 w-full max-w-md animate-in fade-in zoom-in duration-500 delay-150">
        <!-- Glow border wrapper -->
        <div class="absolute -inset-1 bg-gradient-to-r from-green-600 to-green-900 rounded-xl blur opacity-25"></div>
        
        <div class="bg-black/80 backdrop-blur-md border border-green-900/50 p-8 rounded-xl shadow-2xl relative">
            <h2 class="text-3xl font-bold mb-8 text-center text-transparent bg-clip-text bg-gradient-to-b from-white to-white/60 tracking-tighter uppercase">
                {{ isLogin ? 'System Access' : 'New Identity' }}
            </h2>
            
            <form @submit.prevent="submit" class="flex flex-col gap-6">
                <div v-if="!isLogin" class="space-y-2">
                <label class="block text-xs font-bold text-green-500 uppercase tracking-widest">Full Name</label>
                <div class="relative group">
                    <div class="absolute -inset-0.5 bg-green-900/30 rounded blur opacity-0 group-hover:opacity-100 transition duration-500"></div>
                    <input v-model="fullName" type="text" required placeholder="JOHN DOE" class="relative w-full bg-black/50 border border-green-900 text-green-400 p-3 rounded focus:outline-none focus:border-green-500 focus:ring-1 focus:ring-green-500 placeholder-green-900/50 transition-all font-mono" />
                </div>
                </div>
                
                <div class="space-y-2">
                <label class="block text-xs font-bold text-green-500 uppercase tracking-widest">Email Address</label>
                <div class="relative group">
                    <div class="absolute -inset-0.5 bg-green-900/30 rounded blur opacity-0 group-hover:opacity-100 transition duration-500"></div>
                    <input v-model="email" type="email" required placeholder="USER@EXAMPLE.COM" class="relative w-full bg-black/50 border border-green-900 text-green-400 p-3 rounded focus:outline-none focus:border-green-500 focus:ring-1 focus:ring-green-500 placeholder-green-900/50 transition-all font-mono" />
                </div>
                </div>
                
                <div class="space-y-2">
                <label class="block text-xs font-bold text-green-500 uppercase tracking-widest">Password</label>
                <div class="relative group">
                    <div class="absolute -inset-0.5 bg-green-900/30 rounded blur opacity-0 group-hover:opacity-100 transition duration-500"></div>
                    <input v-model="password" type="password" required placeholder="••••••••" class="relative w-full bg-black/50 border border-green-900 text-green-400 p-3 rounded focus:outline-none focus:border-green-500 focus:ring-1 focus:ring-green-500 placeholder-green-900/50 transition-all font-mono" />
                </div>
                </div>

                <p v-if="errorMsg" class="text-red-500 text-xs border border-red-900/50 bg-red-900/10 p-2 rounded text-center font-bold tracking-wide">{{ errorMsg }}</p>

                <button type="submit" class="mt-4 bg-green-600 hover:bg-green-500 text-black py-4 rounded font-bold uppercase tracking-widest transition-all hover:scale-[1.02] active:scale-[0.98] shadow-[0_0_20px_rgba(22,163,74,0.3)] hover:shadow-[0_0_30px_rgba(22,163,74,0.5)]">
                {{ isLogin ? 'Authenticate' : 'Initialize' }}
                </button>
            </form>

<!-- Signup disabled per request -->
        </div>
    </div>
  </div>
</template>
