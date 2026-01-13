<script setup>
import { ref } from 'vue';
import { useRouter } from 'vue-router';

const router = useRouter()
const certId = ref('')

function verify() {
  if(certId.value) router.push(`/verify/${certId.value}`)
}
</script>

<template>
  <div class="flex flex-col min-h-screen">
    <header class="flex justify-between items-center p-6 bg-white shadow-sm">
      <div class="text-2xl font-bold text-primary">CertVerify</div>
      <nav>
        <router-link to="/login" class="text-slate-600 hover:text-primary font-medium">Login / Sign Up</router-link>
      </nav>
    </header>

    <main class="flex-grow flex flex-col items-center justify-center p-6 text-center">
      <h1 class="text-5xl font-extrabold text-slate-900 mb-6">Verify Your Credentials</h1>
      <p class="text-xl text-slate-600 mb-10 max-w-2xl">The most trusted platform for issuing and verifying digital certificates. Fast, secure, and immutable.</p>
      
      <div class="w-full max-w-md flex gap-2">
        <input v-model="certId" type="text" placeholder="Enter Credential ID" class="flex-grow p-4 border border-slate-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-primary shadow-sm" />
        <button @click="verify" class="bg-primary text-white px-6 py-4 rounded-lg font-bold hover:bg-blue-600 transition shadow-md">Verify</button>
      </div>
    </main>

    <footer class="p-6 text-center text-slate-400">
      &copy; 2026 CertVerify SaaS.
    </footer>
  </div>
</template>
