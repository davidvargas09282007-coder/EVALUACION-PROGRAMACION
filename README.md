# Calculadora de triángulos (Java + JSP)

Aplicación web académica que recibe las longitudes de los tres lados de un
triángulo, valida los datos, clasifica la figura y calcula su área con la
**fórmula de Herón**.

Está hecha únicamente con **Java, JSP, HTML y CSS**. No usa JavaScript,
frameworks de frontend ni bases de datos.

---

## 1. Requisitos

- **JDK 17 o superior** instalado.
- Conexión a internet la primera vez (Maven descarga el servidor y las
  dependencias).
- No es necesario instalar Maven ni Tomcat: el proyecto incluye el
  **Maven Wrapper** (`mvnw` / `mvnw.cmd`) y un servidor **Jetty** embebido.

Comprobar la versión de Java:

```bash
java -version
```

---

## 2. Cómo ejecutar el proyecto

### Windows (PowerShell o CMD)

Desde la carpeta `pgr`:

```powershell
.\mvnw.cmd clean jetty:run
```

En CMD también funciona:

```bat
mvnw.cmd clean jetty:run
```

### Linux / macOS

```bash
chmod +x mvnw
./mvnw clean jetty:run
```

Cuando aparezca el mensaje de que Jetty está iniciado, abrir en el navegador:

**http://localhost:8080/triangulo/**

Para detener el servidor: `Ctrl + C` en la terminal.

### Ejecutar desde IntelliJ IDEA (opcional)

1. Abrir la carpeta del proyecto o el archivo `pom.xml` como proyecto Maven.
2. Esperar a que IntelliJ descargue las dependencias.
3. En la ventana **Maven**, ejecutar el objetivo `jetty:run`
   (o usar la terminal integrada con `.\mvnw.cmd jetty:run`).
4. Abrir **http://localhost:8080/triangulo/**.

---

## 3. Estructura del proyecto

```text
pgr/
├── pom.xml                                  Configuración de Maven, dependencias y servidor Jetty
├── mvnw / mvnw.cmd                          Maven Wrapper: permite ejecutar sin instalar Maven
├── .mvn/wrapper/maven-wrapper.properties    Versión de Maven que descarga el wrapper
├── README.md                                Esta guía
└── src/
    └── main/
        ├── java/
        │   └── com/ejemplo/triangulo/
        │       └── Triangulo.java           Lógica: validación, clasificación y área
        └── webapp/
            ├── index.jsp                    Formulario de entrada
            ├── procesarFigura.jsp           Recepción de datos, resultado o error
            ├── css/
            │   └── estilos.css              Presentación visual y diseño responsivo
            └── WEB-INF/
                └── web.xml                  Configuración mínima de la aplicación web
```

### Responsabilidad de cada archivo

| Archivo | Responsabilidad |
|---|---|
| `index.jsp` | Muestra el formulario HTML. No calcula nada. |
| `procesarFigura.jsp` | Recibe los parámetros, llama a la lógica Java y presenta el resultado. |
| `Triangulo.java` | Valida los lados, clasifica el triángulo y calcula perímetro, semiperímetro y área. |
| `estilos.css` | Da formato visual a las dos páginas. |
| `web.xml` | Indica que `index.jsp` es la página de bienvenida. |
| `pom.xml` | Declara el proyecto WAR, la versión de Java y el servidor Jetty. |

La idea es separar **presentación** (JSP/HTML/CSS) de **lógica de negocio**
(`Triangulo.java`). Así el código es más limpio, se entiende mejor y se puede
probar o reutilizar sin depender de la interfaz.

---

## 4. Flujo de funcionamiento

```text
Usuario
  │
  │  escribe a, b y c en index.jsp
  ▼
Formulario HTML  ──POST──►  procesarFigura.jsp
                                │
                                │ request.getParameter("ladoA"), etc.
                                ▼
                     Triangulo.parsearLado(...)
                     ├── ¿está vacío?        → error
                     ├── ¿es un número?      → error si no
                     └── ¿es finito?         → error si no
                                │
                                ▼
                     new Triangulo(a, b, c)
                     ├── ¿todos > 0?                  → error si no
                     └── ¿desigualdad triangular?     → error si no
                                │
                                ▼
                     getClasificacion() + getArea()
                                │
                                ▼
                     procesarFigura.jsp muestra
                     clasificación, procedimiento y área
```

### ¿Por qué se usa POST?

Porque los datos no deben viajar en la URL. Con POST el navegador envía los
valores en el cuerpo de la petición, y el JSP los obtiene con
`request.getParameter(...)`.

