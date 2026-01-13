<script setup>
import { onMounted } from 'vue';
import { useAuthStore } from './stores/auth';

const auth = useAuthStore()

onMounted(() => {
  auth.loadUser()
})
</script>

<template>
  <div class="min-h-screen bg-gray-50 text-slate-900 font-sans">
    <router-view />
  </div>
</template>
