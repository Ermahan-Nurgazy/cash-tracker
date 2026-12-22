<script setup lang="ts">
import Button from 'primevue/button'
import Drawer from 'primevue/drawer'
import { ref, watch } from 'vue'
import { RouterLink, RouterView, useRoute } from 'vue-router'
import BrandMark from '@/components/BrandMark.vue'
import UserMenu from '@/components/UserMenu.vue'
import { navItems } from './nav'

const route = useRoute()

/** Меню на узких экранах открывается в выдвижной панели */
const menuOpen = ref(false)

watch(
  () => route.fullPath,
  () => {
    menuOpen.value = false
  },
)
</script>

<template>
  <div class="layout">
    <header class="layout__header">
      <Button
        class="layout__burger"
        icon="pi pi-bars"
        severity="secondary"
        text
        rounded
        aria-label="Открыть меню"
        data-test="burger"
        @click="menuOpen = true"
      />
      <RouterLink :to="{ name: 'dashboard' }" class="layout__brand">
        <BrandMark />
        <span>Трекер расходов</span>
      </RouterLink>
      <!-- Название раздела есть крупно на самой странице, здесь — только для скринридера -->
      <span class="layout__title">{{ route.meta.title ?? '' }}</span>

      <div class="layout__actions">
        <UserMenu />
      </div>
    </header>

    <div class="layout__body">
      <aside class="layout__sidebar" data-test="sidebar">
        <nav class="layout__nav" aria-label="Основное меню">
          <RouterLink
            v-for="item in navItems"
            :key="item.name"
            :to="{ name: item.name }"
            class="layout__link"
            :active-class="item.name === 'dashboard' ? '' : 'layout__link--active'"
            exact-active-class="layout__link--active"
          >
            <i :class="item.icon" />
            <span>{{ item.label }}</span>
          </RouterLink>
        </nav>
      </aside>

      <Drawer v-model:visible="menuOpen" header="Трекер расходов" class="layout__drawer">
        <nav class="layout__nav" aria-label="Основное меню">
          <RouterLink
            v-for="item in navItems"
            :key="item.name"
            :to="{ name: item.name }"
            class="layout__link"
            :active-class="item.name === 'dashboard' ? '' : 'layout__link--active'"
            exact-active-class="layout__link--active"
          >
            <i :class="item.icon" />
            <span>{{ item.label }}</span>
          </RouterLink>
        </nav>
      </Drawer>

      <main class="layout__content">
        <RouterView />
      </main>
    </div>
  </div>
</template>

<style scoped>
.layout {
  display: flex;
  max-width: 96rem;
  min-height: 100vh;
  flex-direction: column;
  margin: 0 auto;
}

.layout__header {
  position: relative;
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 1rem;
}

.layout__brand {
  display: flex;
  align-items: center;
  gap: 0.625rem;
  color: var(--p-text-color);
  font-weight: 600;
  text-decoration: none;
}

.layout__title {
  position: absolute;
  overflow: hidden;
  width: 1px;
  height: 1px;
  clip-path: inset(50%);
  white-space: nowrap;
}

.layout__actions {
  margin-left: auto;
}

.layout__body {
  display: flex;
  flex: 1;
  align-items: flex-start;
}

.layout__sidebar {
  position: sticky;
  z-index: 10;
  top: 1rem;
  display: none;
  flex-shrink: 0;
  margin-left: 1.25rem;
}

.layout__nav {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
}

.layout__link {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.75rem 1rem;
  border-radius: 999px;
  color: var(--p-text-color);
  text-decoration: none;
}

.layout__link:hover {
  background: var(--app-card-soft);
}

.layout__link:focus-visible {
  outline: 2px solid var(--p-primary-color);
  outline-offset: 2px;
}

.layout__link--active,
.layout__link--active:hover {
  background: var(--p-primary-color);
  color: var(--p-primary-contrast-color);
  font-weight: 600;
}

/* Боковая «капсула» со значками; подпись раздела всплывает при наведении и фокусе */
.layout__sidebar .layout__nav {
  padding: 0.375rem;
  border: 1px solid var(--app-border);
  border-radius: 999px;
  background: var(--app-card);
}

.layout__sidebar .layout__link {
  position: relative;
  width: 3rem;
  height: 3rem;
  justify-content: center;
  padding: 0;
}

.layout__sidebar .layout__link--active {
  background: var(--p-text-color);
  color: var(--app-bg);
}

.layout__sidebar .layout__link i {
  font-size: 1.125rem;
}

.layout__sidebar .layout__link span {
  position: absolute;
  left: calc(100% + 0.75rem);
  padding: 0.375rem 0.75rem;
  border-radius: 999px;
  background: var(--p-text-color);
  color: var(--app-bg);
  font-size: 0.8125rem;
  font-weight: 500;
  white-space: nowrap;
  opacity: 0;
  pointer-events: none;
}

.layout__sidebar .layout__link:hover span,
.layout__sidebar .layout__link:focus-visible span {
  opacity: 1;
}

.layout__content {
  min-width: 0;
  flex: 1;
  padding: 0 1rem 2rem;
}

/* Широкий экран: постоянное боковое меню вместо выдвижной панели */
@media (min-width: 992px) {
  .layout__header {
    padding: 1.5rem 1.5rem 1.25rem;
  }

  .layout__sidebar {
    display: block;
  }

  .layout__burger {
    display: none;
  }

  .layout__content {
    padding: 0 1.5rem 2rem;
  }
}
</style>
