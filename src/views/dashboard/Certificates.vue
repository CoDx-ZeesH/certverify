<script setup>
import { ref, onMounted, computed } from 'vue';
import { supabase } from '../../lib/supabase';
import { useAuthStore } from '../../stores/auth';
import { Download, ExternalLink, Trash2, Plus, X, UploadCloud } from 'lucide-vue-next';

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
  if (!auth.user) return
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

const issueMode = ref('single') // single | bulk
const bulkData = ref([])
const fileInput = ref(null)

function issueCertificate() {
  if(issueMode.value === 'single') issueSingle()
  else issueBulk()
}

async function issueSingle() {
  issuing.value = true
  const { error } = await supabase.from('certificates').insert({
    template_id: form.value.template_id,
    recipient_name: form.value.recipient_name,
    recipient_email: form.value.recipient_email
  })

  handleIssueResult(error)
}

const progress = ref(0)
const CHUNK_SIZE = 200 // Increased from 50
const CONCURRENT_BATCHES = 3 // Run 3 requests in parallel

async function issueBulk() {
    if(!form.value.template_id) return alert('Please select a template')
    if(bulkData.value.length === 0) return alert('No data to issue')

    issuing.value = true
    progress.value = 0
    
    // Validate rows
    const payload = bulkData.value.map(row => ({
        template_id: form.value.template_id,
        recipient_name: row.name,
        recipient_email: row.email
    })).filter(r => r.recipient_name && r.recipient_email)

    if(payload.length === 0) {
        issuing.value = false
        return alert('No valid data found (rows must have name and email)')
    }

    const total = payload.length
    let processed = 0
    
    try {
        // Create chunks
        const chunks = []
        for (let i = 0; i < total; i += CHUNK_SIZE) {
            chunks.push(payload.slice(i, i + CHUNK_SIZE))
        }

        // Process chunks in concurrent batches
        for (let i = 0; i < chunks.length; i += CONCURRENT_BATCHES) {
            const batch = chunks.slice(i, i + CONCURRENT_BATCHES)
            
            await Promise.all(batch.map(async (chunk) => {
                const { error } = await supabase.from('certificates').insert(chunk)
                if (error) throw error
                processed += chunk.length
                progress.value = Math.min(Math.round((processed / total) * 100), 100)
            }))
        }
        
        // Success
        handleIssueResult(null)
    } catch (error) {
        handleIssueResult(error)
    }
}

async function handleIssueResult(error) {
  if (error) {
    alert('Error issuing certificates: ' + error.message)
  } else {
    // only close if success
    showIssueModal.value = false
    form.value.recipient_name = ''
    form.value.recipient_email = ''
    bulkData.value = []
    await fetchData()
    alert('Certificates issued successfully!')
  }
  issuing.value = false
  setTimeout(() => progress.value = 0, 500) // reset progress
}

function handleCSVUpload(event) {
    const file = event.target.files[0]
    if(!file) return

    const reader = new FileReader()
    reader.onload = (e) => {
        const text = e.target.result
        const lines = text.split('\n')
        // Simple CSV parser: assumes Name, Email checks
        const rows = lines.slice(1).map(line => {
            const [name, email] = line.split(',').map(s => s.trim())
            return { name, email }
        }).filter(r => r.name && r.email)
        
        bulkData.value = rows
    }
    reader.readAsText(file)
}

function addBulkRow() {
    bulkData.value.push({ name: '', email: '' })
}

function removeBulkRow(index) {
    bulkData.value.splice(index, 1)
}

