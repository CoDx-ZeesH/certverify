<script setup>
import { ref, onMounted } from 'vue';
import { supabase } from '../../lib/supabase';
import { useAuthStore } from '../../stores/auth';

const auth = useAuthStore()
const loading = ref(true)
const stats = ref({
  certificates: 0,
  templates: 0
})

onMounted(async () => {
  try {
    const { data: org } = await supabase.from('organizations').select('id').eq('owner_id', auth.user.id).single()
    
    if (org) {
      // Count templates
      const { count: templateCount, error: tmplError } = await supabase
        .from('certificate_templates')
        .select('*', { count: 'exact', head: true })
        .eq('org_id', org.id)
      
      if (!tmplError) stats.value.templates = templateCount

      // Count certificates
      // Certificates are linked to templates, so we need to filter by templates belonging to this org
      // However, Supabase count with inner join filtering can be tricky. 
      // Let's first get all template IDs for this org
      const { data: tmpls } = await supabase.from('certificate_templates').select('id').eq('org_id', org.id)
      
      if (tmpls && tmpls.length > 0) {
        const tmplIds = tmpls.map(t => t.id)
        const { count: certCount, error: certError } = await supabase
          .from('certificates')
          .select('*', { count: 'exact', head: true })
          .in('template_id', tmplIds)
          
        if (!certError) stats.value.certificates = certCount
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
    <h1 class="text-3xl font-bold text-slate-800 mb-6">Overview</h1>
    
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
</template>
