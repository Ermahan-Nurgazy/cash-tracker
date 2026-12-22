<script setup lang="ts">
import Button from 'primevue/button'
import Message from 'primevue/message'
import SelectButton from 'primevue/selectbutton'
import { useToast } from 'primevue/usetoast'
import { computed, onMounted, ref, watch } from 'vue'
import { RouterLink } from 'vue-router'
import { toApiError } from '@/api/errors'
import CategoryDonut from '@/components/CategoryDonut.vue'
import CategoryFormDialog from '@/components/CategoryFormDialog.vue'
import MonthlyChart from '@/components/MonthlyChart.vue'
import RecentTransactions from '@/components/RecentTransactions.vue'
import TransactionFormDialog from '@/components/TransactionFormDialog.vue'
import { useAccountsStore } from '@/stores/accounts'
import { useCategoriesStore } from '@/stores/categories'
import { useDashboardStore } from '@/stores/dashboard'
import { useRecentTransactionsStore } from '@/stores/recentTransactions'
import type { TransactionType } from '@/types/api'
import {
  buildCategoryBars,
  collectCurrencies,
  expenseChangePercent,
  hasActivity,
  monthlyRows,
  summarizeMonth,
} from '@/utils/dashboard'
import { EXPENSE_LABEL, INCOME_LABEL } from '@/utils/charts'
import { formatMoney } from '@/utils/format'
import { currentMonth, monthLabel, shiftMonth } from '@/utils/months'

const store = useDashboardStore()

const selectedCurrency = ref<string | null>(null)
const showTable = ref(false)

const currencies = computed(() =>
  collectCurrencies(store.monthly, store.categories, store.balances),
)

// Валюта по умолчанию — первая; если выбранная исчезла из данных, берём первую из оставшихся
watch(
  currencies,
  (list) => {
    if (selectedCurrency.value === null || !list.includes(selectedCurrency.value)) {
      selectedCurrency.value = list[0] ?? null
    }
  },
  { immediate: true },
)

const currency = computed(() => selectedCurrency.value ?? '')

const summary = computed(() => summarizeMonth(store.monthly, currency.value, store.month))
const change = computed(() => expenseChangePercent(summary.value))
const bars = computed(() => buildCategoryBars(store.categories, currency.value))
const rows = computed(() => monthlyRows(store.monthly, currency.value))
const accounts = computed(
  () => store.balances?.accounts.filter((account) => account.currency === currency.value) ?? [],
)
const accountsTotal = computed(
  () => store.balances?.totals.find((item) => item.currency === currency.value)?.balance ?? '0.00',
)

const isCurrent = computed(() => store.month >= currentMonth())
const hasData = computed(() => currencies.value.length > 0)

const money = (amount: string) => formatMoney(amount, currency.value)

function go(delta: number) {
  void store.setMonth(shiftMonth(store.month, delta))
}

function goCurrent() {
  void store.setMonth(currentMonth())
}

// --- Быстрые действия: новая операция или категория прямо с главного экрана ---

const accountsStore = useAccountsStore()
const categoriesStore = useCategoriesStore()
const recent = useRecentTransactionsStore()
const toast = useToast()

const referenceError = ref('')
const transactionDialog = ref(false)
const transactionType = ref<TransactionType>('expense')
const categoryDialog = ref(false)

const noAccounts = computed(() => accountsStore.loaded && accountsStore.items.length === 0)
/** Пока справочники не загружены, форма операции открылась бы с пустыми списками счетов и категорий */
const referencesReady = computed(() => accountsStore.loaded && categoriesStore.loaded)

/** Справочники нужны форме операции: счета и категории грузятся один раз */
async function loadReferences(): Promise<boolean> {
  referenceError.value = ''
  try {
    await Promise.all([accountsStore.load(), categoriesStore.load()])
    return true
  } catch (e) {
    referenceError.value = toApiError(e).message
    return false
  }
}

async function addTransaction(type: TransactionType) {
  if (!(await loadReferences()) || !referencesReady.value || noAccounts.value) return
  transactionType.value = type
  transactionDialog.value = true
}

function onTransactionSaved() {
  toast.add({ severity: 'success', summary: 'Операция добавлена', life: 2500 })
  void store.load()
  // Новая операция попадает в начало списка: возвращаемся на первую страницу, иначе её не видно
  void recent.setPage(1)
}

