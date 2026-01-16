import { defineStore } from 'pinia'
import { supabase } from '../lib/supabase'
import { ref } from 'vue'
import { useRouter } from 'vue-router'

export const useAuthStore = defineStore('auth', () => {
    const user = ref(null)
    const profile = ref(null)
    const loading = ref(true)
    const router = useRouter()

    async function loadUser() {
        loading.value = true
        const { data: { session } } = await supabase.auth.getSession()
        if (session) {
            user.value = session.user
            await fetchProfile()
        }
        loading.value = false

        supabase.auth.onAuthStateChange(async (_event, session) => {
            user.value = session?.user || null
            if (user.value) await fetchProfile()
            else profile.value = null
        })
    }

    async function fetchProfile() {
        if (!user.value) return
        const { data, error } = await supabase
            .from('profiles')
            .select('*')
            .eq('id', user.value.id)
            .single()

        if (data) profile.value = data
    }

    async function signIn(email, password) {
        const { data, error } = await supabase.auth.signInWithPassword({ email, password })
        if (error) throw error
        if (data.user) {
            user.value = data.user
            await fetchProfile()
        }
    }

    async function signUp(email, password, fullName) {
        const { data, error } = await supabase.auth.signUp({
            email,
            password,
            options: {
                data: { full_name: fullName }
            }
        })
        if (error) throw error
        if (data.user) {
            user.value = data.user
            // Profile trigger handles creation, but we might want to fetch if session exists
        }
    }

    async function signOut() {
        await supabase.auth.signOut()
        user.value = null
        profile.value = null
        // window.location.href = '/' // Simple redirect
    }

    return { user, profile, loading, loadUser, signIn, signUp, signOut }
})
