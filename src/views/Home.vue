<script setup>
import { ref, onMounted, onUnmounted } from 'vue';
import { useRouter } from 'vue-router';
import { ShieldCheck, ArrowRight, MessageCircle, Twitter, Linkedin, Instagram } from 'lucide-vue-next';
import Auth from './Auth.vue'; // Importing from views folder (sibling)

const router = useRouter()
const certId = ref('')
const showLogin = ref(false)

function checkHash() {
  showLogin.value = window.location.hash === '#login'
}

onMounted(() => {
  checkHash()
  window.addEventListener('hashchange', checkHash)
})

onUnmounted(() => {
  window.removeEventListener('hashchange', checkHash)
})

function verify() {
  if(certId.value) router.push(`/verify/${certId.value}`)
}
</script>

<template>
  <div class="min-h-screen bg-black text-white font-mono flex flex-col relative overflow-hidden">
    
    <!-- Login Overlay -->
    <div v-if="showLogin" class="fixed inset-0 z-[100] bg-black animate-in fade-in duration-300">
      <Auth />
    </div>

    <!-- Grid Background -->
    <div class="absolute inset-0 z-0">
      <div class="absolute inset-0 bg-[linear-gradient(to_right,#0f2a15_1px,transparent_1px),linear-gradient(to_bottom,#0f2a15_1px,transparent_1px)] bg-[size:4rem_4rem] [mask-image:radial-gradient(ellipse_60%_50%_at_50%_50%,#000_70%,transparent_100%)] opacity-40"></div>
    </div>

    <!-- Glowing Orb Effect -->
    <div class="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[600px] h-[600px] bg-green-900/20 rounded-full blur-[120px] pointer-events-none"></div>

    <!-- Header -->
    <header class="relative z-10 flex justify-between items-center p-6 md:px-12">
      <div class="text-xl font-bold tracking-widest text-green-500 uppercase flex items-center gap-2">
        <ShieldCheck class="w-6 h-6" /> CertVerify
      </div>
