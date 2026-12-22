<script setup lang="ts">
import { computed } from 'vue'
import type { CategoryBar } from '@/utils/dashboard'
import { formatMoney } from '@/utils/format'

const props = defineProps<{
  /** Категории по убыванию суммы, не больше восьми (см. buildCategoryBars) */
  items: CategoryBar[]
  /** Сумма расходов месяца для центра кольца */
  total: string
  currency: string
}>()

const LENGTH = 2 * Math.PI * 40
const WIDTH = 10

const color = (index: number) => `var(--viz-slot-${(index % 8) + 1})`

/** Скруглённые концы съедают мелкие доли, поэтому при них кольцо рисуется с прямыми */
const round = computed(() => props.items.every((item) => item.share >= 8))

const arcs = computed(() => {
  let passed = 0
  return props.items.map((item, index) => {
    const full = (item.share / 100) * LENGTH
    const gap = props.items.length === 1 ? 0 : round.value ? WIDTH + 3 : 1.5
    const arc = {
      key: item.key,
      color: color(index),
      dash: `${Math.max(full - gap, 0.5)} ${LENGTH}`,
      offset: -(passed + gap / 2),
    }
    passed += full
    return arc
  })
})

const money = (amount: string) => formatMoney(amount, props.currency)
</script>

<template>
  <div class="donut">
    <div class="donut__ring">
      <svg viewBox="0 0 100 100" aria-hidden="true">
        <circle
          v-for="arc in arcs"
          :key="arc.key"
          cx="50"
          cy="50"
          r="40"
          fill="none"
          :style="{ stroke: arc.color }"
          :stroke-width="WIDTH"
          :stroke-linecap="round ? 'round' : 'butt'"
          :stroke-dasharray="arc.dash"
          :stroke-dashoffset="arc.offset"
          transform="rotate(-90 50 50)"
        />
      </svg>
      <div class="donut__center">
        <strong :class="{ 'donut__total--long': money(total).length > 12 }">
          {{ money(total) }}
        </strong>
        <span>всего за месяц</span>
      </div>
    </div>

    <ul class="donut__legend" data-test="bars">
      <li
        v-for="(item, index) in items"
        :key="item.key"
        :title="`${item.name}: ${money(item.total)} (${item.share}%, операций: ${item.count})`"
      >
        <i :style="{ background: color(index) }" />
        <span class="donut__name">{{ item.name }}</span>
        <span class="donut__share">{{ item.share }}%</span>
        <span class="donut__value">{{ money(item.total) }}</span>
      </li>
    </ul>
  </div>
</template>

<style scoped>
.donut {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: center;
  gap: 1.25rem 1.5rem;
}

.donut__ring {
  position: relative;
  width: 12rem;
  aspect-ratio: 1;
  flex-shrink: 0;
}

.donut__center {
  position: absolute;
  inset: 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  text-align: center;
}

.donut__center strong {
  font-size: 1.125rem;
  font-weight: 600;
}

.donut__center .donut__total--long {
  font-size: 0.875rem;
}

.donut__center span {
  color: var(--p-text-muted-color);
  font-size: 0.75rem;
}

.donut__legend {
  display: flex;
  min-width: 12rem;
  flex: 1;
  flex-direction: column;
  gap: 0.75rem;
  margin: 0;
  padding: 0;
  list-style: none;
}

.donut__legend li {
  display: grid;
  grid-template-columns: auto minmax(0, 1fr) auto;
  align-items: center;
  column-gap: 0.625rem;
  font-size: 0.875rem;
}

.donut__legend i {
  width: 0.5rem;
  height: 0.5rem;
  border-radius: 50%;
}

.donut__name {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  font-weight: 500;
}

.donut__share {
  color: var(--p-text-muted-color);
}

.donut__value {
  grid-column: 2 / -1;
  color: var(--p-text-muted-color);
}
</style>