function downloadSampleCSV() {
    const csvContent = "data:text/csv;charset=utf-8,Name,Email\nJane Doe,jane@example.com\nJohn Smith,john@example.com"
    const encodedUri = encodeURI(csvContent)
    const link = document.createElement("a")
    link.setAttribute("href", encodedUri)
    link.setAttribute("download", "sample_recipients.csv")
    document.body.appendChild(link)
    link.click()
    document.body.removeChild(link)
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
      <div class="bg-white rounded-xl shadow-2xl w-full max-w-2xl overflow-hidden flex flex-col max-h-[90vh]">
        <div class="px-6 py-4 border-b border-slate-100 flex justify-between items-center bg-slate-50">
          <h3 class="font-bold text-lg">Issue Certificates</h3>
          <button @click="showIssueModal = false" class="text-slate-400 hover:text-slate-600"><X class="w-5 h-5"/></button>
        </div>
        
        <!-- Tabs -->
        <div class="flex border-b border-slate-100">
            <button @click="issueMode = 'single'" :class="['flex-1 py-3 font-medium text-sm transition', issueMode === 'single' ? 'text-primary border-b-2 border-primary bg-primary/5' : 'text-slate-500 hover:bg-slate-50']">Single Issue</button>
            <button @click="issueMode = 'bulk'" :class="['flex-1 py-3 font-medium text-sm transition', issueMode === 'bulk' ? 'text-primary border-b-2 border-primary bg-primary/5' : 'text-slate-500 hover:bg-slate-50']">Bulk Issue (CSV)</button>
        </div>

        <div class="p-6 overflow-y-auto custom-scrollbar">
            
            <!-- Template Selection (Shared) -->
            <div class="mb-6">
                <label class="block text-sm font-medium text-slate-700 mb-1">Select Template</label>
                <select v-model="form.template_id" required class="w-full p-2 border rounded focus:ring-2 focus:ring-primary bg-white">
                <option value="" disabled>-- Choose a Template --</option>
                <option v-for="t in templates" :key="t.id" :value="t.id">{{ t.title }}</option>
                </select>
            </div>

            <!-- Single Issue Form -->
            <form v-if="issueMode === 'single'" @submit.prevent="issueCertificate" class="flex flex-col gap-4">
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

            <!-- Bulk Issue Form -->
            <div v-if="issueMode === 'bulk'" class="flex flex-col gap-6">
                
                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                    <!-- Option 1: Upload CSV -->
                    <div class="border border-dashed border-slate-300 rounded-lg p-6 flex flex-col items-center justify-center text-center hover:bg-slate-50 transition relative group cursor-pointer">
                        <div class="w-12 h-12 bg-blue-100 rounded-full flex items-center justify-center text-blue-600 mb-3 group-hover:scale-110 transition">
                            <UploadCloud class="w-6 h-6" />
                        </div>
                        <h4 class="font-bold text-slate-700">Upload CSV</h4>
                        <p class="text-xs text-slate-500 mt-1">Drag & drop or click to upload</p>
                        <input type="file" ref="fileInput" @change="handleCSVUpload" accept=".csv" class="absolute inset-0 opacity-0 cursor-pointer" />
                    </div>

                    <!-- Option 2: Manual Add -->
                    <div @click="addBulkRow" class="border border-dashed border-slate-300 rounded-lg p-6 flex flex-col items-center justify-center text-center hover:bg-slate-50 transition cursor-pointer group">
                        <div class="w-12 h-12 bg-green-100 rounded-full flex items-center justify-center text-green-600 mb-3 group-hover:scale-110 transition">
                            <Plus class="w-6 h-6" />
                        </div>
                        <h4 class="font-bold text-slate-700">Add Manually</h4>
                        <p class="text-xs text-slate-500 mt-1">Enter details one by one</p>
                    </div>
                </div>

                <div v-if="bulkData.length > 0" class="border rounded-lg overflow-hidden animate-in fade-in slide-in-from-bottom-2">
                    <div class="bg-slate-50 p-2 border-b flex justify-between items-center">
                        <span class="text-xs font-bold text-slate-500 uppercase tracking-wider pl-2">Recipients List ({{ bulkData.length }})</span>
                        <button @click="bulkData = []" class="text-xs text-red-500 hover:text-red-700 font-bold">Clear All</button>
                    </div>
                    <table class="w-full text-sm text-left">
                        <thead class="bg-white border-b">
                            <tr>
                                <th class="p-3 font-semibold text-slate-600 pl-4">Name</th>
                                <th class="p-3 font-semibold text-slate-600">Email</th>
                                <th class="p-3 w-10"></th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-slate-100 max-h-60 overflow-y-auto block w-full">
                           <!-- Table body is block to scroll, but needs w-full. Or just standard table scrolling on container. --> 
                         </tbody>
                         <!-- Reverting to standard table structure for simplicity in this view -->
                    </table>
                    <div class="max-h-60 overflow-y-auto">
                        <table class="w-full text-sm text-left">
                            <tbody class="divide-y divide-slate-100">
                                <tr v-for="(row, idx) in bulkData" :key="idx" class="hover:bg-slate-50">
                                    <td class="p-2"><input v-model="row.name" class="w-full bg-transparent p-2 rounded focus:bg-white focus:ring-1 focus:ring-primary outline-none transition" placeholder="Recipient Name" /></td>
                                    <td class="p-2"><input v-model="row.email" class="w-full bg-transparent p-2 rounded focus:bg-white focus:ring-1 focus:ring-primary outline-none transition" placeholder="Recipient Email" /></td>
                                    <td class="p-2 text-center">
                                        <button @click="removeBulkRow(idx)" class="p-2 text-slate-400 hover:text-red-500 transition"><Trash2 class="w-4 h-4"/></button>
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                    
                    <button @click="addBulkRow" class="w-full p-3 bg-slate-50 text-slate-500 text-xs font-bold hover:bg-slate-100 transition border-t flex items-center justify-center gap-2">
                        <Plus class="w-4 h-4" /> Add Another Row
                    </button>
                </div>
                
                <div class="flex justify-between items-center">
                    <button @click="downloadSampleCSV" class="text-xs font-bold text-primary hover:underline flex items-center gap-1">
                        Download Sample CSV
                    </button>
                </div>

                <div v-if="issuing && issueMode === 'bulk'" class="space-y-2">
                    <div class="flex justify-between text-xs font-bold text-slate-600">
                        <span>Issuing Certificates...</span>
                        <span>{{ progress }}%</span>
                    </div>
                    <div class="h-4 bg-slate-100 rounded-full overflow-hidden">
                        <div class="h-full bg-primary transition-all duration-300 ease-out" :style="{ width: `${progress}%` }"></div>
                    </div>
                </div>

                <button v-else @click="issueBulk" :disabled="bulkData.length === 0 || !form.template_id" class="w-full bg-primary text-white py-3 rounded-lg font-bold hover:bg-blue-600 transition disabled:opacity-50 disabled:cursor-not-allowed shadow-lg hover:shadow-xl transform active:scale-[0.99] duration-200">
                    Issue {{ bulkData.length }} Certificates
                </button>

            </div>

        </div>
      </div>
    </div>
  </div>
</template>
