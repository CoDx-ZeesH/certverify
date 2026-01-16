<script setup>
import { ref, onMounted } from 'vue';
import { supabase } from '../../lib/supabase';
import { useAuthStore } from '../../stores/auth';

const auth = useAuthStore()
const loading = ref(true)
const isOrgOwner = ref(false)
const userCertificates = ref([])

const stats = ref({
  certificates: 0,
  templates: 0
})

onMounted(async () => {
  try {
    // 1. Check if User is an Org Owner
    if (!auth.user) return
    const { data: org } = await supabase.from('organizations').select('id').eq('owner_id', auth.user.id).single()
    
    if (org) {
      isOrgOwner.value = true
      // --- OWNER LOGIC ---
      // Count templates
      const { count: templateCount, error: tmplError } = await supabase
        .from('certificate_templates')
        .select('*', { count: 'exact', head: true })
        .eq('org_id', org.id)
      
      if (!tmplError) stats.value.templates = templateCount

      // Count certificates
      const { data: tmpls } = await supabase.from('certificate_templates').select('id').eq('org_id', org.id)
      
      if (tmpls && tmpls.length > 0) {
        const tmplIds = tmpls.map(t => t.id)
        const { count: certCount, error: certError } = await supabase
          .from('certificates')
          .select('*', { count: 'exact', head: true })
          .in('template_id', tmplIds)
          
        if (!certError) stats.value.certificates = certCount
      }
    } else {
      // --- USER LOGIC ---
      isOrgOwner.value = false
      // Fetch certificates where recipient_email matches user email
      const { data: myCerts, error } = await supabase
        .from('certificates')
        .select(`
            id, 
            issue_date, 
            certificate_templates (
                title,
                organizations (name)
            )
        `)
        .eq('recipient_email', auth.user.email)
        .order('issue_date', { ascending: false })

       if (myCerts) {
           userCertificates.value = myCerts
       }
    }
  } catch (e) {
    console.error('Error loading dashboard stats:', e)
  } finally {
    loading.value = false
  }
})
</script>

<template>
  <div>
    <!-- Title Changes based on Context -->
    <h1 class="text-3xl font-bold text-slate-800 mb-6">{{ isOrgOwner ? 'Overview' : 'My Certificates' }}</h1>
    
    <!-- OWNER VIEW -->
    <div v-if="isOrgOwner">
      <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
         <div class="bg-white p-6 rounded-xl shadow-sm border border-slate-100">
            <div class="text-sm text-slate-500 font-medium uppercase">Total Certificates</div>
            <div class="text-3xl font-bold text-slate-800 mt-2">{{ loading ? '...' : stats.certificates }}</div>
         </div>
         <div class="bg-white p-6 rounded-xl shadow-sm border border-slate-100">
            <div class="text-sm text-slate-500 font-medium uppercase">Active Templates</div>
            <div class="text-3xl font-bold text-slate-800 mt-2">{{ loading ? '...' : stats.templates }}</div>
         </div>
         <div class="bg-white p-6 rounded-xl shadow-sm border border-slate-100">
            <div class="text-sm text-slate-500 font-medium uppercase">Views this Month</div>
            <div class="text-3xl font-bold text-slate-800 mt-2">0</div>
         </div>
      </div>

      <div class="bg-white p-6 rounded-xl shadow-sm border border-slate-100">
        <h2 class="text-lg font-bold text-slate-800 mb-4">Recent Activity</h2>
        <p class="text-slate-500">No recent activity.</p>
      </div>
    </div>

    <!-- USER VIEW (My Certificates) -->
    <div v-else>
       <div v-if="loading" class="text-slate-500">Loading certificates...</div>
       <div v-else-if="userCertificates.length === 0" class="text-slate-500 bg-white p-8 rounded-xl border border-slate-100 text-center">
          No certificates found for <strong>{{ auth.user?.email }}</strong>.
       </div>
       <div v-else class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          <div v-for="cert in userCertificates" :key="cert.id" class="bg-white rounded-xl shadow-sm border border-slate-100 overflow-hidden hover:shadow-md transition">
              <!-- Preview Header -->
              <div class="h-32 bg-slate-900 flex items-center justify-center relative overflow-hidden">
                  <div class="absolute inset-0 opacity-20 bg-[radial-gradient(ellipse_at_center,_var(--tw-gradient-stops))] from-green-500 via-slate-900 to-black"></div>
                  <h3 class="text-white font-bold text-center px-4 relative z-10">{{ cert.certificate_templates.title }}</h3>
              </div>
              
              <div class="p-6">
                  <div class="flex justify-between items-start mb-4">
                      <div>
                          <p class="text-xs text-slate-500 uppercase font-bold">Issued By</p>
                          <p class="text-sm font-medium text-slate-700">{{ cert.certificate_templates.organizations?.name }}</p>
                      </div>
                      <div class="text-right">
                          <p class="text-xs text-slate-500 uppercase font-bold">Date</p>
                          <p class="text-sm font-medium text-slate-700">{{ new Date(cert.issue_date).toLocaleDateString() }}</p>
                      </div>
                  </div>

                  <a :href="`/verify/${cert.id}`" target="_blank" class="block w-full text-center bg-primary text-white py-2 rounded-lg font-bold hover:bg-blue-600 transition">
                      View Certificate
                  </a>
              </div>
          </div>
       </div>
    </div>

  </div>
</template>
