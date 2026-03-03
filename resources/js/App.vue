<template>
  <div class="min-h-screen bg-gray-50 text-gray-900 font-sans selection:bg-orange-100 selection:text-orange-900">
    <header class="bg-white border-b sticky top-0 z-50 backdrop-blur-md bg-white/80">
      <div class="max-w-6xl mx-auto px-6 py-4 flex justify-between items-center">
        <div class="flex items-center gap-3">
          <div class="w-10 h-10 bg-orange-600 rounded-lg flex items-center justify-center shadow-lg shadow-orange-200">
            <span class="text-white font-black text-xl">O</span>
          </div>
          <h1 class="font-black text-2xl tracking-tighter">Mi Primera <span class="text-orange-600 underline decoration-orange-300">API</span></h1>
        </div>
        
        <nav class="flex gap-2">
          <router-link to="/" 
            class="px-4 py-2 rounded-lg font-bold transition-all"
            active-class="bg-orange-600 text-white shadow-md shadow-orange-100"
            inactive-class="hover:bg-gray-100 text-gray-600">
            Inicio
          </router-link>
          
          <router-link to="/products" 
            class="px-4 py-2 rounded-lg font-bold transition-all"
            active-class="bg-orange-600 text-white shadow-md shadow-orange-100"
            inactive-class="hover:bg-gray-100 text-gray-600">
            Productos
          </router-link>
        </nav>
      </div>
    </header>

    <main class="max-w-6xl mx-auto p-10 mt-6 slide-in">
      <router-view v-slot="{ Component }">
        <transition name="fade" mode="out-in">
          <component :is="Component" />
        </transition>
      </router-view>
    </main>
  </div>
</template>

<style>
.fade-enter-active, .fade-leave-active {
  transition: opacity 0.3s ease, transform 0.3s ease;
}
.fade-enter-from, .fade-leave-to {
  opacity: 0;
  transform: translateY(10px);
}

.slide-in {
  animation: slideUp 0.6s cubic-bezier(0.23, 1, 0.32, 1) forwards;
}

@keyframes slideUp {
  from { opacity: 0; transform: translateY(20px); }
  to { opacity: 1; transform: translateY(0); }
}
</style>
