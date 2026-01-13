<script setup>
</script>

<template>
  <div>
    <h1 class="text-3xl font-bold text-slate-800 mb-6">Organization Settings</h1>

    <div class="bg-white p-8 rounded-xl shadow-sm border border-slate-100 max-w-2xl">
      <form class="flex flex-col gap-6">
        <div>
           <label class="block text-sm font-medium text-slate-700 mb-1">Organization Name</label>
           <input type="text" class="w-full p-3 border rounded-lg focus:ring-2 focus:ring-primary" placeholder="e.g. Acme Corp" />
        </div>
        
        <div>
           <label class="block text-sm font-medium text-slate-700 mb-1">Website</label>
           <input type="url" class="w-full p-3 border rounded-lg focus:ring-2 focus:ring-primary" placeholder="https://acme.com" />
        </div>

        <div>
           <label class="block text-sm font-medium text-slate-700 mb-1">Logo URL</label>
           <div class="flex gap-4 items-center">
              <div class="w-16 h-16 bg-slate-100 rounded-lg flex items-center justify-center text-slate-400">Logo</div>
              <button type="button" class="text-sm text-primary font-bold hover:underline">Upload</button>
           </div>
        </div>

        <button class="bg-slate-900 text-white py-3 rounded-lg font-bold hover:bg-slate-800 transition self-start px-8">Save Changes</button>
      </form>
    </div>
  </div>
</template>
