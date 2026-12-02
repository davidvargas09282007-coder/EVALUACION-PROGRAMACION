<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.ejemplo.triangulo.Triangulo" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.DecimalFormatSymbols" %>
<%@ page import="java.util.Locale" %>
<%--
    procesarFigura.jsp
    Recibe los tres lados enviados por index.jsp, los valida, crea el objeto
    Triangulo y muestra la clasificación y el área calculada con Herón.
--%>
<%!
    /**
     * Da formato a un número para mostrarlo en español:
     * coma decimal y hasta cuatro decimales, sin ceros sobrantes.
     */
    private static String formatear(double valor) {
        DecimalFormat formato = new DecimalFormat(
                "#,##0.####",
                DecimalFormatSymbols.getInstance(Locale.forLanguageTag("es-ES")));
        return formato.format(valor);
    }
%>
<%
    // Permite que los acentos y símbolos lleguen correctamente en el POST.
    request.setCharacterEncoding("UTF-8");

    String error = null;
    Triangulo triangulo = null;

    /*
     * Validación y construcción:
     * 1. parsearLado convierte el texto en double y rechaza vacíos o no numéricos.
     * 2. El constructor de Triangulo comprueba positivos y desigualdad triangular.
     * 3. Si algo falla, se captura el mensaje para mostrarlo en pantalla.
     */
    try {
        double ladoA = Triangulo.parsearLado(request.getParameter("ladoA"), "a");
        double ladoB = Triangulo.parsearLado(request.getParameter("ladoB"), "b");
        double ladoC = Triangulo.parsearLado(request.getParameter("ladoC"), "c");
        triangulo = new Triangulo(ladoA, ladoB, ladoC);
    } catch (IllegalArgumentException excepcion) {
        error = excepcion.getMessage();
    }

    // Datos derivados que se usarán en la presentación del procedimiento.
    double semiperimetro = 0.0;
    double factorA = 0.0;
    double factorB = 0.0;
    double factorC = 0.0;
    double producto = 0.0;
    double area = 0.0;
    String clasificacion = "";

    if (triangulo != null) {
        semiperimetro = triangulo.getSemiperimetro();
        factorA = semiperimetro - triangulo.getLadoA();
        factorB = semiperimetro - triangulo.getLadoB();
        factorC = semiperimetro - triangulo.getLadoC();
        producto = Math.max(0.0, semiperimetro * factorA * factorB * factorC);
        area = triangulo.getArea();
        clasificacion = triangulo.getClasificacion();
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Calculadora de triángulos | Resultado</title>
    <link rel="stylesheet" href="css/estilos.css">
</head>
<body>
<main class="contenedor">
    <% if (error != null) { %>
    <%-- ==================== CASO DE ERROR ==================== --%>
    <header class="cabecera">
        <p class="etiqueta">Validación</p>
        <h1>No se pudo calcular el triángulo</h1>
    </header>

    <section class="tarjeta alerta" role="alert">
        <h2 class="titulo-tarjeta">Revisa los datos</h2>
        <p><%= error %></p>
        <p class="nota">
            Recuerda que los tres lados deben ser números mayores que cero y que
            cada uno debe ser menor que la suma de los otros dos.
        </p>
        <div class="acciones">
            <a class="boton" href="index.jsp">Volver e intentar de nuevo</a>
        </div>
    </section>
    <% } else { %>
    <%-- ==================== CASO CORRECTO ==================== --%>
    <header class="cabecera">
        <p class="etiqueta">Resultado del cálculo</p>
        <h1>Triángulo <%= clasificacion.toLowerCase(Locale.forLanguageTag("es-ES")) %></h1>
        <p class="subtitulo">
            Los tres lados forman un triángulo válido. El orden en que se
            escribieron no afecta el resultado.
        </p>
    </header>

    <section class="tarjeta" aria-labelledby="titulo-datos">
        <h2 id="titulo-datos" class="titulo-tarjeta">Datos del triángulo</h2>

        <div class="rejilla-datos">
            <article class="dato">
                <span class="dato-etiqueta">Lado a</span>
                <strong class="dato-valor"><%= formatear(triangulo.getLadoA()) %></strong>
            </article>
            <article class="dato">
                <span class="dato-etiqueta">Lado b</span>
                <strong class="dato-valor"><%= formatear(triangulo.getLadoB()) %></strong>
            </article>
            <article class="dato">
                <span class="dato-etiqueta">Lado c</span>
                <strong class="dato-valor"><%= formatear(triangulo.getLadoC()) %></strong>
            </article>
            <article class="dato">
                <span class="dato-etiqueta">Perímetro</span>
                <strong class="dato-valor"><%= formatear(triangulo.getPerimetro()) %></strong>
            </article>
        </div>

        <p class="insignia">
            Clasificación: <strong><%= clasificacion %></strong>
        </p>
    </section>

    <section class="tarjeta" aria-labelledby="titulo-procedimiento">
        <h2 id="titulo-procedimiento" class="titulo-tarjeta">Procedimiento con la fórmula de Herón</h2>

        <div class="bloque-formula">
            <h3>1. Semiperímetro</h3>
            <p class="formula">s = (a + b + c) / 2</p>
            <p class="formula">
                s = (<%= formatear(triangulo.getLadoA()) %>
                + <%= formatear(triangulo.getLadoB()) %>
                + <%= formatear(triangulo.getLadoC()) %>) / 2
                = <strong><%= formatear(semiperimetro) %></strong>
            </p>
        </div>

        <div class="bloque-formula">
            <h3>2. Área</h3>
            <p class="formula">Área = √[ s · (s − a) · (s − b) · (s − c) ]</p>
            <p class="formula">
                Área = √[ <%= formatear(semiperimetro) %>
                · <%= formatear(factorA) %>
                · <%= formatear(factorB) %>
                · <%= formatear(factorC) %> ]
            </p>
            <p class="formula">
                Área = √<%= formatear(producto) %>
                ≈ <strong><%= formatear(area) %></strong>
            </p>
        </div>

        <p class="resultado-area">
            <span>Área del triángulo</span>
            <strong><%= formatear(area) %> unidades²</strong>
        </p>
    </section>

    <div class="acciones">
        <a class="boton" href="index.jsp">Calcular otro triángulo</a>
    </div>
    <% } %>
</main>

<footer class="pie">
    <p>Proyecto académico · Java + JSP + HTML + CSS</p>
</footer>
</body>
</html>
