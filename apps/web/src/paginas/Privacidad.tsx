import type { ReactNode } from 'react'
import PaginaLegal from './PaginaLegal'

// Página enlazable desde el registro (PRD §11). La Ley 21.719 rige desde el
// 01-12-2026. Cada afirmación sale de una fuente del repositorio:
//   - Datos y finalidad: AGENTS.md, PRD §8 y §11, SRS §5.3.
//   - Retención: PRD §8.4 y §13.5; ADR-007. Reportes y suspensión (008) y la
//     purga (009) están en producción desde el release #35; el respaldo (009),
//     desde el 10-12-2026; la baja de cuenta (011) y las confirmaciones (010),
//     desde el release #45. Como aún no se observan ejecuciones programadas
//     de la purga, sus plazos se redactan como compromisos.
//   - Encargados y regiones: PRD §11; db/migrations/README.md (sa-east-1);
//     apps/api/vercel.json (gru1).
//   - Cookies: verificado en apps/web y apps/api (no hay cookies ni analítica;
//     la sesión vive en localStorage, sesion/almacen.ts; la marca del aviso
//     inicial, en localStorage o sessionStorage, mapa/primeraVisita.ts).
// Lo que no está en el repositorio queda marcado con <PorConfirmar>.

const SUBTITULO = 'text-headline-sm'
const BLOQUE = 'flex flex-col gap-space-sm text-body-md'
const LISTA = 'flex list-disc flex-col gap-space-xs pl-5'

function PorConfirmar({ children }: { children: ReactNode }) {
  return (
    <mark className="rounded bg-error-container px-1 font-semibold text-on-error-container">
      [Por confirmar: {children}]
    </mark>
  )
}

