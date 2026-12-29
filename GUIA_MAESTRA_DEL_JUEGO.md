# El Claro del Umbral — Guía Maestra de Historia, Mecánicas y Puzzles

## 1. Mirada del Equipo Multidisciplinario

- **Neurocientífico (Desarrollo Cognitivo, 8–11 años):**
  - A esta edad el cerebro disfruta enormemente la **causalidad en dos pasos** (*"encontré A y B por separado -> comprendo para qué sirven juntos -> fabrico C -> desbloqueo algo que antes era imposible"*). Esto entrena **memoria de trabajo, planificación ejecutiva y atención selectiva** mucho más que hacer clic directo en botones que resuelven todo solos.
  - Los códigos escondidos en el entorno (que requieren volver a mirar con una **Lupa** o bajo la **luz de un farol**) entrenan la **observación paciente** frente a la hiperestimulación inmediata, sin sentirse como una tarea escolar.
- **Narrador y Diseñador de Juego:**
  - Ningún objeto ni puzzle debe sentirse "puesto porque sí". Cada cerradura, herramienta rota o inscripción cuenta **quién fue el último Guardabosques**, por qué cerró el puesto cuando creció el pueblo de *Valle Alto* y cómo restaurar el puente entre los humanos y el bosque.
- **Artista Visual:**
  - Las pistas (números tallados en la corteza de un árbol, marcas de nivel de agua en una piedra, símbolos en un plano) se integran con el mismo **trazo de tinta fina y acuarela**, haciendo un *zoom* ilustrado en primer plano cuando el jugador usa la **Lupa** sobre el lugar correcto.
- **Desarrollador (Godot 4):**
  - Incorporamos en la **Mochila** un modo **"Combinar"** limpio e intuitivo y un **validador geométrico de polígonos de piso** por escena para que los pies del personaje nunca floten ni pisen muebles, muros o agua.

---

## 2. Nuevas Mecánicas Base a Incorporar en Todo el Juego

### A. Combinación de Objetos en la Mochila (Crafting Lógico)
Dentro de la Mochila, al tocar un objeto podrás elegir **"Usar / Equipar"** o **"Combinar con..."** y seleccionar un segundo objeto. Si la combinación tiene sentido físico, se unen creando un objeto nuevo funcional.

- **Farol de bronce vacío** *(Claro)* + **Vela de cera y Caja de fósforos** *(Cabaña)* = **Farol Cálido Encendido** (indispensable para iluminar la noche).
- **Rama resistente** *(Claro)* + **Gancho con cordel** *(Puesto)* = **Vara con Gancho** (para alcanzar objetos altos o fuera de alcance, como la Celda solar en el techo).
- **Paño de lino seco** *(Cabaña)* + **Agua limpia del arroyo** *(tras abrir la compuerta)* = **Paño Húmedo** (para limpiar la resina/hollín de la piedra grabada y la lente del Observatorio).
- **Frasco medidor** *(Cabaña)* + **Carbón vegetal + Grava y Raíces** *(Humedal, Cap. 3)* = **Cartucho Filtrante Natural** (biofiltro vivo para purificar el agua en el Invernadero).

### B. Puzzles de Observación Deductiva Cruzada (Códigos en el Entorno + Lupa)
- **Código tallado en la corteza + Lupa de latón:** Una cerradura mecánica de 3 ruedas numéricas (`0-9`) protege el cuarto de válvulas del Invernadero (o cofre del Guardabosques). En la corteza de un árbol antiguo hay un raspón diminuto ilegible a simple vista; al usar la **Lupa de latón** sobre esa marca se abre un primer plano ilustrado con los números tallados (`4 - 2 - 7`), que luego el jugador introduce manualmente en el candado.
- **Marcas ocultas al calor del Farol Encendido:** Una nota antigua revela un diagrama secreto trazado en savia cuando se acerca el Farol ya encendido con los fósforos.

---

## 3. Estructura Completa en 3 Capítulos + Epílogo

1. **Capítulo 1 — Las Raíces y la Corriente (Día -> Noche):**
   - Claro seco -> Combinación `Rama + Gancho` -> Cabaña del Guardabosques -> Circuito eléctrico de la Compuerta -> Restauración del agua -> Combinación `Farol vacío + Fósforos` -> Salto del arroyo de noche, 3 Orbes y despertar del Gran Árbol.
2. **Capítulo 2 — El Faro de las Copas (Noche Estrellada):**
   - Subida con `Mapa + Brújula` -> Combinación `Paño + Agua` para limpiar grabados -> Lectura con `Lupa` -> Calibración del Faro Estelar de luz ámbar (protección de aves migratorias frente a contaminación lumínica) -> Descubrimiento por el ocular del **Invernadero del Humedal**.
3. **Capítulo 3 — El Invernadero del Humedal y el Código del Roble (Bruma del Amanecer):**
   - Frontera entre el bosque y *Valle Alto* -> Búsqueda del código numérico tallado en corteza usando la `Lupa` -> Ingreso manual del código en la cerradura de hierro -> Armado del **Biofiltro Vivo** combinando materiales naturales -> Epílogo al Amanecer con el bosque y el pueblo en armonía.