### ¿Por qué se valida en el servidor si el HTML ya valida?

Los atributos HTML `required`, `type="number"` y `min="0"` mejoran la
experiencia del usuario, pero se pueden saltar fácilmente (por ejemplo,
modificando la petición). La validación definitiva siempre debe estar en el
servidor.

---

## 5. Validaciones realizadas

1. **Campos completos:** los tres lados deben llegar con un valor.
2. **Números válidos:** se aceptan enteros y decimales, con punto o coma
   (`3.5` o `3,5`). Se rechazan textos, `NaN` e infinitos.
3. **Valores positivos:** un lado no puede medir cero ni ser negativo.
4. **Desigualdad triangular:** cada lado debe ser estrictamente menor que la
   suma de los otros dos:
   - `a < b + c`
   - `b < a + c`
   - `c < a + b`

Ejemplo inválido: `1, 2, 3`. Como `1 + 2 = 3`, los segmentos quedan
“aplastados” y no forman un triángulo. El programa muestra el error y un
enlace para volver al formulario.

La comprobación incluye un pequeño margen proporcional al tamaño de los lados.
Sin ese margen, casos como `0.1, 0.2, 0.3` podrían aceptarse por un error de
redondeo de `double` (la suma da `0.30000000000000004`), aunque en realidad
también forman una línea recta.

---

## 6. Clasificación del triángulo

Se comparan las longitudes de los lados:

| Condición | Clasificación |
|---|---|
| Los tres lados son iguales | **Equilátero** |
| Exactamente dos lados son iguales | **Isósceles** |
| Los tres lados son diferentes | **Escaleno** |

En Java se usa una pequeña **tolerancia** (`1e-9`) al comparar `double`, porque
los números decimales pueden tener errores mínimos de representación. Por
ejemplo, dos valores que el usuario escribió iguales no deberían considerarse
distintos por una diferencia de `0.000000000000001`.

---

## 7. Cálculo del área con la fórmula de Herón

Primero se calcula el **semiperímetro**:

```text
s = (a + b + c) / 2
```

Después se aplica la fórmula de Herón:

```text
Área = √( s · (s − a) · (s − b) · (s − c) )
```

En Java:

```java
double s = (ladoA + ladoB + ladoC) / 2.0;
double area = Math.sqrt(s * (s - ladoA) * (s - ladoB) * (s - ladoC));
```

### Ejemplo 1: lados 5, 5 y 6

```text
s = (5 + 5 + 6) / 2 = 8
Área = √(8 · (8−5) · (8−5) · (8−6))
Área = √(8 · 3 · 3 · 2)
Área = √144 = 12
```

Es un triángulo **isósceles** con área **12 unidades²**.

### Ejemplo 2: lados 3, 4 y 5

```text
s = (3 + 4 + 5) / 2 = 6
Área = √(6 · 3 · 2 · 1) = √36 = 6
```

Es un triángulo **escaleno** con área **6 unidades²**.

### Ejemplo 3: lados 2, 2 y 2

```text
s = 3
Área = √(3 · 1 · 1 · 1) = √3 ≈ 1,7321
```

Es un triángulo **equilátero**.

> El orden de los lados no altera el resultado porque la suma y la
> multiplicación son operaciones conmutativas.

---

## 8. Guía para defender el proyecto

Estas son las preguntas más probables y una respuesta breve para cada una.

### ¿Qué hace `index.jsp`?

Solo muestra el formulario. Tiene tres campos `input type="number"` con
nombres `ladoA`, `ladoB` y `ladoC`, y los envía por POST a
`procesarFigura.jsp` mediante el atributo `action`.

### ¿Qué hace `procesarFigura.jsp`?

Recibe los parámetros con `request.getParameter(...)`, los convierte a números,
crea un objeto `Triangulo`, captura los errores de validación y muestra el
resultado o el mensaje de error. Es la capa de presentación y control.

### ¿Dónde está la lógica de cálculo?

En `src/main/java/com/ejemplo/triangulo/Triangulo.java`. Allí están las
validaciones geométricas, la clasificación y la fórmula de Herón. Separar esta
lógica del JSP permite reutilizarla y mantener el proyecto ordenado.

### ¿Por qué el constructor de `Triangulo` valida los datos?

Porque así es imposible crear un triángulo inválido. Si los lados no cumplen
las reglas, el constructor lanza `IllegalArgumentException` y el JSP muestra
el mensaje. Esto se conoce como **invariante de la clase**: todo objeto
`Triangulo` que exista es válido.

