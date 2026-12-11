#import "../e4.typ": *

#heading(level: 1, numbering: none)[Resumen ejecutivo] <resumen>

#guia(
  criterio: [C12 · 3 % (KPI 3.1, 3.3): «resumen ejecutivo eficaz para audiencia no técnica».],
  exige: [Máximo dos páginas, para un lector no especializado: problema, solución, resultados verificados, valor entregado y estado final (enunciado §6, E4). Sin siglas técnicas sin explicar; cada cifra debe aparecer también en el cuerpo con su fuente.],
  fuentes: [PRD §1.1 (resumen); cifras de §5 (verificación) y §6 (economía) de este informe. Escribirlo al final, cuando el resto esté cerrado.],
)

=== Problema

En supermercados, farmacias y almacenes hay rebajas que duran unas horas (productos por vencer, saldos, liquidaciones de fin de día) que se anuncian solo con un cartel en el local, así que las aprovecha únicamente quien pasa en ese momento. Lo que circula en grupos de WhatsApp y Facebook no dice dónde está el local ni avisa cuando la rebaja terminó. El tema importa: según el Instituto Nacional de Estadísticas, los hogares de las capitales regionales destinan el 21,2 % de su gasto mensual a alimentos.

=== Solución construida

*RadarOfertas* es una aplicación web para el celular, sin instalar nada. Quien ve una rebaja abre una cuenta con solo su correo y una contraseña, la fotografía, marca el local en el mapa y la publica. Un moderador la revisa antes de mostrarla, para que no aparezcan avisos falsos ni fotos con rostros o patentes. Una vez aprobada, cualquiera la ve sin crear cuenta, en un mapa o en una lista por cercanía, y puede pedir la ruta al local; a las 24 horas deja de mostrarse. La foto se achica y se le borra la ubicación en el mismo teléfono, y todo funciona sobre servicios en la nube gratuitos, con un costo de operación de US\$ 0 al mes (@alcance, @arquitectura).

=== Resultados verificados

- *Prueba de concepto en teléfonos reales (octubre de 2026).* En un celular de gama baja, preparar la foto no superó los 860 milisegundos en el 95 % de los casos (meta: menos de 2 segundos) y ninguna foto conservó su ubicación; el mapa con 200 ofertas no bajó de 52 cuadros por segundo (meta: 30); la primera respuesta tras media hora sin uso tardó 2,36 segundos (meta: 3), y el tráfico estimado de la base fue el 13 % de la cuota gratuita (@medicion-rnf).
- *Pruebas automáticas.* Cada cambio pasa por pruebas automáticas, aún no obligatorias para integrarlo. Con el código del 09-12-2026 pasaron las 299 pruebas del servidor, que recorren el 96 % de su código (meta: 75 %), y las 262 de la aplicación, aunque once módulos de esta no tienen ninguna (@cobertura).
- *Sistema publicado.* Está en internet desde el 17-11-2026, con fotos sin datos de ubicación. El 09-12-2026 la portada obtuvo la nota máxima de accesibilidad en Lighthouse, la herramienta de Google (1,00) y el servidor respondió en una mediana de 0,45 segundos; en una copia local, el mapa respondió con 10 usuarios simultáneos en 148 milisegundos o menos en el 95 % de las consultas (meta: 400), prueba que no se hizo en internet (@alcance, @medicion-rnf).
- *Validación con usuarios.* La prueba diseñada, con tareas cronometradas, no se ejecutó: el tiempo para publicar y la satisfacción siguen sin medir. En su lugar, 10 personas usaron la aplicación en sus teléfonos y respondieron un cuestionario breve: 9 de 10 la encontraron fácil de usar y encontrar ofertas fue lo peor evaluado (@validacion).

=== Valor para los usuarios

Quien busca ahorrar ve las rebajas cercanas sin registrarse, con la distancia y el tiempo que les queda, aunque la disponibilidad no está garantizada. Quien publica solo necesita foto, ubicación y categoría; la meta de hacerlo en 30 segundos no se ha medido con usuarios. De cada cuenta se guardan solo el correo y una huella irreversible de la contraseña, y no se guarda la ubicación de quien consulta, como pide la Ley 21.719 de protección de datos personales, vigente desde el 01-12-2026 (@etica). La visibilidad para el comercio de barrio y el ahorro estimado de unos \$9.200 al mes por hogar son beneficios esperados, no medidos (@problema-evidencia).

=== Estado final de lo comprometido

Las 12 funciones obligatorias del producto mínimo están publicadas desde el 09-12-2026 y pasan sus pruebas automáticas; ese día se sumaron funciones deseables (confirmar que una rebaja sigue disponible, filtros, búsqueda, eliminar la cuenta y ver las propias publicaciones), todavía sin probar con sesión en producción ni en teléfonos (@alcance).

El sistema no está listo para un piloto con personas reales. El borrado automático corre con pausas de casi 17 horas, que pueden dejar una oferta guardada más de las 25 horas permitidas; el respaldo de la base sufre las mismas pausas y no se ha probado recuperar el sistema desde él; la política de privacidad, publicada el 10-12-2026, todavía tiene nueve datos sin completar, entre ellos el responsable y el correo de contacto, y los términos de uso siguen sin texto. Faltan además la validación de uso, la prueba en teléfonos y parte de las mediciones (@alcance, @limitaciones).
