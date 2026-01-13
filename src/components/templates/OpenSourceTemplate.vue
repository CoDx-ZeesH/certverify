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
  <div class="bg-white w-full max-w-5xl aspect-[1.414/1] shadow-2xl overflow-hidden relative font-sans flex flex-col p-12 text-center text-slate-800">
    
    <!-- Top Decorative Elements (Placeholders for the doodle lines) -->
    <div class="absolute top-0 left-0 w-32 h-32 opacity-50 pointer-events-none">
       <!-- Abstract bulb doodle placeholder -->
       <svg viewBox="0 0 100 100" class="w-full h-full text-yellow-400 fill-current">
          <circle cx="30" cy="30" r="15" />
          <path stroke="currentColor" stroke-width="2" d="M30 45 L 30 80" />
       </svg>
    </div>

    <!-- Header Section -->
    <div class="flex justify-between items-start mb-8">
        <div class="w-1/3"></div> <!-- Spacer -->
        
        <div class="flex-1 flex flex-col items-center">
             <!-- Main Org Logo (Solution Challenge style) -->
             <div class="flex items-center justify-center gap-2 mb-2">
                <img v-if="cert.certificate_templates.organizations.logo_url" :src="cert.certificate_templates.organizations.logo_url" class="h-16 object-contain" />
                <div v-else class="text-2xl font-bold flex gap-2">
                    <div class="w-8 h-8 bg-red-500 rounded-full"></div>
                    <div class="w-8 h-8 bg-green-500 rounded-full"></div>
                    <div class="w-8 h-8 bg-blue-500 rounded-full"></div>
                </div>
             </div>
             <p class="text-xs uppercase tracking-widest text-slate-500">Presented By <span class="font-bold text-slate-700">{{ cert.certificate_templates.organizations.name }}</span></p>
        </div>

        <div class="w-1/3 flex justify-end">
            <!-- Power By Logo Placeholder -->
            <div class="text-right">
                <p class="text-[10px] text-slate-400 uppercase">Powered by</p>
                <div class="font-bold text-blue-800 text-lg tracking-tighter">H2S</div>
            </div>
        </div>
    </div>

    <!-- Main Content -->
    <div class="flex-1 flex flex-col justify-center py-8 z-10">
        <h1 class="text-5xl font-black uppercase mb-4 tracking-tight">Certificate of Participation</h1>
        <p class="text-slate-500 text-lg mb-8">This certificate is awarded to</p>
        
        <div class="relative inline-block mx-auto mb-8">
            <h2 class="text-4xl font-bold px-8 pb-2 text-slate-900 border-b-2 border-slate-300 min-w-[400px]">{{ cert.recipient_name }}</h2>
            <!-- Decorative dots on line -->
            <div class="absolute bottom-[-5px] left-0 w-2 h-2 rounded-full bg-slate-300"></div>
            <div class="absolute bottom-[-5px] right-0 w-2 h-2 rounded-full bg-slate-300"></div>
        </div>

        <p class="max-w-3xl mx-auto text-slate-600 leading-relaxed px-12">
            {{ cert.certificate_templates.description || 'For participating in the event. This highlights their dedication to learning and growth within the tech community while making an impact in the society.' }}
        </p>
    </div>

    <!-- Footer Illustration & Info -->
    <div class="flex justify-between items-end mt-auto relative pt-12">
        <!-- Left Illustration Placeholder -->
        <div class="w-1/4 h-32 relative">
             <!-- Using a generic undraw-like image if available, else CSS shapes -->
             <img src="https://img.freepik.com/free-vector/team-checklist-concept-illustration_114360-10159.jpg?w=360" class="object-contain h-full mix-blend-multiply opacity-80" alt="Collaboration" />
        </div>

        <!-- Center ID -->
        <div class="flex flex-col items-center">
            <div class="text-xs text-slate-400 font-bold mb-1">Certificate ID: {{ cert.id }}</div>
            <div class="text-xs text-slate-400">{{ new Date(cert.issue_date).toLocaleDateString() }}</div>
        </div>
        
        <!-- Right Illustration Placeholder -->
        <div class="w-1/4 h-32 flex justify-end">
             <img src="https://img.freepik.com/free-vector/team-goals-concept-illustration_114360-5175.jpg?w=360" class="object-contain h-full mix-blend-multiply opacity-80" alt="Success" />
        </div>
    </div>

    <!-- QR Code (Absolute or Corner) -->
    <div class="absolute bottom-4 right-4 bg-white p-1">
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
