import React from 'react'
import { createRoot } from 'react-dom/client'
import App from './App.jsx'
import './App.css' // Tailwind v4 entry (keep this one)

const root = document.getElementById('root')
if (!root) {
  throw new Error('Missing <div id="root"></div> in index.html')
}

createRoot(root).render(<App />)
