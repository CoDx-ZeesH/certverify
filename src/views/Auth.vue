<script setup>
import { ref } from 'vue'
import { useAuthStore } from '../stores/auth'
import { useRouter } from 'vue-router'

const isLogin = ref(true)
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
  <div class="min-h-screen flex items-center justify-center bg-gray-100">
    <div class="bg-white p-8 rounded-xl shadow-lg w-full max-w-md">
      <h2 class="text-3xl font-bold mb-6 text-center text-slate-800">{{ isLogin ? 'Login' : 'Create Account' }}</h2>
      
      <form @submit.prevent="submit" class="flex flex-col gap-4">
        <div v-if="!isLogin">
          <label class="block text-sm font-medium text-slate-700">Full Name</label>
          <input v-model="fullName" type="text" required class="w-full p-3 border rounded-lg focus:ring-2 focus:ring-primary" />
        </div>
        
        <div>
          <label class="block text-sm font-medium text-slate-700">Email</label>
          <input v-model="email" type="email" required class="w-full p-3 border rounded-lg focus:ring-2 focus:ring-primary" />
        </div>
        
        <div>
          <label class="block text-sm font-medium text-slate-700">Password</label>
          <input v-model="password" type="password" required class="w-full p-3 border rounded-lg focus:ring-2 focus:ring-primary" />
        </div>

        <p v-if="errorMsg" class="text-red-500 text-sm">{{ errorMsg }}</p>

        <button type="submit" class="bg-primary text-white py-3 rounded-lg font-bold hover:bg-blue-600 transition">
          {{ isLogin ? 'Sign In' : 'Sign Up' }}
        </button>
      </form>

      <p class="mt-4 text-center text-slate-600">
        {{ isLogin ? "Don't have an account?" : "Already have an account?" }}
        <button @click="isLogin = !isLogin" class="text-primary font-bold hover:underline">
          {{ isLogin ? 'Sign Up' : 'Login' }}
        </button>
      </p>
    </div>
  </div>
</template>