function onCategorySaved() {
  toast.add({ severity: 'success', summary: 'Категория добавлена', life: 2500 })
}

onMounted(() => {
  void store.load()
  void loadReferences()
})
</script>

<template>
  <div class="dash">
    <div class="dash__main">
      <div class="page__head dash__head">
        <h1 class="page__title">Дашборд</h1>

        <div class="month" role="group" aria-label="Выбор месяца">
          <Button
            icon="pi pi-chevron-left"
            severity="secondary"
            text
            rounded
            aria-label="Предыдущий месяц"
            data-test="prev"
            @click="go(-1)"
          />
          <span class="month__label" data-test="month">{{ monthLabel(store.month) }}</span>
          <Button
            icon="pi pi-chevron-right"
            severity="secondary"
            text
            rounded
            aria-label="Следующий месяц"
            :disabled="isCurrent"
            data-test="next"
            @click="go(1)"
          />
          <Button
            v-if="!isCurrent"
            label="Текущий"
            severity="secondary"
            text
            size="small"
            data-test="current"
            @click="goCurrent"
          />
        </div>
      </div>

      <div class="toolbar">
        <div class="quick" role="group" aria-label="Быстрые действия">
          <Button
            label="Расход"
            icon="pi pi-minus"
            :disabled="noAccounts || !referencesReady"
            data-test="add-expense"
            @click="addTransaction('expense')"
          />
          <Button
            label="Доход"
            icon="pi pi-plus"
            severity="secondary"
            :disabled="noAccounts || !referencesReady"
            data-test="add-income"
            @click="addTransaction('income')"
          />
          <Button
            label="Категория"
            icon="pi pi-tag"
            severity="secondary"
            data-test="add-category"
            @click="categoryDialog = true"
          />
        </div>

        <SelectButton
          v-if="currencies.length > 1"
          v-model="selectedCurrency"
          :options="currencies"
          :allow-empty="false"
          aria-label="Валюта"
          data-test="currency"
        />
      </div>

      <p v-if="noAccounts" class="muted" data-test="no-accounts">
        Чтобы добавлять операции, сначала заведите
        <RouterLink :to="{ name: 'accounts' }">счёт</RouterLink>.
      </p>

      <Message v-if="referenceError" severity="error" :closable="false" data-test="reference-error">
        Не удалось загрузить счета и категории: {{ referenceError }}
        <Button label="Повторить" text size="small" @click="loadReferences" />
      </Message>

      <Message v-if="store.error" severity="error" :closable="false" data-test="error">
        {{ store.error }}
        <Button label="Повторить" text size="small" @click="store.load()" />
      </Message>

      <p v-else-if="store.loading && !store.monthly" class="muted" data-test="loading">Загрузка…</p>

      <Message
        v-else-if="!hasData && !store.loading"
        severity="info"
        :closable="false"
        data-test="empty"
      >
        Данных пока нет. Заведите счёт в разделе
        <RouterLink :to="{ name: 'accounts' }">«Счета»</RouterLink> и добавьте первые
        <RouterLink :to="{ name: 'transactions' }">операции</RouterLink>.
      </Message>

      <template v-if="hasData">
        <section
          class="panel viz"
          :class="{ 'is-loading': store.loading }"
          aria-labelledby="dynamics"
        >
          <div class="panel__head">
            <h2 id="dynamics" class="panel__title">Динамика за 12 месяцев</h2>
            <Button
              :label="showTable ? 'График' : 'Таблица'"
              :icon="showTable ? 'pi pi-chart-bar' : 'pi pi-table'"
              severity="secondary"
              text
              size="small"
              data-test="toggle-table"
              @click="showTable = !showTable"
            />
          </div>

          <p v-if="!hasActivity(rows)" class="muted" data-test="no-dynamics">
            За этот период операций нет.
          </p>
          <template v-else>
            <ul class="legend" aria-label="Обозначения">
              <li><i class="legend__swatch legend__swatch--income" />{{ INCOME_LABEL }}</li>
              <li><i class="legend__swatch legend__swatch--expense" />{{ EXPENSE_LABEL }}</li>
            </ul>

            <div v-if="showTable" class="table-scroll">
              <table class="table" data-test="table">
                <thead>
                  <tr>
                    <th>Месяц</th>
                    <th>{{ INCOME_LABEL }}</th>
                    <th>{{ EXPENSE_LABEL }}</th>
                    <th>Итог</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-for="row in rows" :key="row.month">
                    <td>{{ row.month }}</td>
                    <td>{{ money(row.income) }}</td>
                    <td>{{ money(row.expense) }}</td>
                    <td>{{ money(row.balance) }}</td>
                  </tr>
                </tbody>
              </table>
            </div>
            <MonthlyChart v-else :rows="rows" :currency="currency" data-test="chart" />
          </template>
        </section>

        <div class="lower viz" :class="{ 'is-loading': store.loading }">
          <section class="panel" aria-labelledby="by-category">
            <div class="panel__head">
              <h2 id="by-category" class="panel__title">Расходы по категориям</h2>
            </div>
            <p v-if="bars.length === 0" class="muted" data-test="no-expenses">
              В этом месяце расходов нет.
            </p>
            <CategoryDonut v-else :items="bars" :total="summary.expense" :currency="currency" />
          </section>

          <section class="tiles" aria-label="Итоги месяца">
            <div class="panel tile" data-test="tile-income">
              <span class="panel__title">{{ INCOME_LABEL }}</span>
              <span class="tile__value">{{ money(summary.income) }}</span>
            </div>
            <div class="panel tile" data-test="tile-expense">
              <span class="panel__title">{{ EXPENSE_LABEL }}</span>
              <span class="tile__value">{{ money(summary.expense) }}</span>
              <span v-if="change !== null" class="tile__delta" data-test="delta">
                <i
                  :class="
                    change > 0 ? 'pi pi-arrow-up' : change < 0 ? 'pi pi-arrow-down' : 'pi pi-minus'
                  "
                />
                {{ change > 0 ? '+' : '' }}{{ change }}% к прошлому месяцу
              </span>
            </div>
            <div class="panel tile" data-test="tile-balance">
              <span class="panel__title">Итог месяца</span>
              <span class="tile__value">{{ money(summary.balance) }}</span>
            </div>
          </section>
        </div>
      </template>
    </div>

    <aside class="dash__side panel">
      <!-- Стопка карт: сверху остаток по валюте, на «стекле» под ним — счета -->
      <section v-if="hasData" class="wallet" aria-labelledby="balances">
        <div class="wallet__card">
          <h2 id="balances" class="wallet__title">Остатки по счетам</h2>
          <span class="wallet__total" data-test="accounts-total">{{ money(accountsTotal) }}</span>
          <Button
            class="wallet__add"
            icon="pi pi-plus"
            rounded
            aria-label="Новая операция"
            :disabled="noAccounts || !referencesReady"
            data-test="add-from-card"
            @click="addTransaction('expense')"
          />
        </div>
        <div class="wallet__glass">
          <p v-if="accounts.length === 0" class="muted">Нет счетов в этой валюте.</p>
          <ul v-else class="accounts" data-test="accounts">
            <li v-for="account in accounts" :key="account.id" class="accounts__row">
              <span class="accounts__name">{{ account.name }}</span>
              <span>{{ money(account.balance) }}</span>
            </li>
          </ul>
        </div>
      </section>

      <!-- Последние операции не зависят от выбранного месяца и валюты -->
      <RecentTransactions />
    </aside>

    <TransactionFormDialog
      v-model:visible="transactionDialog"
      :transaction="null"
      :initial-type="transactionType"
      @saved="onTransactionSaved"
    />
    <CategoryFormDialog
      v-model:visible="categoryDialog"
      :category="null"
      @saved="onCategorySaved"
    />
  </div>
