<script setup>
import { ref, onMounted } from 'vue';
import { supabase } from '../../lib/supabase';
import { useAuthStore } from '../../stores/auth';

const auth = useAuthStore()
const loading = ref(true)
const saving = ref(false)
const uploading = ref(false)
const fileInput = ref(null)

const org = ref({
  id: '',
  name: '',
  website: '',
  logo_url: ''
})

onMounted(async () => {
    await fetchOrg()
})

async function fetchOrg() {
    loading.value = true
    try {
        const { data, error } = await supabase
            .from('organizations')
            .select('*')
            .eq('owner_id', auth.user.id)
            .single()
        
        if (data) {
            org.value = data
        }
    } catch (e) {
        console.error("Error fetching org", e)
    } finally {
        loading.value = false
    }
}

async function handleFileUpload(event) {
    const file = event.target.files[0]
    if (!file) return

    uploading.value = true
    try {
        const fileExt = file.name.split('.').pop()
        const fileName = `${org.value.id}-${Date.now()}.${fileExt}`
        const filePath = `${fileName}`

        // Upload to 'organization-logos' bucket
        const { error: uploadError } = await supabase.storage
            .from('organization-logos')
            .upload(filePath, file)

        if (uploadError) throw uploadError

        // Get Public URL
        const { data: { publicUrl } } = supabase.storage
            .from('organization-logos')
            .getPublicUrl(filePath)

        org.value.logo_url = publicUrl
    } catch (e) {
        alert('Error uploading logo: ' + e.message)
    } finally {
        uploading.value = false
    }
}

async function saveChanges() {
    saving.value = true
    try {
        const updates = {
            name: org.value.name,
            website: org.value.website,
            logo_url: org.value.logo_url
        }

        const { error } = await supabase
            .from('organizations')
            .update(updates)
            .eq('id', org.value.id)

        if (error) throw error
        alert('Settings saved successfully!')
    } catch (e) {
        alert('Error saving settings: ' + e.message)
    } finally {
        saving.value = false
    }
}

function triggerUpload() {
    fileInput.value.click()
}
</script>

<template>
  <div>
    <h1 class="text-3xl font-bold text-slate-800 mb-6">Organization Settings</h1>

    <div v-if="loading" class="text-slate-500">Loading settings...</div>

    <div v-else class="bg-white p-8 rounded-xl shadow-sm border border-slate-100 max-w-2xl">
      <form @submit.prevent="saveChanges" class="flex flex-col gap-6">
        <div>
           <label class="block text-sm font-medium text-slate-700 mb-1">Organization Name</label>
           <input v-model="org.name" type="text" class="w-full p-3 border rounded-lg focus:ring-2 focus:ring-primary" placeholder="e.g. Acme Corp" required />
        </div>
        
        <div>
           <label class="block text-sm font-medium text-slate-700 mb-1">Website</label>
           <input v-model="org.website" type="url" class="w-full p-3 border rounded-lg focus:ring-2 focus:ring-primary" placeholder="https://acme.com" />
        </div>

        <div>
           <label class="block text-sm font-medium text-slate-700 mb-1">Logo URL</label>
           <div class="flex gap-4 items-center">
              <div class="w-20 h-20 bg-slate-100 rounded-lg flex items-center justify-center text-slate-400 overflow-hidden border border-slate-200">
                  <img v-if="org.logo_url" :src="org.logo_url" class="w-full h-full object-contain" />
                  <span v-else>No Logo</span>
              </div>
              <div class="flex flex-col gap-2">
                  <input ref="fileInput" type="file" @change="handleFileUpload" accept="image/*" class="hidden" />
                  <button type="button" @click="triggerUpload" class="text-sm bg-white border border-slate-300 text-slate-700 px-4 py-2 rounded-lg hover:bg-slate-50 transition" :disabled="uploading">
                      {{ uploading ? 'Uploading...' : 'Upload New Logo' }}
                  </button>
                  <p class="text-xs text-slate-500">Recommended: 200x200px PNG or JPG</p>
              </div>
           </div>
        </div>

        <button type="submit" :disabled="saving" class="bg-slate-900 text-white py-3 rounded-lg font-bold hover:bg-slate-800 transition self-start px-8 flex items-center gap-2">
            {{ saving ? 'Saving...' : 'Save Changes' }}
        </button>
      </form>
    </div>
  </div>
</template>
