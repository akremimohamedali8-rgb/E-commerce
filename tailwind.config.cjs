module.exports = {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  theme: {
    extend: {
      colors: {
        slate: { 50:'#f8fafc',100:'#f1f5f9',200:'#e2e8f0',500:'#334155',700:'#0f172a' },
        petrol: { DEFAULT: '#0f766e', 500:'#0f766e', 700:'#134e4a' },
        coral: { DEFAULT: '#ef6f6c', 500:'#ef6f6c', 700:'#b94f4d' },
        accent: '#0ea5a4'
      },
      fontFamily: { inter: ['Inter','ui-sans-serif','system-ui'] },
      borderRadius: { xl: '1rem' }
    }
  },
  plugins: []
};
