import Mapa from './components/Mapa'

export default function App() {
  return (
    <div className="app">
      <header className="app__barra">
        <h1 className="app__titulo">RadarOfertas</h1>
      </header>
      <main className="app__mapa">
        <Mapa />
      </main>
    </div>
  )
}
