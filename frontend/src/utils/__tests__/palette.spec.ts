import { describe, expect, it } from 'vitest'
import { CATEGORY_COLORS, CATEGORY_ICONS, CURRENCIES } from '../palette'

describe('CATEGORY_COLORS', () => {
  it('содержит цвета в формате #RRGGBB, который принимает API', () => {
    expect(CATEGORY_COLORS.length).toBeGreaterThan(0)
    for (const color of CATEGORY_COLORS) {
      expect(color).toMatch(/^#[0-9a-fA-F]{6}$/)
    }
  })

  it('не содержит повторов без учёта регистра', () => {
    const unique = new Set(CATEGORY_COLORS.map((color) => color.toUpperCase()))
    expect(unique.size).toBe(CATEGORY_COLORS.length)
  })
})

describe('CATEGORY_ICONS', () => {
  it('содержит имена классов PrimeIcons с префиксом pi-', () => {
    expect(CATEGORY_ICONS.length).toBeGreaterThan(0)
    for (const icon of CATEGORY_ICONS) {
      expect(icon).toMatch(/^pi-[a-z0-9-]+$/)
    }
  })

  it('укладывается в ограничение API на длину иконки (50 символов)', () => {
    for (const icon of CATEGORY_ICONS) {
      expect(icon.length).toBeLessThanOrEqual(50)
    }
  })

  it('не содержит повторов', () => {
    expect(new Set(CATEGORY_ICONS).size).toBe(CATEGORY_ICONS.length)
  })
})

describe('CURRENCIES', () => {
  it('содержит трёхбуквенные коды в верхнем регистре, как требует API', () => {
    expect(CURRENCIES.length).toBeGreaterThan(0)
    for (const code of CURRENCIES) {
      expect(code).toMatch(/^[A-Z]{3}$/)
    }
  })

  it('не содержит повторов', () => {
    expect(new Set(CURRENCIES).size).toBe(CURRENCIES.length)
  })

  it('включает тенге — валюту по умолчанию в формах счёта и бюджета', () => {
    expect(CURRENCIES).toContain('KZT')
  })
})
