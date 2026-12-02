<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%--
    index.jsp
    Página de entrada. Solo presenta el formulario HTML; no contiene lógica
    de cálculo. Los datos se envían por POST a procesarFigura.jsp.
--%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Calculadora educativa de triángulos: clasificación y área con la fórmula de Herón.">
    <title>Calculadora de triángulos | Inicio</title>
    <link rel="stylesheet" href="css/estilos.css">
</head>
<body>
<main class="contenedor">
    <header class="cabecera">
        <p class="etiqueta">Geometría · Fórmula de Herón</p>
        <h1>Calculadora de triángulos</h1>
        <p class="subtitulo">
            Escribe las longitudes de los tres lados. El orden no importa:
            la aplicación los valida, clasifica el triángulo y calcula su área.
        </p>
    </header>

    <section class="tarjeta" aria-labelledby="titulo-formulario">
        <h2 id="titulo-formulario" class="titulo-tarjeta">Datos del triángulo</h2>

        <form action="procesarFigura.jsp" method="post" class="formulario">
            <div class="campo">
                <label for="ladoA">Lado a</label>
                <input type="number"
                       id="ladoA"
                       name="ladoA"
                       placeholder="Ej. 5"
                       step="any"
                       min="0"
                       inputmode="decimal"
                       autocomplete="off"
                       required>
            </div>

            <div class="campo">
                <label for="ladoB">Lado b</label>
                <input type="number"
                       id="ladoB"
                       name="ladoB"
                       placeholder="Ej. 5"
                       step="any"
                       min="0"
                       inputmode="decimal"
                       autocomplete="off"
                       required>
            </div>

            <div class="campo">
                <label for="ladoC">Lado c</label>
                <input type="number"
                       id="ladoC"
                       name="ladoC"
                       placeholder="Ej. 6"
                       step="any"
                       min="0"
                       inputmode="decimal"
                       autocomplete="off"
                       required>
            </div>

            <button type="submit" class="boton">Calcular triángulo</button>
        </form>

        <p class="nota">
            Puedes usar números enteros o decimales (por ejemplo,
            <strong>3.5</strong>). Los tres lados deben ser mayores que cero
            y formar un triángulo.
        </p>
    </section>

    <section class="tarjeta informativa" aria-labelledby="titulo-informacion">
        <h2 id="titulo-informacion" class="titulo-tarjeta">¿Qué hace el programa?</h2>
        <ol class="pasos">
            <li>Recibe los tres lados numéricos desde este formulario.</li>
            <li>Comprueba que sean positivos y que cumplan la desigualdad triangular.</li>
            <li>Clasifica el triángulo como equilátero, isósceles o escaleno.</li>
            <li>Calcula el área con la fórmula de Herón y muestra el resultado.</li>
        </ol>
    </section>
</main>

<footer class="pie">
    <p>Proyecto académico · Java + JSP + HTML + CSS</p>
</footer>
</body>
</html>
