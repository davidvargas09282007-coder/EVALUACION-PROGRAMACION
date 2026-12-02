package com.ejemplo.triangulo;

/**
 * Modelo que representa un triángulo a partir de las longitudes de sus tres lados.
 *
 * <p>Esta clase concentra la lógica del negocio para que los JSP se dediquen
 * únicamente a recibir datos y mostrar la respuesta. Al crear un objeto
 * {@code Triangulo} se garantiza que sus lados son válidos; si no lo son,
 * se lanza una {@link IllegalArgumentException} con un mensaje listo para
 * mostrar al usuario.</p>
 *
 * <p>El orden en que se reciben los lados no importa: la suma, la
 * clasificación y el área son operaciones simétricas.</p>
 */
public final class Triangulo {

    /**
     * Tolerancia para comparar números decimales.
     *
     * <p>Los valores {@code double} no siempre son exactos (por ejemplo,
     * 0.1 + 0.2 no da exactamente 0.3). Esta tolerancia evita que dos lados
     * que el usuario escribió iguales se consideren distintos por un error
     * mínimo de representación.</p>
     */
    private static final double TOLERANCIA = 1e-9;

    private final double ladoA;
    private final double ladoB;
    private final double ladoC;

    /**
     * Crea un triángulo validando las tres longitudes.
     *
     * @param ladoA longitud del primer lado
     * @param ladoB longitud del segundo lado
     * @param ladoC longitud del tercer lado
     * @throws IllegalArgumentException si algún lado no es positivo o si
     *                                  los tres valores no cumplen la
     *                                  desigualdad triangular
     */
    public Triangulo(double ladoA, double ladoB, double ladoC) {
        validarLado(ladoA, "a");
        validarLado(ladoB, "b");
        validarLado(ladoC, "c");

        if (!cumpleDesigualdadTriangular(ladoA, ladoB, ladoC)) {
            throw new IllegalArgumentException(
                    "Con esas longitudes no se puede construir un triángulo: "
                            + "cada lado debe ser estrictamente menor que la suma de los otros dos.");
        }

        this.ladoA = ladoA;
        this.ladoB = ladoB;
        this.ladoC = ladoC;
    }

    /**
     * Convierte el texto recibido desde el formulario en un número decimal.
     *
     * <p>Acepta tanto el punto como la coma como separador decimal, de modo
     * que el usuario pueda escribir {@code 3.5} o {@code 3,5}. Además rechaza
     * valores vacíos, textos no numéricos e infinitos.</p>
     *
     * @param texto  valor escrito por el usuario
     * @param nombre nombre del lado ("a", "b" o "c") para los mensajes de error
     * @return el número convertido
     * @throws IllegalArgumentException si el texto no representa un número válido
     */
    public static double parsearLado(String texto, String nombre) {
        if (texto == null || texto.trim().isEmpty()) {
            throw new IllegalArgumentException("Debes completar el lado " + nombre + ".");
        }

        // Se admite la coma decimal; internamente Java siempre usa el punto.
        String limpio = texto.trim().replace(',', '.');

        double valor;
        try {
            valor = Double.parseDouble(limpio);
        } catch (NumberFormatException excepcion) {
            throw new IllegalArgumentException(
                    "El lado " + nombre + " debe ser un número válido.");
        }

        if (!Double.isFinite(valor)) {
            throw new IllegalArgumentException(
                    "El lado " + nombre + " debe ser un número finito.");
        }

        return valor;
    }

    /**
     * Comprueba que un lado sea un número positivo.
     *
     * <p>Un triángulo no puede tener lados de longitud cero ni negativa.</p>
     */
    private static void validarLado(double valor, String nombre) {
        if (!Double.isFinite(valor)) {
            throw new IllegalArgumentException(
                    "El lado " + nombre + " debe ser un número finito.");
        }
        if (valor <= 0) {
            throw new IllegalArgumentException(
                    "El lado " + nombre + " debe ser mayor que cero.");
        }
    }