### ¿Qué es la desigualdad triangular?

Es la condición geométrica que deben cumplir tres segmentos para formar un
triángulo: cada lado debe ser menor que la suma de los otros dos. Si un lado
es igual o mayor que la suma de los otros, no se puede cerrar la figura.

### ¿Cómo se clasifica el triángulo?

Se comparan los tres lados:

- Si `a == b == c`: equilátero.
- Si dos son iguales: isósceles.
- Si los tres son distintos: escaleno.

La comparación usa una tolerancia para evitar problemas con decimales.

### ¿Por qué se usa `double`?

Porque los lados pueden tener decimales (`3.5`, `2.75`, etc.). `int` solo
permitiría números enteros.

### ¿Qué es el semiperímetro?

Es la mitad del perímetro: `s = (a + b + c) / 2`. Aparece en la fórmula de
Herón y permite calcular el área conociendo únicamente los tres lados.

### ¿Qué pasa si el área diera un número negativo dentro de la raíz?

No debería ocurrir porque los lados se validan antes. Aun así, el código usa
`Math.max(0.0, producto)` para protegerse de errores mínimos de redondeo y
evitar un `NaN`.

### ¿Por qué se usa `request.setCharacterEncoding("UTF-8")`?

Para que los acentos y caracteres especiales enviados por POST se lean
correctamente. Además, los JSP declaran `pageEncoding="UTF-8"` y el proyecto
compila con `UTF-8`.

### ¿Qué es Maven?

Es una herramienta de construcción que descarga dependencias, compila el
código Java y empaqueta la aplicación web en un archivo `.war`. El archivo
`pom.xml` contiene esa configuración.

### ¿Qué es el archivo `.war`?

Es el paquete de una aplicación web Java. Contiene los JSP, el CSS, las clases
compiladas y la configuración. Se puede desplegar en un servidor como Tomcat,
Jetty u otro compatible con Jakarta EE.

### ¿Qué es Jetty y por qué se usa?

Jetty es un servidor web Java. El plugin de Maven lo inicia automáticamente con
`jetty:run`, sin necesidad de instalar Tomcat. Es la forma más sencilla de
ejecutar el proyecto en cualquier equipo.

### ¿Qué diferencia hay entre GET y POST?

GET envía los datos en la URL y se usa para consultas. POST los envía en el
cuerpo de la petición y es más adecuado para formularios con datos que no
deben quedar visibles en la barra de direcciones. Este proyecto usa POST.

---

## 9. Despliegue alternativo en Tomcat

Si se prefiere entregar el WAR a un servidor Tomcat:

```powershell
.\mvnw.cmd clean package
```

Se genera:

```text
target/triangulo-web.war
```

Pasos:

1. Copiar `triangulo-web.war` dentro de la carpeta `webapps` de **Tomcat 10.1
   o superior** (versiones compatibles con Jakarta EE 10).
2. Iniciar Tomcat.
3. Abrir **http://localhost:8080/triangulo-web/**.

> Importante: Tomcat 9 o anterior usa el paquete `javax.servlet` y no es
> compatible con este proyecto, que utiliza `jakarta.servlet`.

---

## 10. Solución de problemas

| Problema | Posible solución |
|---|---|
| `java` no se reconoce | Instalar JDK 17+ y configurar `JAVA_HOME` / `PATH`. |
| `mvnw` no se reconoce en PowerShell | Usar `.\mvnw.cmd` (con punto y barra invertida). |
| El puerto 8080 está ocupado | Cambiar `<port>8080</port>` en `pom.xml` o detener el proceso que lo usa. |
| La página da 404 | Abrir exactamente `http://localhost:8080/triangulo/`. |
| Los acentos se ven mal | Verificar que la terminal y el navegador usen UTF-8; el proyecto ya está configurado en UTF-8. |
| Fallo al descargar dependencias | Revisar la conexión a internet y volver a ejecutar el comando. |
| Quiero empezar de cero | Ejecutar `.\mvnw.cmd clean` y luego `.\mvnw.cmd jetty:run`. |

---

## 11. Posibles mejoras (para ampliar el proyecto)

- Añadir pruebas unitarias de `Triangulo` con JUnit.
- Migrar la lógica de `procesarFigura.jsp` a un `Servlet` (patrón MVC).
- Usar JSTL para evitar scriptlets en los JSP.
- Guardar un historial de cálculos en una base de datos.
- Calcular también alturas, tipo de ángulo (rectángulo, acutángulo,
  obtusángulo) o dibujar el triángulo con SVG.
- Internacionalizar los textos (español/inglés).
