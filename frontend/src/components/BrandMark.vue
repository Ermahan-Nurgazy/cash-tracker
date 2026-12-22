<template>
  <!-- Знак приложения: кольцо из долей, как на диаграмме расходов -->
  <svg class="brand-mark" viewBox="0 0 32 32" aria-hidden="true">
    <path d="M16 2a14 14 0 0 1 14 14h-9a5 5 0 0 0-5-5Z" />
    <path d="M30 18.5A14 14 0 0 1 18.5 30v-9.2a5 5 0 0 0 2.3-2.3Z" opacity="0.55" />
    <path d="M16 30A14 14 0 0 1 13.5 2.2v9.3a5 5 0 0 0 2.5 9.5Z" opacity="0.8" />
  </svg>
</template>

<style scoped>
.brand-mark {
  width: 2rem;
  height: 2rem;
  flex-shrink: 0;
  fill: var(--p-primary-color);
}
</style>
