import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const routes = [
    {
        path: '/',
        name: 'Home',
        component: () => import('../views/Home.vue')
    },
    {
        path: '/login',
        name: 'Login',
        redirect: '/' // Strict enforcement: /login is not a valid route anymore
    },
    {
        path: '/dashboard',
        component: () => import('../views/Dashboard.vue'),
        meta: { requiresAuth: true },
        children: [
            {
                path: '',
                name: 'Overview',
                component: () => import('../views/dashboard/Overview.vue')
            },
            {
                path: 'certificates',
                name: 'Certificates',
                component: () => import('../views/dashboard/Certificates.vue')
            },
            {
                path: 'templates',
                name: 'Templates',
                component: () => import('../views/dashboard/Templates.vue')
            },
            {
                path: 'settings',
                name: 'Settings',
                component: () => import('../views/dashboard/Settings.vue')
            }
        ]
    },
    {
        path: '/verify/:id',
        name: 'Verify',
        component: () => import('../views/Verify.vue')
    },
]

const router = createRouter({
    history: createWebHistory(),
    routes
})

router.beforeEach(async (to, from, next) => {
    const authStore = useAuthStore()
    if (authStore.loading) await authStore.loadUser()

    if (to.meta.requiresAuth && !authStore.user) {
        next('/login')
    } else {
        next()
    }
})

export default router
