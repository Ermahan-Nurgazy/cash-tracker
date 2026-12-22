import { definePreset } from '@primeuix/themes'
import Aura from '@primeuix/themes/aura'

/**
 * Тема PrimeVue: бирюзовый акцент, зеленоватые поверхности, крупные скругления и кнопки-«таблетки».
 * Фон страницы и собственные токены приложения — в assets/main.css.
 */
export const preset = definePreset(Aura, {
  primitive: {
    borderRadius: { xs: '4px', sm: '8px', md: '14px', lg: '18px', xl: '24px' },
  },
  semantic: {
    primary: {
      50: '#eefaf6',
      100: '#d5f2e8',
      200: '#ade4d3',
      300: '#7bcfb8',
      400: '#3fae90',
      500: '#259679',
      600: '#12876c',
      700: '#0f6450',
      800: '#105041',
      900: '#0f4237',
      950: '#06251f',
    },
    colorScheme: {
      light: {
        surface: {
          0: '#ffffff',
          50: '#f3f8f6',
          100: '#e8f0ed',
          200: '#d5e1dd',
          300: '#b7c8c2',
          400: '#8a9e97',
          500: '#5f736d',
          600: '#475a54',
          700: '#33443f',
          800: '#1f2c28',
          900: '#13201c',
          950: '#0a1310',
        },
        primary: {
          color: '{primary.600}',
          contrastColor: '#ffffff',
          hoverColor: '{primary.700}',
          activeColor: '{primary.800}',
        },
      },
      dark: {
        surface: {
          0: '#ffffff',
          50: '#f1f5f3',
          100: '#dfe7e4',
          200: '#c2cfca',
          300: '#a3b3ae',
          400: '#90a19b',
          500: '#647670',
          600: '#43544f',
          700: '#31413c',
          800: '#27342f',
          900: '#1d2825',
          950: '#171f1d',
        },
        primary: {
          color: '{primary.400}',
          contrastColor: '#07140f',
          hoverColor: '{primary.300}',
          activeColor: '{primary.200}',
        },
      },
    },
  },
  components: {
    button: { root: { borderRadius: '999px' } },
  },
})