    /**
     * Aplica la desigualdad triangular.
     *
     * <p>Para que tres segmentos formen un triángulo, cada uno debe ser
     * estrictamente menor que la suma de los otros dos. Si un lado mide
     * igual o más que la suma de los otros, los segmentos quedan
     * "aplastados" y no forman un triángulo.</p>
     *
     * <p>Se añade un margen proporcional al tamaño de los lados para evitar
     * que errores de redondeo acepten casos degenerados. Por ejemplo, con
     * 0.1, 0.2 y 0.3 la suma en {@code double} puede dar 0.30000000000000004;
     * sin margen parecería un triángulo válido, aunque en realidad es una
     * línea recta.</p>
     */
    private static boolean cumpleDesigualdadTriangular(double a, double b, double c) {
        double escala = Math.max(1.0, Math.max(a, Math.max(b, c)));
        double margen = TOLERANCIA * escala;

        return a + b > c + margen
                && a + c > b + margen
                && b + c > a + margen;
    }

    /**
     * Calcula el semiperímetro: la mitad del perímetro.
     *
     * <p>Es el valor {@code s} que utiliza la fórmula de Herón:</p>
     * <pre>s = (a + b + c) / 2</pre>
     *
     * @return el semiperímetro del triángulo
     */
    public double getSemiperimetro() {
        return (ladoA + ladoB + ladoC) / 2.0;
    }

    /**
     * Calcula el perímetro completo del triángulo.
     *
     * @return la suma de los tres lados
     */
    public double getPerimetro() {
        return ladoA + ladoB + ladoC;
    }

    /**
     * Calcula el área con la fórmula de Herón.
     *
     * <pre>
     * s = (a + b + c) / 2
     * Área = √(s · (s - a) · (s - b) · (s - c))
     * </pre>
     *
     * <p>Como los lados ya fueron validados, el producto debería ser positivo.
     * Se usa {@link Math#max(double, double)} con cero para protegerse de
     * pequeñísimos errores de redondeo que podrían producir un valor negativo
     * y, por tanto, un {@code NaN} al aplicar la raíz cuadrada.</p>
     *
     * @return el área del triángulo
     */
    public double getArea() {
        double s = getSemiperimetro();
        double producto = s * (s - ladoA) * (s - ladoB) * (s - ladoC);
        return Math.sqrt(Math.max(0.0, producto));
    }

    /**
     * Clasifica el triángulo según la longitud de sus lados.
     *
     * <ul>
     *   <li><strong>Equilátero:</strong> los tres lados son iguales.</li>
     *   <li><strong>Isósceles:</strong> exactamente dos lados son iguales.</li>
     *   <li><strong>Escaleno:</strong> los tres lados son diferentes.</li>
     * </ul>
     *
     * @return "Equilátero", "Isósceles" o "Escaleno"
     */
    public String getClasificacion() {
        boolean aIgualB = sonPracticamenteIguales(ladoA, ladoB);
        boolean aIgualC = sonPracticamenteIguales(ladoA, ladoC);
        boolean bIgualC = sonPracticamenteIguales(ladoB, ladoC);

        if (aIgualB && bIgualC) {
            return "Equilátero";
        }
        if (aIgualB || aIgualC || bIgualC) {
            return "Isósceles";
        }
        return "Escaleno";
    }

    /**
     * Compara dos longitudes usando una tolerancia relativa.
     *
     * <p>La tolerancia crece con el tamaño de los números para que la
     * comparación funcione tanto con valores pequeños como grandes.</p>
     */
    private static boolean sonPracticamenteIguales(double primero, double segundo) {
        double escala = Math.max(1.0, Math.max(Math.abs(primero), Math.abs(segundo)));
        return Math.abs(primero - segundo) <= TOLERANCIA * escala;
    }

    public double getLadoA() {
        return ladoA;
    }

    public double getLadoB() {
        return ladoB;
    }

    public double getLadoC() {
        return ladoC;
    }
}
