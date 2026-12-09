#import "../e4.typ": *

#heading(level: 1, numbering: none)[Resumen ejecutivo] <resumen>

#guia(
  criterio: [C12 · 3 % (KPI 3.1, 3.3): «resumen ejecutivo eficaz para audiencia no técnica».],
  exige: [Máximo dos páginas, para un lector no especializado: problema, solución, resultados verificados, valor entregado y estado final (enunciado §6, E4). Sin siglas técnicas sin explicar; cada cifra debe aparecer también en el cuerpo con su fuente.],
  fuentes: [PRD §1.1 (resumen); cifras de §5 (verificación) y §6 (economía) de este informe. Escribirlo al final, cuando el resto esté cerrado.],
)

=== Problema

En supermercados, farmacias y almacenes hay rebajas que duran unas horas: productos por vencer, saldos y liquidaciones de fin de día. Se anuncian con un cartel junto al producto y no se publican en internet, así que solo las aprovecha quien pasa por el local en ese momento. Lo que circula de boca en boca o en grupos de WhatsApp y Facebook no dice dónde está el local ni avisa cuando la rebaja terminó. El tema importa porque, según el Instituto Nacional de Estadísticas, los hogares de las capitales regionales destinan el 21,2 % de su gasto mensual a alimentos. Que estas rebajas sean frecuentes en Concepción, y cuánto ahorraría un hogar, siguen siendo hipótesis: la encuesta y la observación de locales que debían medirlo no tienen resultados registrados (@problema-evidencia).

=== Solución construida

RadarOfertas es una aplicación web para el celular: se abre desde el navegador, sin instalar nada desde una tienda de aplicaciones. Quien ve una rebaja abre una cuenta con solo su correo y una contraseña, la fotografía, marca el local en el mapa y la publica. Antes de que se muestre, un moderador del equipo la revisa, para que no aparezcan avisos falsos ni fotos con rostros o patentes de otras personas. Una vez aprobada, cualquiera la ve sin crear cuenta, en un mapa o en una lista ordenada por cercanía, y puede abrir su ficha y pedir la ruta al local. Cada oferta deja de mostrarse a las 24 horas. La foto se achica y se le borra la ubicación dentro del mismo teléfono, antes de enviarla, y todo funciona sobre servicios en la nube gratuitos, con un costo de operación de US\$ 0 al mes (@alcance, @arquitectura).

=== Resultados verificados

Este resumen informa solo lo que tiene registro en el proyecto:

- *Prueba de concepto en teléfonos reales (octubre de 2026).* En un celular de gama baja, preparar la foto no superó los 860 milisegundos en el 95 % de los casos (la meta era menos de 2 segundos) y ninguna foto procesada conservó su ubicación. El mapa con 200 ofertas no bajó de 52 cuadros por segundo (meta: 30). La primera respuesta del servidor, después de media hora sin uso, tardó 2,36 segundos (meta: 3). El tráfico estimado de la base de datos fue el 13 % de la cuota gratuita (@medicion-rnf; `docs/poc/resultados.md`).
- *Verificación automática.* Cada cambio propuesto al código se revisa automáticamente (estilo, tipos, pruebas y compilación); falta hacer obligatoria esa revisión antes de integrarlo. Con la versión final del código (09-12-2026) pasaron las 235 pruebas del servidor y las 168 de la aplicación, y las pruebas recorren el 96 % del código del servidor (la meta es 75 %) (@cobertura).
- *Aplicación publicada.* El 17-11-2026 la aplicación quedó en internet: el servidor leyó la base de datos, las fotos se sirvieron sin datos de ubicación y el servidor rechazó llamadas desde sitios no autorizados (@alcance).
- *Ficha de la oferta.* La ficha con la ruta al local se recorrió en un navegador el 09-12-2026; falta probarla en teléfonos (@alcance).
- *Mediciones del sistema final (09-12-2026).* La portada publicada obtuvo la nota máxima de accesibilidad en la herramienta Lighthouse de Google (1,00), y el servidor respondió en una mediana de 0,45 segundos. El tiempo de respuesta del mapa con 10 usuarios simultáneos es #pend(body: [Por confirmar (medición)]) (@medicion-rnf).
- *Validación con usuarios.* La prueba con 3 a 5 personas reales, que debía medir el tiempo para publicar y la satisfacción, no se ejecutó. No hay resultados de uso que informar (@validacion).

=== Valor para los usuarios

- *Para quien busca ahorrar:* ve las rebajas cercanas sin registrarse, con la distancia, hace cuánto se publicaron y cuánto les queda, y llega al local con la aplicación de mapas de su teléfono. La ficha advierte que la disponibilidad no está garantizada.
- *Para quien publica:* basta con foto, ubicación y categoría. La meta de publicar en 30 segundos o menos está en el diseño, pero no se ha medido con usuarios.
- *Para todos:* de cada cuenta se guardan solo el correo y una huella irreversible de la contraseña, no la contraseña misma; la ubicación de quien consulta el mapa no se guarda, y las fotos no llevan la ubicación del teléfono. Es el criterio de minimización de la Ley 21.719 de protección de datos personales, vigente desde el 01-12-2026 (@etica).
- *Para el comercio de barrio:* visibilidad gratuita para sus rebajas. Es un beneficio esperado, no medido; lo mismo el ahorro estimado de unos \$9.200 al mes por hogar, que descansa en supuestos (@problema-evidencia).

=== Estado final de lo comprometido

El producto mínimo comprometía 12 funciones obligatorias. Las 12 están construidas en la versión final del código y pasan sus pruebas automáticas: cuentas, foto, ubicación, publicación, aprobación por un moderador, mapa, lista, ficha con ruta, reportar ofertas falsas, limitar las publicaciones por cuenta, advertir y suspender cuentas, y borrar automáticamente las ofertas vencidas, más una copia de respaldo de la base de datos cada hora (@alcance). Las cuatro últimas y el respaldo se terminaron el 09-12-2026, un día antes de esta entrega. La aplicación publicada en internet sigue siendo la del 17-11-2026: la ficha, los reportes, los límites, las suspensiones y el borrado automático todavía no están en ella. Por eso, en la versión publicada las ofertas vencidas dejan de mostrarse, pero sus datos y sus fotos no se eliminan dentro de las 25 horas que exige el diseño. Publicar la versión final: #pend(body: [Por confirmar (faltan las claves de los servicios y el último cambio de la base de datos)]). De las funciones deseables pero no obligatorias, la confirmación «Sigue disponible» quedó construida el 09-12-2026, junto con la eliminación de la cuenta a pedido de su dueño y la consulta de las propias publicaciones; las pantallas de estas dos últimas, los filtros y la búsqueda por texto están en construcción en un rediseño de la aplicación que todavía no se integra. Nada de esto está en la versión publicada (@alcance).

Queda pendiente, además: la validación con usuarios, parte de las mediciones del sistema final, la prueba en teléfonos, la revisión manual de los reportes en un navegador y el texto definitivo de la política de privacidad (@alcance, @limitaciones).
