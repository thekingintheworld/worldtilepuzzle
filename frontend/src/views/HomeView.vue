<script setup lang="ts">
import { onMounted, ref } from 'vue'
import api from '@/services/api'

const backend = ref<'checking' | 'connected' | 'error'>('checking')
const database = ref('unknown')

onMounted(async () => {
  try {
    const { data } = await api.get('/health')
    backend.value = 'connected'
    database.value = data.database
  } catch {
    backend.value = 'error'
  }
})
</script>

<template>
  <main>
    <h1>World Tile Puzzle</h1>
    <p v-if="backend === 'checking'">Checking backend...</p>
    <p v-else-if="backend === 'connected'">Backend connected ✅</p>
    <p v-else>Backend not reachable ❌ (is NestJS running on port 3000?)</p>
    <p v-if="backend === 'connected'">
      Database: {{ database === 'connected' ? 'connected ✅' : 'disconnected ❌' }}
    </p>
  </main>
</template>
