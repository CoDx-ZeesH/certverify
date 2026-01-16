<script setup>
defineProps({
  cert: {
    type: Object,
    required: true
  }
})

const verifyUrl = window.location.href
const qrSrc = `https://api.qrserver.com/v1/create-qr-code/?size=100x100&data=${encodeURIComponent(verifyUrl)}`
</script>

<template>
  <div class="bg-white w-full max-w-5xl md:aspect-[1.414/1] shadow-2xl overflow-hidden relative font-sans flex flex-col p-6 md:p-12 text-center text-slate-800 h-auto min-h-[600px] md:h-auto">
    
    <!-- Top Decorative Elements (Placeholders for the doodle lines) -->
    <div class="absolute top-0 left-0 w-20 h-20 md:w-32 md:h-32 opacity-50 pointer-events-none">
       <!-- Abstract bulb doodle placeholder -->
       <svg viewBox="0 0 100 100" class="w-full h-full text-yellow-400 fill-current">
          <circle cx="30" cy="30" r="15" />
          <path stroke="currentColor" stroke-width="2" d="M30 45 L 30 80" />
       </svg>
    </div>

    <!-- Header Section -->
    <div class="flex flex-col md:flex-row justify-between items-center md:items-start mb-6 md:mb-8 gap-4 md:gap-0">
        <div class="w-full md:w-1/3 order-2 md:order-1"></div> <!-- Spacer for desktop -->
        
        <div class="flex-1 flex flex-col items-center order-1 md:order-2">
             <!-- Main Org Logo (Solution Challenge style) -->
             <div class="flex items-center justify-center gap-2 mb-2">
                <img v-if="cert.certificate_templates.organizations.logo_url" :src="cert.certificate_templates.organizations.logo_url" class="h-12 md:h-16 object-contain" />
                <div v-else class="text-2xl font-bold flex gap-2">
                    <div class="w-6 h-6 md:w-8 md:h-8 bg-red-500 rounded-full"></div>
                    <div class="w-6 h-6 md:w-8 md:h-8 bg-green-500 rounded-full"></div>
                    <div class="w-6 h-6 md:w-8 md:h-8 bg-blue-500 rounded-full"></div>
                </div>
             </div>
             <p class="text-[10px] md:text-xs uppercase tracking-widest text-slate-500">Presented By <span class="font-bold text-slate-700">{{ cert.certificate_templates.organizations.name }}</span></p>
        </div>

        <div class="w-full md:w-1/3 flex justify-center md:justify-end order-3">
            <!-- Power By Logo Placeholder -->
            <div class="text-right">
                <p class="text-[8px] md:text-[10px] text-slate-400 uppercase">Powered by</p>
                <div class="font-bold text-blue-800 text-sm md:text-lg tracking-tighter">H2S</div>
            </div>
        </div>
    </div>

    <!-- Main Content -->
    <div class="flex-1 flex flex-col justify-center py-4 md:py-8 z-10">
        <h1 class="text-2xl md:text-5xl font-black uppercase mb-2 md:mb-4 tracking-tight leading-tight">Certificate of Participation</h1>
        <p class="text-slate-500 text-sm md:text-lg mb-4 md:mb-8">This certificate is awarded to</p>
        
        <div class="relative inline-block mx-auto mb-4 md:mb-8 w-full max-w-md md:max-w-none">
            <h2 class="text-2xl md:text-4xl font-bold px-4 md:px-8 pb-2 text-slate-900 border-b-2 border-slate-300 w-full md:min-w-[400px] md:w-auto inline-block break-words">{{ cert.recipient_name }}</h2>
            <!-- Decorative dots on line -->
            <div class="hidden md:block absolute bottom-[-5px] left-0 w-2 h-2 rounded-full bg-slate-300"></div>
            <div class="hidden md:block absolute bottom-[-5px] right-0 w-2 h-2 rounded-full bg-slate-300"></div>
        </div>

        <p class="w-full max-w-3xl mx-auto text-slate-600 leading-relaxed px-2 md:px-12 text-sm md:text-base">
            {{ cert.certificate_templates.description || 'For participating in the event. This highlights their dedication to learning and growth within the tech community while making an impact in the society.' }}
        </p>
    </div>

    <!-- Footer Illustration & Info -->
    <div class="flex flex-col md:flex-row justify-between items-center md:items-end mt-auto relative pt-8 md:pt-12 gap-6 md:gap-0">
        <!-- Left Illustration Placeholder -->
        <div class="w-1/2 md:w-1/4 h-24 md:h-32 relative order-2 md:order-1">
             <!-- Using a generic undraw-like image if available, else CSS shapes -->
             <img src="https://img.freepik.com/free-vector/team-checklist-concept-illustration_114360-10159.jpg?w=360" class="object-contain h-full mix-blend-multiply opacity-80 mx-auto md:mx-0" alt="Collaboration" />
        </div>

        <!-- Center ID -->
        <div class="flex flex-col items-center order-1 md:order-2">
            <!-- QR Code (Mobile Only Position) -->
            <div class="md:hidden mb-4 p-1 bg-white border border-slate-100 rounded">
                <img :src="qrSrc" class="w-24 h-24" />
            </div>
            
            <div class="text-[10px] md:text-xs text-slate-400 font-bold mb-1">Certificate ID: {{ cert.id }}</div>
            <div class="text-[10px] md:text-xs text-slate-400">{{ new Date(cert.issue_date).toLocaleDateString() }}</div>
        </div>
        
        <!-- Right Illustration Placeholder -->
        <div class="w-1/2 md:w-1/4 h-24 md:h-32 flex justify-center md:justify-end order-3">
             <img src="https://img.freepik.com/free-vector/team-goals-concept-illustration_114360-5175.jpg?w=360" class="object-contain h-full mix-blend-multiply opacity-80" alt="Success" />
        </div>
    </div>

    <!-- QR Code (Desktop Absolute Position) -->
    <div class="hidden md:block absolute bottom-4 right-4 bg-white p-1">
        <img :src="qrSrc" class="w-16 h-16" />
    </div>

  </div>
</template>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Product+Sans:wght@400;700&display=swap');

.font-sans {
    font-family: 'Product Sans', 'Inter', sans-serif;
}
</style>
