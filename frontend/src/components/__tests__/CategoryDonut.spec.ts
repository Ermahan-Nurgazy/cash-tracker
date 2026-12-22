import { mount } from '@vue/test-utils'
import { describe, expect, it } from 'vitest'
import type { CategoryBar } from '@/utils/dashboard'
import CategoryDonut from '../CategoryDonut.vue'

const bar = (key: string, share: number): CategoryBar => ({
  key,
  name: `Категория ${key}`,
  total: '100.00',
  count: 1,
  share,
  width: share,
})

const mountDonut = (items: CategoryBar[]) =>
  mount(CategoryDonut, { props: { items, total: '1500.00', currency: 'KZT' } })

describe('CategoryDonut', () => {
  it('рисует по дуге и строке легенды на каждую категорию и сумму в центре', () => {
    const wrapper = mountDonut([bar('1', 60), bar('2', 40)])

    expect(wrapper.findAll('circle')).toHaveLength(2)
    expect(wrapper.findAll('[data-test="bars"] li')).toHaveLength(2)
    expect(wrapper.find('.donut__center').text().replace(/\s/g, ' ')).toContain('1 500,00')
  })

  it('скругляет концы дуг только без мелких долей', () => {
    const big = mountDonut([bar('1', 60), bar('2', 40)])
    const small = mountDonut([bar('1', 97), bar('2', 3)])

    expect(big.find('circle').attributes('stroke-linecap')).toBe('round')
    expect(small.find('circle').attributes('stroke-linecap')).toBe('butt')
  })
})