</template>

<style scoped>
.dash {
  display: grid;
  grid-template-columns: minmax(0, 1fr);
  align-items: start;
  gap: 1.25rem;
}

.dash__main {
  display: flex;
  min-width: 0;
  flex-direction: column;
  gap: 1.25rem;
}

.dash__head {
  min-height: 3rem;
}

@media (min-width: 1200px) {
  .dash {
    grid-template-columns: minmax(0, 1fr) 25rem;
  }
}

.month {
  display: flex;
  align-items: center;
  gap: 0.25rem;
}

.month__label {
  min-width: 9rem;
  text-align: center;
  font-weight: 500;
}

.toolbar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
}

.quick {
  display: flex;
  flex-wrap: wrap;
  gap: 0.625rem;
}

.quick :deep(.p-button) {
  padding: 0.75rem 1.5rem;
}

.is-loading {
  opacity: 0.6;
  transition: opacity 0.15s;
}

.lower {
  display: grid;
  grid-template-columns: minmax(0, 1fr);
  gap: 1.25rem;
}

@media (min-width: 768px) {
  .lower {
    grid-template-columns: minmax(0, 1.6fr) minmax(0, 1fr);
  }
}

.tiles {
  display: grid;
  gap: 1.25rem;
}

.tile {
  display: flex;
  flex-direction: column;
  align-items: flex-start;
  justify-content: center;
  gap: 0.375rem;
}

