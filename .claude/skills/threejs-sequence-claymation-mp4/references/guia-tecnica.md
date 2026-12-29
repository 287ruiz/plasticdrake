# Guía técnica de la plantilla

Contenido: 1 Contrato de escena · 2 Encuadrar desde la referencia · 3 Material · 4 Primitivas · 5 Movimiento · 6 Luz y color · 7 Rendimiento · 8 Exportación · 9 Servir archivos

Los ejemplos usan nombres como `COLOR_A` a propósito: sustitúyelos por valores medidos en las imágenes del turno actual.

## 1. Contrato de escena

```js
function buildShared(){                       // una sola vez
  const actor=new Kit().add(/* … */).mesh();
  return{actor};
}

{ref:'refs/1.jpg', sec:2, action:'Descripción breve', setup:shared=>{
  const scene=newScene({background:COLOR_FONDO}), camera=cam(FOV,[x,y,z],[ox,oy,oz]);
  // construir aquí la geometría fija
  return (k,n,u)=>{                           // k = paso, n = pasos de la escena, u = 0..1
    if(shared.actor.parent!==scene)scene.add(shared.actor);
    shared.actor.visible=true;                // otra escena pudo ocultarlo
    // colocar TODO lo móvil en función de k o u
    return{scene,camera};
  };
}}
```

- La función devuelta debe fijar por completo el estado de lo compartido: posición, giro, escala, visibilidad, material. Las escenas se llaman en cualquier orden al arrastrar la barra.
- `n` cambia si el usuario edita la duración. Usa `u`, o tiempos relativos al final como `n-6`.
- `sec` se redondea a pasos enteros de 1/12 s.
- Dos escenas en el mismo lugar: construye `scene` y `camera` en `buildShared()`.
- Azar: `hash(a,b,c)` (0..1) y `h1(a,b,c)` (−1..1) con índices fijos.

## 2. Encuadrar desde la referencia

Encajar la cámara primero ahorra casi todo el trabajo.

1. Mide en la imagen el ancho en píxeles de un objeto de tamaño conocido o elegido.
2. Fija `fov` (45–60 para foto normal, 80–90 para gran angular) y despeja la distancia: `altura visible = 2·d·tan(fov/2)`.
3. Inclinación por la elipse: un círculo horizontal visto con relación alto/ancho `r` implica elevación `asin(r)`.
4. Coloca las piezas con `at(camara, px, py, profundidad, [anchoRef, altoRef])`, que pasa de píxel de referencia a mundo.
5. Compara con la casilla de referencia y ajusta.

Las imágenes generadas por IA no tienen perspectiva coherente. Prioriza lo que más se ve y acepta pequeñas diferencias.

Ojo de pez: devuelve `fish:<grados verticales>` junto a una cámara de `fov` amplio (unos 150). Con esa lente, posiciona con `fishAt(camara, px, py, distancia, [anchoRef, altoRef], grados)` en lugar de `at`. Subdivide los planos grandes (`rbox(...,sub)`), porque la curvatura se calcula por vértice.

## 3. Material

`clay({color, rough, metal, bump, scale, boil, mott, blotch, live, ...})`

- `scale`: repeticiones de la huella por unidad. Para objetos cercanos a cámara súbelo (1 a 1.6); para grandes o lejanos bájalo (0.1 a 0.3). Si las huellas parecen un mapa topográfico, `scale` es bajo o `bump` alto.
- `bump`: 0.01 a 0.03 en objetos normales; proporcional al tamaño.
- `boil` + `live:true`: solo en lo que "se vuelve a modelar" entre pasos. El decorado queda quieto.
- `blotch`: segundo color en manchas grandes.
- Metal pintado: `metal` 0.2 a 0.5 sin bajar `rough` de 0.78.
- Acepta también las opciones de `MeshStandardMaterial` (`map`, `emissive`, `transparent`…).

## 4. Primitivas

