<script setup lang="ts">
import Button from 'primevue/button'
import Column from 'primevue/column'
import DataTable, { type DataTablePageEvent } from 'primevue/datatable'
import Message from 'primevue/message'
import { onMounted } from 'vue'
import { RouterLink } from 'vue-router'
import { RECENT_PER_PAGE, useRecentTransactionsStore } from '@/stores/recentTransactions'
import type { Transaction } from '@/types/api'
import { formatDate, formatMoney } from '@/utils/format'

const store = useRecentTransactionsStore()

function onPage(event: DataTablePageEvent) {
  void store.setPage(event.page + 1)
}

onMounted(() => void store.load())
</script>

<template>
  <section aria-labelledby="recent">
    <div class="panel__head">
      <h2 id="recent" class="panel__title">Последние операции</h2>
      <RouterLink :to="{ name: 'transactions' }" class="all" data-test="all-transactions">
        Все операции <i class="pi pi-angle-right" />
      </RouterLink>
    </div>

    <Message v-if="store.error" severity="error" :closable="false" data-test="recent-error">
      {{ store.error }}
      <!-- С первой страницы: после ошибки на дальней странице иначе не вернуться к началу списка -->
      <Button label="Повторить" text size="small" @click="store.setPage(1)" />
    </Message>

    <!-- Узкая колонка: одна ячейка на операцию вместо пяти столбцов -->
    <DataTable
      v-else
      :value="store.items"
      data-key="id"
      lazy
      :paginator="store.total > RECENT_PER_PAGE"
      :rows="RECENT_PER_PAGE"
      :total-records="store.total"
      :first="(store.page - 1) * RECENT_PER_PAGE"
      :loading="store.loading"
      :show-headers="false"
      paginator-template="PrevPageLink CurrentPageReport NextPageLink"
      current-page-report-template="{currentPage} из {totalPages}"
      class="recent"
      data-test="recent"
      @page="onPage"
    >
      <template #empty>
        <p class="muted" data-test="recent-empty">Операций пока нет.</p>
      </template>

      <Column>
        <template #body="{ data }: { data: Transaction }">
          <div class="op">
            <span
              class="op__icon"
              :style="{ '--category': data.category.color ?? 'var(--p-surface-400)' }"
            >
              <i :class="['pi', data.category.icon ?? 'pi-tag']" />
            </span>
            <span class="op__text">
              <span class="op__name">{{ data.category.name }}</span>
              <span class="op__meta"
                >{{ formatDate(data.occurred_at) }}, {{ data.account.name }}</span
              >
              <span v-if="data.note" class="op__meta">{{ data.note }}</span>
            </span>
            <span :class="['op__amount', { 'op__amount--income': data.type === 'income' }]">
              {{ formatMoney(data.amount, data.account.currency, data.type) }}
            </span>
          </div>
        </template>
      </Column>
    </DataTable>
  </section>
</template>

<style scoped>
.all {
  display: inline-flex;
  align-items: center;
  gap: 0.25rem;
  color: var(--p-text-muted-color);
  font-size: 0.8125rem;
  text-decoration: none;
  white-space: nowrap;
}

.all:hover {
  color: var(--p-text-color);
}

.recent {
  padding: 0;
  border: 0;
  border-radius: 0;
  background: transparent;
}

.recent :deep(table) {
  width: 100%;
  table-layout: fixed;
}

.recent :deep(.p-datatable-tbody > tr > td) {
  padding: 0.5rem 0;
  border: 0;
}

.op {
  display: flex;
  align-items: center;
  gap: 0.75rem;
}

.op__icon {
  display: grid;
  width: 2.5rem;
  height: 2.5rem;
  flex-shrink: 0;
  place-items: center;
  border-radius: 50%;
  background: color-mix(in srgb, var(--category) 30%, transparent);
}

.op__text {
  display: flex;
  min-width: 0;
  flex: 1;
  flex-direction: column;
}

.op__meta {
  color: var(--p-text-muted-color);
  font-size: 0.75rem;
  overflow-wrap: anywhere;
}

.op__name {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.op__name {
  font-size: 0.9375rem;
  font-weight: 500;
}

.op__amount {
  font-size: 0.875rem;
  font-weight: 600;
  white-space: nowrap;
}

.op__amount--income {
  color: var(--p-primary-color);
}
</style>
