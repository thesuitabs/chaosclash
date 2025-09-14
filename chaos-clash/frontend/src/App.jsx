export default function App() {
  return (
    <div className="min-h-screen bg-neutral-100 text-neutral-900">
      <header className="px-6 py-4 shadow-sm bg-white">
        <h1 className="text-2xl font-bold">Chaos Clash</h1>
        <p className="text-sm opacity-80">Frontend booted successfully.</p>
      </header>

      <main className="max-w-3xl mx-auto p-6">
        <div className="rounded-2xl bg-white shadow p-6 space-y-3">
          <h2 className="text-xl font-semibold">It works 🎉</h2>
          <p>
            This is a minimal placeholder so you can see the site render.
            Replace this component with your real pages and components.
          </p>
          <ul className="list-disc pl-6 text-sm space-y-1">
            <li>The app uses <code>src/main.jsx</code> with <code>createRoot</code>.</li>
            <li>Styling comes from <code>src/App.css</code> (Tailwind v4).</li>
            <li>No Sui contracts are needed just to render the UI.</li>
          </ul>
        </div>
      </main>
    </div>
  )
}