| Función | Uso |
|---|---|
| `rbox(w,h,d,r,sub)` | bloque de cantos redondos |
| `rcyl(r1,r2,h,bisel)` | cilindro o cono truncado |
| `lathe([[radio,y],…])` | torneado; perfil de abajo hacia arriba |
| `rod(a,b,r1,r2)` | churro entre dos puntos |
| `ball(r,detalle)` | esfera; detalle 5+ si se ve la silueta |
| `plate(puntos,grosor,bisel,agujeros,suave)` | silueta recortada; un agujero debe ser mayor que el bisel o se cierra |
| `sdfGeo(uni(k,cap(a,b,r1,r2),…),min,max,celda)` | formas orgánicas: manos, cuerpos, animales |
| `Kit` | junta piezas en una malla: `.add(geo,color,pos,rot,escala,lump)` |
| `Swarm` | muchas copias: humo, chispas, migas, hojas |
| `Ribbons` | vapor, estelas, tiras |
| `backdrop([[0,c],[1,c]])` | cielo o telón pintado |

- El color de `Kit.add` puede ser una función de la posición, para degradados o manchas.
- Quita dedos, brazos y cuellos rígidos: usa `sdfGeo` con cápsulas y una caja `min..max` con margen. Si falta un trozo, la caja lo cortó.
- Humo opaco: bolas pequeñas y separadas parecen piedras. Solápalas mucho, o usa `Ribbons`.
- Silueta orgánica: suma de senos de amplitud decreciente. Frecuencias bajas muy fuertes la vuelven poligonal.

## 5. Movimiento

- Anticipación, acción y asentamiento amortiguado: `Math.exp(-t*a)*Math.cos(t*b)`.
- `jitter(objeto, origen, k, .006)` para vibración de mano. Más de 0.02 parece un error.
- Aplasta y estira 2 pasos en los impactos, conservando volumen.
- Cámara fija con temblor mínimo. Un travelling solo si el prompt lo pide.
- Entre escenas, conserva la dirección en pantalla del objeto que cruza el corte.

## 6. Luz y color

- Una luz principal con sombra (`keyLight`) más una hemisférica. Añade otras solo si la referencia las muestra.
- El mapeo tonal aclara: si los colores salen lavados, oscurece los de base antes de tocar `exposure`.
- Los emisivos por encima de 1 se van a blanco; para un color saturado usa 0.5 a 0.8.
- Una luz puntual sin sombra atraviesa las paredes. Colócala donde no ilumine lo que no debe.

## 7. Rendimiento

El presupuesto de vista previa es de 83 ms por paso. En gráficos integrados:

- Repetidos en `InstancedMesh`; detalles pequeños con `BoxGeometry` simple.
- Decorado inmóvil: `luz.shadow.autoUpdate=false` y `luz.shadow.needsUpdate=true` una vez.
- Evita cubemaps y varias pasadas por cuadro.
- La exportación no depende de esta velocidad.

## 8. Exportación

- **Un códec aceptado graba 0 bytes.** `isTypeSupported` no es fiable; la plantilla graba una muestra real antes de elegir. No quites `probe`.
- **Pestaña oculta.** El navegador frena los temporizadores, así que la grabación en tiempo real se cancela con un aviso. El método cuadro a cuadro tolera mejor ese caso.
- **"Tainted canvas" o SecurityError.** Una textura vino de otro origen sin CORS. Usa archivos locales servidos por `scripts/serve`.
- **ffmpeg.wasm** descarga unos 31 MB. Con WebM H.264 solo cambia el contenedor; con VP9 recodifica y tarda varios minutos a 1080p.
- **Verificar el archivo:** ábrelo en un `<video>` y comprueba `duration`, `videoWidth` y `videoHeight`, y mira cuadros a ambos lados de cada corte.
- La primera carga necesita internet para Three.js. Las versiones están fijadas; no las cambies sin volver a probar.

## 9. Servir archivos

- Con geometría propia, el HTML funciona con doble clic y las referencias se ven en la comparación.
- Usar una imagen **como textura** (`loadTexture` o escenas en borrador) exige `http://`: ejecuta `scripts/serve`. Alternativa sin servidor: el botón de elegir imágenes que aparece al fallar la carga.
