<script setup>
defineProps({
  cert: {
    type: Object,
    required: true
  }
})

const verifyUrl = window.location.href
const qrSrc = `https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=${encodeURIComponent(verifyUrl)}`
</script>

<template>
  <div class="bg-white w-full max-w-3xl rounded-xl shadow-2xl overflow-hidden border border-slate-200 font-sans">
    <!-- Certificate Header -->
    <div class="bg-slate-900 text-white p-8 text-center relative overflow-hidden">
      <div class="absolute inset-0 bg-blue-500 opacity-10 blur-xl"></div>
      <img v-if="cert.certificate_templates.organizations.logo_url" :src="cert.certificate_templates.organizations.logo_url" class="h-16 mx-auto mb-4 object-contain bg-white rounded-full p-2" />
      <h2 class="text-lg font-medium text-slate-300 uppercase tracking-widest">{{ cert.certificate_templates.organizations.name }}</h2>
      <div v-if="cert.certificate_templates.organizations.is_verified" class="flex items-center justify-center gap-1 text-blue-400 text-sm mt-1">
        <svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20"><path d="M6.267 3.455a3.066 3.066 0 001.745-.723 3.066 3.066 0 013.976 0 3.066 3.066 0 001.745.723 3.066 3.066 0 012.812 2.812c.051.643.304 1.254.723 1.745a3.066 3.066 0 010 3.976 3.066 3.066 0 00-.723 1.745 3.066 3.066 0 01-2.812 2.812 3.066 3.066 0 00-1.745.723 3.066 3.066 0 01-3.976 0 3.066 3.066 0 00-1.745-.723 3.066 3.066 0 01-2.812-2.812 3.066 3.066 0 00-.723-1.745 3.066 3.066 0 010-3.976 3.066 3.066 0 00.723-1.745 3.066 3.066 0 012.812-2.812zm7.44 5.252a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z"/></svg>
        Verified Organization
      </div>
    </div>

    <!-- Content -->
    <div class="p-6 md:p-12 text-center">
      <p class="text-slate-500 text-xs md:text-sm font-semibold uppercase tracking-wide mb-1 md:mb-2">This certifies that</p>
      <!-- Break long names if needed, ensure readable size -->
      <h1 class="text-3xl md:text-4xl font-extrabold text-slate-800 mb-4 md:mb-6 leading-tight break-words">{{ cert.recipient_name }}</h1>
      <p class="text-slate-500 text-xs md:text-sm font-semibold uppercase tracking-wide mb-1 md:mb-2">Has been awarded the credential</p>
      <h3 class="text-xl md:text-2xl font-bold text-primary mb-2 md:mb-4">{{ cert.certificate_templates.title }}</h3>
      <p class="text-slate-600 mb-6 md:mb-8 max-w-xl mx-auto text-sm md:text-base">{{ cert.certificate_templates.description }}</p>
      
      <div class="flex flex-col md:flex-row justify-between items-center text-left border-t border-slate-100 pt-6 md:pt-8 mt-6 md:mt-8 gap-6 md:gap-0">
        <div class="text-center md:text-left order-2 md:order-1">
          <div class="text-[10px] md:text-xs text-slate-400 uppercase font-bold">Issue Date</div>
          <div class="text-slate-800 font-medium text-sm md:text-base">{{ new Date(cert.issue_date).toLocaleDateString() }}</div>
        </div>
        
        <div class="text-center order-1 md:order-2">
           <img :src="qrSrc" class="w-24 h-24 md:w-20 md:h-20 mix-blend-multiply" alt="QR Code" />
           <div class="text-[8px] md:text-[10px] text-slate-400 mt-1">Scan to Verify</div>
        </div>

        <div class="text-center md:text-right order-3">
          <div class="text-[10px] md:text-xs text-slate-400 uppercase font-bold">Credential ID</div>
          <div class="font-mono text-slate-600 text-xs md:text-sm">{{ cert.id.slice(0,8) }}...</div>
        </div>
      </div>
    </div>
  </div>
</template>
