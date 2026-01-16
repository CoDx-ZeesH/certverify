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
  <div class="bg-white w-full max-w-4xl p-2 shadow-2xl rounded-xl">
    <!-- Border Container (The colored border) -->
    <div class="border-[5px] border-l-yellow-400 border-t-green-500 border-r-blue-500 border-b-red-500 rounded-lg p-6 md:p-10 h-auto min-h-[600px] md:h-full flex flex-col justify-between items-center text-center relative font-serif">
      
      <!-- Top Logo/Header -->
      <div class="mb-4 md:mb-4">
        <!-- Logo placeholder if no logo -->
        <div v-if="cert.certificate_templates.organizations.logo_url" class="mb-2 md:mb-4 flex justify-center">
             <img :src="cert.certificate_templates.organizations.logo_url" class="h-10 md:h-12 object-contain" />
        </div>
        <div class="text-[10px] md:text-xs uppercase tracking-widest text-slate-500 block mb-1">Certificate of Completion</div>
      </div>

      <!-- Main Body -->
      <div class="my-4 md:my-8 w-full max-w-2xl flex-1 flex flex-col justify-center">
        <p class="text-slate-500 text-sm md:text-lg mb-2 md:mb-4">This is to certify that</p>
        
        <h1 class="text-3xl md:text-5xl font-bold text-blue-600 mb-4 md:mb-6 font-sans leading-tight break-words">{{ cert.recipient_name }}</h1>
        
        <p class="text-slate-600 text-sm md:text-lg leading-relaxed">
          is hereby awarded the certificate of achievement for the successful completion of 
          <span class="font-bold text-slate-800 block md:inline mt-1 md:mt-0">{{ cert.certificate_templates.title }}</span>
        </p>

        <div class="text-slate-500 mt-4 md:mt-6 font-semibold text-sm md:text-base">
           {{ new Date(cert.issue_date).toLocaleDateString(undefined, { day: 'numeric', month: 'short', year: 'numeric' }) }}
        </div>
      </div>

      <!-- Footer: Signatures & QR -->
      <div class="w-full flex flex-col md:flex-row justify-between items-center md:items-end mt-8 md:mt-12 px-2 md:px-8 gap-6 md:gap-0">
        <!-- Signature -->
        <div class="text-center md:text-left order-2 md:order-1">
           <div class="font-cursive text-xl md:text-3xl text-slate-800 mb-1 md:mb-2" style="font-family: 'Brush Script MT', cursive;">
             {{ cert.certificate_templates.organizations.owner_name || 'Issuer Signature' }}
           </div>
           <div class="h-px bg-slate-300 w-24 md:w-40 mb-1 md:mb-2 mx-auto md:mx-0"></div>
           <div class="text-xs md:text-sm font-bold text-slate-800">{{ cert.certificate_templates.organizations.name }}</div>
           <div class="text-[10px] md:text-xs text-slate-500">Issuer</div>
        </div>

        <!-- Center Badge (Optional) -->
        <div class="mb-2 hidden sm:block order-3 md:order-2">
            <img v-if="cert.certificate_templates.badge_logo_url" :src="cert.certificate_templates.badge_logo_url" class="h-12 md:h-20 opacity-80" />
        </div>

        <!-- QR / ID -->
        <div class="text-center md:text-right flex flex-col items-center md:items-end order-1 md:order-3">
           <!-- QR Code -->
           <div class="bg-white p-1 border border-slate-200 inline-block mb-1">
             <img :src="qrSrc" class="w-20 h-20 md:w-20 md:h-20" alt="QR Code" />
           </div>
        </div>
      </div>

      <!-- Certificate ID Footer -->
      <div class="absolute bottom-1 md:bottom-2 left-0 right-0 text-center">
        <div class="text-[8px] md:text-[10px] text-slate-400 font-mono">Certificate ID: {{ cert.id }}</div>
      </div>

    </div>
  </div>
</template>
