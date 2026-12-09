import {
  Apple,
  Beef,
  Croissant,
  House,
  Package,
  Pill,
  ShoppingBasket,
} from 'lucide-react'
import type { LucideIcon } from 'lucide-react'

// Icono de cada categoría según su `icono_slug` (migración 0003; catálogo
// provisional, P-25). Un slug que no esté aquí usa el de "Otros".
const ICONOS: Record<string, LucideIcon> = {
  abarrotes: ShoppingBasket,
  'frutas-verduras': Apple,
  'carnes-lacteos': Beef,
  panaderia: Croissant,
  farmacia: Pill,
  hogar: House,
  otros: Package,
}

export function iconoCategoria(slug: string | undefined): LucideIcon {
  return (slug && ICONOS[slug]) || Package
}
