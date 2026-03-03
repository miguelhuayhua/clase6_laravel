<template>
  <div class="bg-white p-8 rounded-xl shadow-lg border border-gray-100">
    <h1 class="text-3xl font-extrabold text-gray-900 mb-4 font-outfit">¡Bienvenidos a Vue con Oracle!</h1>
    <p class="text-gray-600 leading-relaxed text-lg">
      Tu aplicación Laravel ahora está corriendo una **SPA (Single Page Application)**.
      La navegación entre páginas es instantánea gracias a **Vue Router**.
    </p>
    <div class="mt-8 flex gap-4">
      <router-link to="/products" class="px-6 py-3 bg-blue-600 text-white rounded-lg font-bold hover:bg-blue-700 transition-all shadow-md">
        Gestionar Productos
      </router-link>
    </div>
  </div>
</template>

<script setup>
</script>
