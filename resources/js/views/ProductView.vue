<template>
  <div class="max-w-4xl mx-auto py-12 px-6">
    <header class="mb-12 border-b pb-6 flex justify-between items-end">
      <div>
        <h1 class="text-2xl font-semibold text-gray-900">Inventario Oracle DB</h1>
        <p class="text-sm text-gray-500 mt-1">Gestión de productos en tiempo real desde Docker</p>
      </div>
      <button @click="fetchProducts" :class="{'animate-spin': loading}" class="p-2 text-gray-400 hover:text-blue-600 transition-colors">
        <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 4v5h.582m15.356 2A8.001 8.001 0 004.582 9m0 0H9m11 11v-5h-.581m0 0a8.003 8.003 0 01-15.357-2m15.357 2H15" />
        </svg>
      </button>
    </header>

    <!-- Formulario Minimalista -->
    <div class="grid grid-cols-1 md:grid-cols-3 gap-4 mb-12 items-end">
      <div class="space-y-1">
        <label class="text-xs font-medium text-gray-400 uppercase tracking-widest">Nombre</label>
        <input v-model="form.name" type="text" placeholder="Ej. Monitor 4K" class="w-full border-b border-gray-200 focus:border-blue-500 bg-transparent py-2 outline-none transition-all text-sm">
      </div>
      <div class="space-y-1">
        <label class="text-xs font-medium text-gray-400 uppercase tracking-widest">Precio (USD)</label>
        <input v-model.number="form.price" type="number" placeholder="0.00" class="w-full border-b border-gray-200 focus:border-blue-500 bg-transparent py-2 outline-none transition-all text-sm">
      </div>
      <button @click="addProduct" :disabled="submitting || !form.name" class="h-10 px-6 text-sm font-medium bg-gray-900 text-white hover:bg-black disabled:bg-gray-200 disabled:text-gray-400 transition-all">
        {{ submitting ? 'Guardando...' : 'Registrar Producto' }}
      </button>
    </div>

    <!-- Lista -->
    <div class="space-y-1">
      <div v-if="loading" class="py-20 text-center text-sm text-gray-400 animate-pulse">Consultando base de datos Oracle...</div>
      
      <div v-else-if="products.length === 0" class="py-20 border-2 border-dashed border-gray-100 rounded text-center text-sm text-gray-400">
        No se encontraron registros en la tabla.
      </div>
      
      <div v-else class="divide-y divide-gray-100">
        <div v-for="product in products" :key="product.id" class="py-4 flex justify-between items-center group">
          <div class="flex gap-4 items-center">
            <span class="text-[10px] font-mono text-gray-300">#{{ product.id }}</span>
            <span class="text-sm font-medium text-gray-800">{{ product.name }}</span>
          </div>
          <div class="flex items-center gap-8">
            <span class="text-sm font-semibold text-gray-900">${{ formatPrice(product.price) }}</span>
            <button @click="deleteProduct(product.id)" class="opacity-0 group-hover:opacity-100 text-[10px] font-bold text-red-400 hover:text-red-600 transition-all uppercase tracking-tighter">Eliminar</button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue';

const products = ref([]);
const loading = ref(true);
const submitting = ref(false);
const form = ref({ name: '', price: null });

function formatPrice(p) { return p ? parseFloat(p).toFixed(2) : '0.00'; }

async function fetchProducts() {
  loading.value = true;
  try {
    const r = await fetch('/api/products');
    if (r.ok) products.value = await r.json();
    else throw new Error('API Error');
  } catch (e) {
    console.error(e);
  } finally {
    loading.value = false;
  }
}

async function addProduct() {
  if (!form.value.name || !form.value.price) return;
  submitting.value = true;
  try {
    const r = await fetch('/api/products', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]')?.getAttribute('content')
      },
      body: JSON.stringify(form.value)
    });
    if (r.ok) {
      form.value = { name: '', price: null };
      fetchProducts();
    } else {
      const data = await r.json();
      alert('Error en Oracle: ' + (data.error || 'No se pudo guardar'));
    }
  } catch (e) {
    alert('Error al guardar en Oracle');
  } finally {
    submitting.value = false;
  }
}

async function deleteProduct(id) {
  if (!confirm('¿Eliminar registro?')) return;
  try {
    const r = await fetch(`/api/products/${id}`, {
      method: 'DELETE',
      headers: { 'X-CSRF-TOKEN': document.querySelector('meta[name="csrf-token"]')?.getAttribute('content') }
    });
    if (r.ok) fetchProducts();
  } catch (e) {}
}

onMounted(fetchProducts);
</script>
