<script setup>
import { ref, onMounted, computed } from 'vue';
import { supabase } from '../../lib/supabase';
import { useAuthStore } from '../../stores/auth';
import { Download, ExternalLink, Trash2, Plus, X } from 'lucide-vue-next';

const auth = useAuthStore()
const certificates = ref([])
const templates = ref([])
const loading = ref(true)
const showIssueModal = ref(false)
const issuing = ref(false)

// Form Data
const form = ref({
  template_id: '',
  recipient_name: '',
  recipient_email: ''
})

onMounted(async () => {
  await fetchData()
})

async function fetchData() {
  loading.value = true
  // Fetch user's org
  const { data: org } = await supabase.from('organizations').select('id').eq('owner_id', auth.user.id).single()
  
  if (org) {
    // Fetch Templates for dropdown
    const { data: tmpls } = await supabase
      .from('certificate_templates')
      .select('id, title')
      .eq('org_id', org.id)
    templates.value = tmpls || []

    // Fetch Certificates
    // We need to join with templates to filter by org, or just fetch all certs where template.org_id = current_org
    const { data: certs } = await supabase
      .from('certificates')
      .select(`
        *,
        certificate_templates!inner(org_id, title)
      `)
      .eq('certificate_templates.org_id', org.id)
      .order('issue_date', { ascending: false })
      
    certificates.value = certs || []
  }
  loading.value = false
}

async function issueCertificate() {
  issuing.value = true
  const { error } = await supabase.from('certificates').insert({
    template_id: form.value.template_id,
    recipient_name: form.value.recipient_name,
    recipient_email: form.value.recipient_email
  })

  if (error) {
    alert('Error issuing certificate: ' + error.message)
  } else {
    showIssueModal.value = false
    form.value = { template_id: '', recipient_name: '', recipient_email: '' }
    await fetchData()
  }
  issuing.value = false
}

function copyLink(id) {
  const url = `${window.location.origin}/verify/${id}`
  navigator.clipboard.writeText(url)
  alert('Verification Link Copied!')
}
</script>

<template>
  <div>
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-3xl font-bold text-slate-800">Certificates</h1>
      <button @click="showIssueModal = true" class="bg-primary text-white px-4 py-2 rounded-lg font-bold hover:bg-blue-600 transition shadow-sm flex items-center gap-2">
        <Plus class="w-4 h-4" /> Issue New
      </button>
    </div>

    <!-- Stats or empty state handled in table -->
    <div class="bg-white rounded-xl shadow-sm border border-slate-100 overflow-hidden">
      <div v-if="loading" class="p-8 text-center text-slate-500">Loading certificates...</div>
      
      <table v-else class="w-full text-left">
        <thead class="bg-slate-50 border-b border-slate-200">
          <tr>
            <th class="p-4 font-semibold text-slate-600 text-sm">Recipient</th>
            <th class="p-4 font-semibold text-slate-600 text-sm">Template</th>
            <th class="p-4 font-semibold text-slate-600 text-sm">Date Issued</th>
            <th class="p-4 font-semibold text-slate-600 text-sm">Actions</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-slate-100">
          <tr v-if="certificates.length === 0">
            <td class="p-8 text-center text-slate-500" colspan="4">No certificates issued yet.</td>
          </tr>
          <tr v-for="cert in certificates" :key="cert.id" class="hover:bg-slate-50 transition">
            <td class="p-4">
              <div class="font-bold text-slate-800">{{ cert.recipient_name }}</div>
              <div class="text-xs text-slate-500">{{ cert.recipient_email }}</div>
            </td>
            <td class="p-4 text-slate-600">{{ cert.certificate_templates.title }}</td>
            <td class="p-4 text-slate-600">{{ new Date(cert.issue_date).toLocaleDateString() }}</td>
            <td class="p-4 flex gap-2">
              <button @click="copyLink(cert.id)" class="p-2 hover:bg-white border border-transparent hover:border-slate-200 rounded text-slate-500 hover:text-primary transition" title="Copy Link">
                <ExternalLink class="w-4 h-4" />
              </button>
              <!-- Future: Download PDF -->
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Modal -->
    <div v-if="showIssueModal" class="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
      <div class="bg-white rounded-xl shadow-2xl w-full max-w-md overflow-hidden">
        <div class="px-6 py-4 border-b border-slate-100 flex justify-between items-center">
          <h3 class="font-bold text-lg">Issue Certificate</h3>
          <button @click="showIssueModal = false" class="text-slate-400 hover:text-slate-600"><X class="w-5 h-5"/></button>
        </div>
        <form @submit.prevent="issueCertificate" class="p-6 flex flex-col gap-4">
           <div>
             <label class="block text-sm font-medium text-slate-700 mb-1">Select Template</label>
             <select v-model="form.template_id" required class="w-full p-2 border rounded focus:ring-2 focus:ring-primary bg-white">
               <option value="" disabled>-- Choose a Template --</option>
               <option v-for="t in templates" :key="t.id" :value="t.id">{{ t.title }}</option>
             </select>
           </div>
           <div>
             <label class="block text-sm font-medium text-slate-700 mb-1">Recipient Name</label>
             <input v-model="form.recipient_name" type="text" required class="w-full p-2 border rounded focus:ring-2 focus:ring-primary" placeholder="e.g. John Doe" />
           </div>
           <div>
             <label class="block text-sm font-medium text-slate-700 mb-1">Recipient Email</label>
             <input v-model="form.recipient_email" type="email" required class="w-full p-2 border rounded focus:ring-2 focus:ring-primary" placeholder="john@example.com" />
           </div>
           <button type="submit" :disabled="issuing" class="bg-primary text-white py-3 rounded-lg font-bold hover:bg-blue-600 transition mt-2 disabled:opacity-50">
             {{ issuing ? 'Issuing...' : 'Issue Certificate' }}
           </button>
        </form>
      </div>
    </div>
  </div>
</template>