<!-- Login button hidden per request -->
    </header>

    <!-- Main Content -->
    <main class="relative z-10 flex-grow flex flex-col items-center justify-center p-6 text-center">
      
      <div class="max-w-3xl animate-in fade-in zoom-in duration-700">
        <h1 class="text-5xl md:text-7xl font-bold mb-8 tracking-tighter text-transparent bg-clip-text bg-gradient-to-b from-white to-white/60">
          VERIFY YOUR <br />
          <span class="text-green-500 drop-shadow-[0_0_15px_rgba(34,197,94,0.5)]">CREDENTIALS</span>
        </h1>
        
        <p class="text-green-500/60 mb-12 text-lg max-w-xl mx-auto uppercase tracking-wide">
          // Secure Immutable Verification Protocol <span class="animate-pulse">_</span>
        </p>

        <div class="relative max-w-lg mx-auto w-full group">
          <div class="absolute -inset-1 bg-gradient-to-r from-green-600 to-green-900 rounded-lg blur opacity-25 group-hover:opacity-75 transition duration-1000 group-hover:duration-200"></div>
          
          <div class="relative flex items-center bg-black border border-green-900/50 rounded-lg overflow-hidden shadow-2xl">
             <input 
               v-model="certId" 
               @keyup.enter="verify"
               type="text" 
               placeholder="ENTER CERTIFICATE ID" 
               class="flex-grow bg-transparent text-green-400 placeholder-green-800 p-4 outline-none font-bold tracking-widest uppercase"
             />
             <button 
               @click="verify" 
               class="bg-green-600 hover:bg-green-500 text-black px-6 py-4 font-bold uppercase tracking-widest transition-colors flex items-center gap-2"
             >
               Verify <ArrowRight class="w-4 h-4" />
             </button>
          </div>
        </div>

        <!-- Decorative Code/Stats -->
        <div class="mt-20 grid grid-cols-2 md:grid-cols-4 gap-8 text-green-900/50 text-xs font-mono uppercase tracking-widest">
          <div>
            <div class="text-2xl font-bold text-green-800">256-bit</div>
            <div>Encryption</div>
          </div>
          <div>
            <div class="text-2xl font-bold text-green-800">100%</div>
            <div>Uptime</div>
          </div>
          <div>
            <div class="text-2xl font-bold text-green-800">Global</div>
            <div>Access</div>
          </div>
          <div>
            <div class="text-2xl font-bold text-green-800">Secure</div>
            <div>Ledger</div>
          </div>
        </div>

      </div>

    </main>


    <!-- Footer -->
    <footer class="relative z-10 bg-black pt-20 pb-10 overflow-hidden">
      <div class="max-w-7xl mx-auto px-6 relative z-10">
        <div class="grid grid-cols-1 md:grid-cols-12 gap-12 text-left mb-20">
          
          <!-- Brand Column -->
          <div class="md:col-span-4 space-y-6">
            <h2 class="text-2xl font-bold text-white flex items-center gap-2">
              Kanpur<span class="text-green-500">AI</span>.Space
            </h2>
            <p class="text-gray-400 text-sm leading-relaxed max-w-sm">
              The AI-powered hub for students and innovators. Discover, collaborate, and build the future — together.
            </p>
            
            <div class="flex gap-4">
              <a href="https://wa.me/+919452880889" class="text-gray-400 hover:text-white transition-colors"><MessageCircle class="w-5 h-5" /></a>
              <a href="https://x.com/kanpuraispace" class="text-gray-400 hover:text-white transition-colors"><Twitter class="w-5 h-5" /></a>
              <a href="https://linkedin.com/company/kanpuraispace" class="text-gray-400 hover:text-white transition-colors"><Linkedin class="w-5 h-5" /></a>
              <a href="https://instagram.com/kanpurai.space" class="text-gray-400 hover:text-white transition-colors"><Instagram class="w-5 h-5" /></a>
            </div>

            <!-- Loved By Developers -->
            <div class="flex items-center gap-4 pt-4">
               <div class="flex -space-x-3">
                 <img src="https://i.postimg.cc/K8PXd2zK/image.png" alt="User" class="w-10 h-10 rounded-full border-2 border-black" />
                 <img src="https://github.com/harsh98trivedi.png" alt="User" class="w-10 h-10 rounded-full border-2 border-black" />
               </div>
               <div class="text-xs text-white">
                 <div class="font-bold">Loved by</div>
                 <div class="text-gray-400">Developers <span class="text-green-500">★★★★★</span></div>
               </div>
            </div>
          </div>

          <!-- Links Columns -->
          <div class="md:col-span-2 space-y-4">
            <h3 class="font-bold text-white">Contact Us</h3>
            <ul class="space-y-3 text-sm text-gray-400">
              <li><a href="mailto:hello@kanpurai.space" class="hover:text-white transition-colors">hello@kanpurai.space</a></li>
              <li>+91 94528 80889</li>
              <li><a href="https://kanpurai.space/media-coverage" class="hover:text-white transition-colors">Media Coverage</a></li>
            </ul>
          </div>

          <div class="md:col-span-3 space-y-4">
            <h3 class="font-bold text-white">Resources</h3>
            <ul class="space-y-3 text-sm text-gray-400">
              <li><a href="https://kanpurai.space/about" class="hover:text-white transition-colors">About Us</a></li>
              <li><a href="https://kanpurai.space/community" class="hover:text-white transition-colors">Join the Community</a></li>
              <li><a href="https://kanpurai.space/events" class="hover:text-white transition-colors">Events & Workshops</a></li>
              <li><a href="https://kanpurai.space/blog" class="hover:text-white transition-colors">Blogs</a></li>
              <li><a href="https://kanpurai.space/team" class="hover:text-white transition-colors">Our Team</a></li>
            </ul>
          </div>

          <div class="md:col-span-3 space-y-4">
            <h3 class="font-bold text-white">For Students</h3>
            <ul class="space-y-3 text-sm text-gray-400">
              <li><a href="https://kanpurai.space/projects" class="hover:text-white transition-colors">Explore Projects</a></li>
              <li><a href="https://kanpurai.space/study-circles" class="hover:text-white transition-colors">Join Study Circles</a></li>
              <li><a href="https://kanpurai.space/internships" class="hover:text-white transition-colors">AI Internship Program</a></li>
              <li><a href="https://kanpurai.space/resources" class="hover:text-white transition-colors">Learning Resources</a></li>
            </ul>
          </div>
        </div>
        
        <!-- Bottom Bar -->
        <div class="border-t border-gray-900 pt-8 flex flex-col md:flex-row justify-between items-center gap-4 text-xs text-gray-500">
           <div>&copy; 2026 KanpurAI.Space. All rights reserved.</div>
           <div class="flex gap-6">
             <a href="https://kanpurai.space/privacy" class="hover:text-white transition-colors">Privacy Policy</a>
             <a href="https://kanpurai.space/terms" class="hover:text-white transition-colors">Terms of Service</a>
             <a href="https://kanpurai.space/cookies" class="hover:text-white transition-colors">Cookie Policy</a>
           </div>
        </div>
      </div>

      <!-- Giant Watermark Text -->
      <div class="absolute bottom-0 left-1/2 -translate-x-1/2 translate-y-1/3 leading-none opacity-10 pointer-events-none select-none w-full text-center overflow-hidden">
        <span class="text-[15rem] md:text-[22rem] font-black text-white tracking-tighter whitespace-nowrap">KANPURAI</span>
      </div>
    </footer>

  </div>
</template>

<style scoped>
/* Optional specific animations can go here if Tailwind isn't enough */
</style>