.tile__value {
  font-size: 1.5rem;
  font-weight: 600;
}

.tile__delta {
  padding: 0.25rem 0.75rem;
  border-radius: 999px;
  background: var(--viz-series-2);
  color: var(--app-card);
  font-size: 0.75rem;
  font-weight: 600;
}

.tile__delta i {
  font-size: 0.625rem;
}

.legend {
  display: flex;
  gap: 1rem;
  margin: 0 0 0.75rem;
  padding: 0;
  list-style: none;
  color: var(--p-text-muted-color);
  font-size: 0.875rem;
}

.legend li {
  display: inline-flex;
  align-items: center;
  gap: 0.375rem;
}

.legend__swatch {
  width: 0.625rem;
  height: 0.625rem;
  border-radius: 50%;
}

.legend__swatch--income {
  background: var(--viz-series-1);
}

.legend__swatch--expense {
  background: var(--viz-series-2);
}

.table-scroll {
  overflow-x: auto;
}

.table {
  width: 100%;
  border-collapse: collapse;
  font-size: 0.875rem;
}

.table th,
.table td {
  padding: 0.5rem;
  border-bottom: 1px solid var(--viz-grid);
  text-align: right;
  white-space: nowrap;
}

.table th {
  color: var(--p-text-muted-color);
  font-weight: 500;
}

.table th:first-child,
.table td:first-child {
  text-align: left;
}

.dash__side {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
}

.wallet__card {
  position: relative;
  isolation: isolate;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  margin-top: 1.25rem;
  padding: 1.25rem 1.25rem 2.5rem;
  border-radius: 1.25rem;
  background: linear-gradient(135deg, var(--app-wallet-from), var(--app-wallet-to));
  color: var(--app-wallet-ink);
}

/* Две карты, выглядывающие из-под верхней */
.wallet__card::before,
.wallet__card::after {
  content: '';
  position: absolute;
  z-index: -1;
  top: -0.625rem;
  right: 0.875rem;
  left: 0.875rem;
  height: 3rem;
  border-radius: 1.25rem;
  background: var(--app-wallet-from);
  opacity: 0.45;
}

.wallet__card::after {
  top: -1.25rem;
  right: 1.75rem;
  left: 1.75rem;
  opacity: 0.25;
}

.wallet__title {
  margin: 0;
  /* Строка высотой с кнопку «+», чтобы крупная сумма начиналась ниже неё */
  line-height: 2rem;
  font-size: 0.875rem;
  font-weight: 500;
}

.wallet__total {
  font-family: var(--app-font-display);
  font-size: 1.5rem;
  font-weight: 700;
  overflow-wrap: anywhere;
}

.wallet__add {
  position: absolute;
  top: 0.875rem;
  right: 0.875rem;
  border-color: transparent;
  background: var(--app-wallet-ink);
  color: var(--app-wallet-to);
}

.wallet__add:not(:disabled):hover {
  border-color: transparent;
  background: var(--app-wallet-ink);
  color: var(--app-wallet-from);
}

.wallet__glass {
  position: relative;
  margin-top: -1.5rem;
  padding: 1rem 1.25rem;
  border: 1px solid var(--app-border);
  border-radius: 1.25rem;
  background: color-mix(in srgb, var(--app-card-soft) 70%, transparent);
  backdrop-filter: blur(14px);
}

.accounts {
  display: flex;
  flex-direction: column;
  gap: 0.625rem;
  margin: 0;
  padding: 0;
  list-style: none;
  font-size: 0.875rem;
}

.accounts__row {
  display: flex;
  justify-content: space-between;
  gap: 1rem;
}

.accounts__name {
  color: var(--p-text-muted-color);
}
</style>
