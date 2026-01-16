<script setup>
import { onMounted, ref, computed } from 'vue';
import { useRoute } from 'vue-router';
import { supabase } from '../lib/supabase';
import StandardTemplate from '../components/templates/StandardTemplate.vue';
import ModernWhiteTemplate from '../components/templates/ModernWhiteTemplate.vue';
import OpenSourceTemplate from '../components/templates/OpenSourceTemplate.vue';

const route = useRoute()
const certId = route.params.id
const loading = ref(true)
const cert = ref(null)
const error = ref('')

// Template Registry
const TEMPLATES = {
  'standard-v1': StandardTemplate,
  'modern-white': ModernWhiteTemplate,
  'opensource': OpenSourceTemplate,
  // Fallback
  'default': StandardTemplate
}

const currentTemplateComponent = computed(() => {
  if (!cert.value) return null
  const templateId = cert.value.certificate_templates.html_template
  return TEMPLATES[templateId] || TEMPLATES['default']
})

onMounted(async () => {
  if (!certId) return
  
  const { data, error: err } = await supabase
    .from('certificates')
    .select(`
      *,
      certificate_templates (
        title,
        description,
        org_id,
        badge_logo_url,
        html_template,
        organizations (
          name,
          website,
          is_verified,
          logo_url
        )
      )
    `)
    .eq('id', certId)
    .single()

  if (err) {
    error.value = "Certificate not found or invalid."
  } else {
    cert.value = data
  }
  loading.value = false
})

function verify() {
    window.open('https://www.linkedin.com', '_blank')
}
function download() {
    window.print()
}
</script>

<template>
  <div class="min-h-screen bg-gray-50 flex flex-col items-center py-12 px-4">
    <div v-if="loading" class="text-xl text-slate-500">Verifying...</div>
    
    <div v-else-if="error" class="bg-white p-8 rounded-lg shadow-lg text-center max-w-lg">
      <div class="text-red-500 text-5xl mb-4">✘</div>
      <h2 class="text-2xl font-bold text-slate-800 mb-2">Invalid Certificate</h2>
      <p class="text-slate-600">{{ error }}</p>
      <router-link to="/" class="mt-6 inline-block text-primary hover:underline">Go Home</router-link>
    </div>

    <div v-else class="w-full flex flex-col items-center">
      <!-- Dynamic Template Renderer -->
      <div class="w-full overflow-x-auto flex justify-center mb-8 px-2 md:px-0">
          <component :is="currentTemplateComponent" :cert="cert" class="min-w-[300px]" />
      </div>
      
      <!-- Footer Actions -->
      <div class="bg-white p-6 rounded-xl shadow-sm border border-slate-200 flex flex-col sm:flex-row gap-4 w-full sm:w-auto">
        <button @click="verify" class="bg-blue-600 text-white px-6 py-2 rounded-lg font-medium hover:bg-blue-700 shadow-md text-center">Share on LinkedIn</button>
        <button @click="download" class="bg-white border border-slate-300 text-slate-700 px-6 py-2 rounded-lg font-medium hover:bg-gray-50 flex items-center justify-center gap-2">
            Download PDF
        </button>
      </div>
    </div>
  </div>
</template>