export default function Privacidad() {
  return (
    <PaginaLegal titulo="Política de privacidad">
      <p className="text-body-sm text-on-surface-variant">Versión del 10 de diciembre de 2026.</p>

      <div className={BLOQUE}>
        <p>
          RadarOfertas es una aplicación para publicar y encontrar rebajas presenciales de corta
          duración en el Gran Concepción. Esta política explica qué datos tuyos usamos, para qué,
          cuánto tiempo los guardamos y cómo puedes ejercer tus derechos, según la Ley 19.628
          modificada por la Ley 21.719, que rige desde el 1 de diciembre de 2026.
        </p>
        <p>
          Nuestra regla es pedir lo mínimo: para tener una cuenta basta un correo y una contraseña.
          No te pedimos nombre, RUT, teléfono, edad ni dirección.
        </p>
      </div>

      <div className={BLOQUE}>
        <h3 className={SUBTITULO}>Quién es responsable de tus datos</h3>
        <p>
          RadarOfertas es un proyecto académico de la asignatura Proyecto Informático de Ingeniería
          Civil Informática de la Universidad de Concepción, desarrollado por un equipo de
          estudiantes.
        </p>
        <p>
          Responsable del tratamiento:{' '}
          <PorConfirmar>nombre de la persona o entidad responsable y su domicilio</PorConfirmar>
        </p>
      </div>

      <div className={BLOQUE}>
        <h3 className={SUBTITULO}>Qué datos usamos y para qué</h3>
        <ul className={LISTA}>
          <li>
            <strong>Tu cuenta.</strong> Guardamos tu correo y tu contraseña, pero la contraseña
            nunca se guarda tal cual: se transforma de forma irreversible (Argon2id) y solo se
            puede comprobar, no leer. Junto a ellos guardamos el tipo de cuenta (usuario o
            moderador), si está activa o suspendida y la fecha en que la creaste. Los usamos para
            que inicies sesión, para limitar cuántas ofertas publica cada cuenta y para moderar.
          </li>
          <li>
            <strong>Lo que publicas.</strong> La foto de la rebaja, el texto con la descripción o
            el precio, la categoría, la ubicación del local que marcas en el mapa y la fecha de
            publicación. Queda asociado a tu cuenta para aplicar los límites y la moderación, pero
            el mapa y la ficha de la oferta no muestran quién la publicó. Una vez aprobada, la
            oferta y su foto son públicas: cualquiera puede verlas, con o sin cuenta.
          </li>
          <li>
            <strong>La foto.</strong> Antes de enviarla, tu teléfono la comprime y le borra los
            metadatos, incluida la ubicación GPS en que se tomó. Nuestro servidor nunca recibe esa
            información. Si en la foto aparecen por accidente personas o patentes, el moderador la
            rechaza antes de publicarla.
          </li>
          <li>
            <strong>Tu ubicación al publicar.</strong> Con tu permiso, usamos el GPS del teléfono
            para poner el pin en el mapa. Solo guardamos la posición final del pin, que es la del
            local y no la tuya.
          </li>
          <li>
            <strong>Tu ubicación al buscar ofertas.</strong> Con tu permiso, usamos tu posición
            para mostrarte las ofertas cercanas y su distancia. Viaja solo dentro de la consulta y
            no se guarda: ni en nuestro servidor, ni en tu navegador, ni en nuestros registros. Si
            no das el permiso, el mapa parte desde un punto fijo en el centro de Concepción.
          </li>
          <li>
            <strong>La revisión de las ofertas.</strong> Cuando un moderador aprueba o rechaza una
            oferta, queda anotado quién lo hizo y cuándo.
          </li>
          <li>
            <strong>El historial de tu cuenta.</strong> Anotamos cada publicación, advertencia o
            suspensión con su fecha, sin su contenido. Sirve para aplicar el límite de 3
            publicaciones cada 10 minutos y las advertencias.
          </li>
          <li>
            <strong>Tus reportes.</strong> Si reportas una oferta, guardamos qué cuenta la
            reportó, el motivo y la fecha, para que cada cuenta reporte una sola vez y para ocultar
            las ofertas que acumulen reportes.
          </li>
          <li>
            <strong>Tus confirmaciones.</strong> Si marcas que una oferta «Sigue disponible»,
            guardamos qué cuenta la confirmó y cuándo, para que cada cuenta confirme una sola vez.
          </li>
          <li>
            <strong>Registros técnicos.</strong> Por cada solicitud, nuestra API anota un
            identificador, la ruta, el resultado y cuánto tardó. No anota tu correo, tu contraseña,
            tu ubicación ni el contenido de lo que publicas. El proveedor que aloja la aplicación
            puede registrar datos de la conexión, como la dirección IP, según sus propias
            condiciones:{' '}
            <PorConfirmar>qué datos de conexión registra Vercel, dónde y por cuánto tiempo</PorConfirmar>
          </li>
        </ul>
        <p>
          No usamos tus datos para publicidad ni los vendemos o cedemos a terceros con fines
          comerciales. Para evaluar el proyecto solo usamos cifras agregadas, sin datos que te
          identifiquen.
        </p>
      </div>

      <div className={BLOQUE}>
        <h3 className={SUBTITULO}>Por qué podemos usarlos</h3>
        <p>
          La base es tu consentimiento. Al crear la cuenta marcas la casilla con que aceptas los
          términos y esta política; sin esa aceptación la cuenta no se crea. Puedes retirar tu
          consentimiento cuando quieras eliminando tu cuenta (ver «Tus derechos»).
        </p>
        <p>
          Para ver el mapa y las ofertas no necesitas cuenta. La ubicación se usa solo si das el
          permiso en tu navegador, y puedes negarlo o quitarlo en cualquier momento desde su
          configuración.
        </p>
      </div>

      <div className={BLOQUE}>
        <h3 className={SUBTITULO}>Cuánto tiempo guardamos tus datos</h3>
        <ul className={LISTA}>
          <li>
            <strong>Ofertas, fotos y reportes:</strong> cada oferta deja de mostrarse 24 horas
            después de publicada. Nos comprometemos a borrarla por completo, con su foto y sus
            reportes, a más tardar 25 horas después de su publicación, esté aprobada, pendiente o
            rechazada.
          </li>
          <li>
            <strong>Historial de la cuenta:</strong> nos comprometemos a borrar cada anotación a
            los 90 días.
          </li>
          <li>
            <strong>Suspensiones:</strong> si tres de tus ofertas son ocultadas por reportes en 24
            horas, suspendemos tu capacidad de publicar por 7 días, y la suspensión se levanta
            sola. Los reportes de oferta «agotada» no cuentan para esto.
          </li>
          <li>
            <strong>Cuenta:</strong> mientras siga activa o hasta que la elimines. Cuenta
            inactiva:{' '}
            <PorConfirmar>plazo de inactividad tras el cual se elimina una cuenta</PorConfirmar>
          </li>
          <li>
            <strong>Copias de seguridad:</strong> hacemos una copia cada hora y conservamos cada
            una por 7 días. Solo incluyen las cuentas (correo y contraseña
            transformada), el historial y las categorías; nunca ofertas, fotos ni reportes. Por
            eso, si eliminas tu cuenta, tu correo puede seguir hasta 7 días en esas copias, hasta
            que se borren.
          </li>
          <li>
            <strong>Tu ubicación al buscar ofertas:</strong> no se guarda.
          </li>
        </ul>
      </div>

      <div className={BLOQUE}>
        <h3 className={SUBTITULO}>Quién más trata tus datos</h3>
        <p>Usamos tres proveedores que guardan o procesan datos por encargo nuestro:</p>
        <ul className={LISTA}>
          <li>
            <strong>Vercel</strong> aloja la aplicación y ejecuta nuestra API. La API funciona en
            la región de São Paulo, Brasil.
          </li>
          <li>
            <strong>Supabase</strong> aloja la base de datos con las cuentas, las ofertas y el
            historial, en la región de São Paulo, Brasil.
          </li>
          <li>
            <strong>Cloudflare R2</strong> guarda las fotos y las copias de seguridad. Región:{' '}
            <PorConfirmar>dónde guarda Cloudflare R2 las fotos y las copias de seguridad</PorConfirmar>
          </li>
        </ul>
        <p>
          Además, al mirar el mapa tu navegador pide las imágenes del mapa a OpenStreetMap o, si
          fallan, a CARTO. Esos servicios reciben tu dirección IP y la zona que estás viendo. Si
          tocas «Ir al local», se abre tu aplicación de navegación, como Google Maps, con la
          dirección del local. Esos servicios no son encargados nuestros y se rigen por sus propias
          políticas.
        </p>
      </div>

      <div className={BLOQUE}>
        <h3 className={SUBTITULO}>Transferencia internacional</h3>
        <p>
          Tus datos se guardan fuera de Chile: la base de datos y la API están en Brasil. Otros
          servicios:{' '}
          <PorConfirmar>
            si Cloudflare R2 y los registros de Vercel guardan datos fuera de Chile, y en qué
            países
          </PorConfirmar>
        </p>
        <p>
          Acuerdos con los proveedores:{' '}
          <PorConfirmar>
            que exista un acuerdo de tratamiento de datos (DPA) con Vercel, Supabase y Cloudflare, y
            que cubra la transferencia internacional
          </PorConfirmar>
        </p>
      </div>

      <div className={BLOQUE}>
        <h3 className={SUBTITULO}>Cómo protegemos tus datos</h3>
        <ul className={LISTA}>
          <li>Toda la comunicación entre tu teléfono y nuestros servicios va cifrada (HTTPS).</li>
          <li>Las contraseñas se guardan transformadas de forma irreversible.</li>
          <li>Las fotos salen de tu teléfono sin metadatos ni ubicación GPS.</li>
          <li>Solo las cuentas con rol de moderador pueden revisar las ofertas pendientes.</li>
        </ul>
      </div>

      <div className={BLOQUE}>
        <h3 className={SUBTITULO}>Cookies</h3>
        <p>
          RadarOfertas no usa cookies, ni de seguimiento ni de ningún otro tipo, y no usa
          herramientas de analítica ni de publicidad. Para mantener tu sesión abierta, tu navegador
          guarda una clave de sesión en su almacenamiento local; al cerrar sesión se borra. También
          guarda si cerraste el aviso de bienvenida del mapa, para no volver a mostrártelo; esa
          marca no contiene datos tuyos.
        </p>
      </div>

      <div className={BLOQUE}>
        <h3 className={SUBTITULO}>Tus derechos</h3>
        <p>Según la Ley 21.719, puedes pedirnos:</p>
        <ul className={LISTA}>
          <li>
            <strong>Acceso:</strong> saber qué datos tuyos tenemos y para qué los usamos.
          </li>
          <li>
            <strong>Rectificación:</strong> corregir un dato que esté mal, como tu correo.
          </li>
          <li>
            <strong>Supresión:</strong> eliminar tu cuenta y sus datos. Puedes hacerlo sin escribirnos,
            en la pantalla de tu cuenta, con el botón «Eliminar mi cuenta» y tu contraseña: se
            borran de inmediato tu correo, tu contraseña, tus ofertas con sus fotos, tus reportes,
            tus confirmaciones y tu historial. Cualquier persona, tenga o
            no cuenta, puede pedir además que retiremos de inmediato una foto en que aparezca.
          </li>
          <li>
            <strong>Oposición:</strong> que dejemos de usar tus datos para un fin determinado.
          </li>
          <li>
            <strong>Portabilidad:</strong> recibir una copia de tus datos en un formato que puedas
            llevar a otro servicio. Cómo se entrega:{' '}
            <PorConfirmar>formato y procedimiento de entrega de la portabilidad</PorConfirmar>
          </li>
        </ul>
        <p>
          Para ejercerlos, escríbenos al correo de contacto desde el correo de tu cuenta e indica
          qué derecho quieres ejercer. Te confirmaremos que recibimos tu solicitud y te
          responderemos en un plazo máximo de 30 días corridos.
        </p>
      </div>

      <div className={BLOQUE}>
        <h3 className={SUBTITULO}>Menores de edad</h3>
        <p>
          RadarOfertas no te pide la edad. Edad mínima para crear una cuenta:{' '}
          <PorConfirmar>edad mínima y resguardos para menores</PorConfirmar>
        </p>
      </div>

      <div className={BLOQUE}>
        <h3 className={SUBTITULO}>Contacto</h3>
        <p>
          Para consultas sobre esta política o tus datos:{' '}
          <PorConfirmar>correo de contacto del proyecto</PorConfirmar>
        </p>
      </div>
    </PaginaLegal>
  )
}
