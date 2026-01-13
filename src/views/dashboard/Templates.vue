<script setup>
import { ref, onMounted } from 'vue';
import { supabase } from '../../lib/supabase';
import { useAuthStore } from '../../stores/auth';
import { Edit2, Plus, X } from 'lucide-vue-next';

const templates = ref([])
const loading = ref(true)
const auth = useAuthStore()

// Edit/Create State
const showModal = ref(false)
const isEditing = ref(false)
const saving = ref(false)
const form = ref({
  id: null,
  title: '',
  description: '',
  badge_logo_url: '',
  html_template: 'standard-v1' // Default
})

onMounted(async () => {
  await fetchTemplates()
})

async function fetchTemplates() {
  loading.value = true
  const { data: org } = await supabase.from('organizations').select('id').eq('owner_id', auth.user.id).single()
  
  if (org) {
    const { data } = await supabase
        .from('certificate_templates')
        .select('*')
        .eq('org_id', org.id)
    templates.value = data || []
  }
  loading.value = false
}

function openCreate() {
  form.value = { id: null, title: '', description: '', badge_logo_url: 'https://via.placeholder.com/100', html_template: 'standard-v1' }
  isEditing.value = false
  showModal.value = true
}

function openEdit(template) {
  form.value = { ...template }
  isEditing.value = true
  showModal.value = true
}

async function saveTemplate() {
  saving.value = true
  
  // Get Org ID
  const { data: org } = await supabase.from('organizations').select('id').eq('owner_id', auth.user.id).single()
  if (!org) {
     alert("No organization found.")
     saving.value = false
     return
  }

  const payload = {
    org_id: org.id,
    title: form.value.title,
    description: form.value.description,
    badge_logo_url: form.value.badge_logo_url,
    html_template: form.value.html_template
  }

  let error = null
  if (isEditing.value) {
    const { error: updateErr } = await supabase.from('certificate_templates').update(payload).eq('id', form.value.id)
    error = updateErr
  } else {
    const { error: insertErr } = await supabase.from('certificate_templates').insert(payload)
    error = insertErr
  }

  if (error) {
    alert(error.message)
  } else {
    showModal.value = false
    await fetchTemplates()
  }
  saving.value = false
}
</script>

<template>
  <div>
    <div class="flex justify-between items-center mb-6">
      <h1 class="text-3xl font-bold text-slate-800">Templates</h1>
      <button @click="openCreate" class="bg-primary text-white px-4 py-2 rounded-lg font-bold hover:bg-blue-600 transition shadow-sm flex items-center gap-2">
        <Plus class="w-4 h-4"/> Create Template
      </button>
    </div>

    <div v-if="loading" class="text-slate-500">Loading templates...</div>

    <div v-else-if="templates.length === 0" class="col-span-full text-center py-12 bg-white rounded-xl border border-dashed border-slate-300">
        <p class="text-slate-500 mb-4">You haven't created any templates yet.</p>
        <button @click="openCreate" class="text-primary font-bold hover:underline">Create your first template</button>
    </div>

    <div v-else class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
       <div v-for="temp in templates" :key="temp.id" class="bg-white p-6 rounded-xl shadow-sm border border-slate-100 hover:shadow-md transition">
          <div class="flex items-center gap-4 mb-4">
            <img :src="temp.badge_logo_url" class="w-12 h-12 rounded-full bg-slate-50 p-1 object-cover" alt="Badge" />
            <div>
                <h3 class="font-bold text-slate-800">{{ temp.title }}</h3>
                <p class="text-xs text-slate-500">Standard Layout</p>
            </div>
          </div>
          <p class="text-slate-600 text-sm mb-4 line-clamp-2 min-h-[40px]">{{ temp.description }}</p>
          <div class="flex justify-between items-center text-sm border-t border-slate-50 pt-4">
             <span class="text-slate-400">Created {{ new Date(temp.created_at).toLocaleDateString() }}</span>
             <button @click="openEdit(temp)" class="text-primary font-medium hover:text-blue-700 flex items-center gap-1">
               <Edit2 class="w-3 h-3"/> Edit
             </button>
          </div>
       </div>
    </div>

    <!-- Modal -->
    <div v-if="showModal" class="fixed inset-0 bg-black/50 flex items-center justify-center z-50 p-4">
      <div class="bg-white rounded-xl shadow-2xl w-full max-w-md overflow-hidden">
        <div class="px-6 py-4 border-b border-slate-100 flex justify-between items-center">
          <h3 class="font-bold text-lg">{{ isEditing ? 'Edit Template' : 'Create Template' }}</h3>
          <button @click="showModal = false" class="text-slate-400 hover:text-slate-600"><X class="w-5 h-5"/></button>
        </div>
        <form @submit.prevent="saveTemplate" class="p-6 flex flex-col gap-4">
           <div>
             <label class="block text-sm font-medium text-slate-700 mb-1">Template Title</label>
             <input v-model="form.title" type="text" required class="w-full p-2 border rounded focus:ring-2 focus:ring-primary" placeholder="e.g. Employee of the Month" />
           </div>
           <div>
             <label class="block text-sm font-medium text-slate-700 mb-1">Description</label>
             <textarea v-model="form.description" required class="w-full p-2 border rounded focus:ring-2 focus:ring-primary h-24" placeholder="Description of the award..."></textarea>
           </div>
           <div>
             <label class="block text-sm font-medium text-slate-700 mb-1">Badge Image URL</label>
             <input v-model="form.badge_logo_url" type="url" required class="w-full p-2 border rounded focus:ring-2 focus:ring-primary" placeholder="https://..." />
           </div>
           <div>
             <label class="block text-sm font-medium text-slate-700 mb-1">Design Layout</label>
             <select v-model="form.html_template" required class="w-full p-2 border rounded focus:ring-2 focus:ring-primary bg-white">
                <option value="standard-v1">Dark Blue Standard</option>
                <option value="modern-white">Modern White Border</option>
                <option value="opensource">Open Source / Event Style</option>
             </select>
           </div>
           <button type="submit" :disabled="saving" class="bg-primary text-white py-3 rounded-lg font-bold hover:bg-blue-600 transition mt-2 disabled:opacity-50">
             {{ saving ? 'Saving...' : (isEditing ? 'Update Template' : 'Create Template') }}
           </button>
        </form>
      </div>
    </div>
  </div>
</template>
