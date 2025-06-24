<?php
require_once "modelos/productos.modelo.php";
require_once "modelos/categorias.modelo.php";

class ControladorReportes
{
    public static function ctrDescargarReporte($tipo)
    {
        $tabla = "productos";
        $productos = ModeloProductos::mdlObtenerDatosReporte($tabla);

        if ($tipo == "pdf") {
            require_once "extensiones/tcpdf/tcpdf.php";

            ob_end_clean();

            $pdf = new TCPDF();
            $pdf->SetAutoPageBreak(true, 15);
            $pdf->AddPage();
            $pdf->SetFont('helvetica', 'B', 12);

            // Título del reporte
            $pdf->Cell(0, 10, 'Reporte de Productos', 0, 1, 'C');
            $pdf->Ln(5);

            // Encabezado de tabla
            function imprimirEncabezado($pdf)
            {
                $pdf->SetFont('helvetica', 'B', 10);
                $pdf->SetFillColor(200, 200, 200);
                
                $pdf->Cell(40, 10, 'Código', 1, 0, 'C', true);
                $pdf->Cell(70, 10, 'Descripción', 1, 0, 'C', true);
                $pdf->Cell(40, 10, 'Categoría', 1, 0, 'C', true);
                $pdf->Cell(20, 10, 'Stock', 1, 0, 'C', true);
                $pdf->Cell(20, 10, 'Precio', 1, 1, 'C', true);
            }

            imprimirEncabezado($pdf);
            $pdf->SetFont('helvetica', '', 10);

            $totalPrecio = 0;

            foreach ($productos as $producto) {
                if ($pdf->GetY() > 270) {
                    $pdf->AddPage();
                    imprimirEncabezado($pdf);
                }

                $categoria = ModeloCategorias::mdlMostrarCategorias("categorias", "id", $producto["id_categoria"]);
                $subtotal = $producto["stock"] * $producto["precio_compra"];
                $totalPrecio += $subtotal;

                // Posición inicial
                $x = $pdf->GetX();
                $y = $pdf->GetY();

                // MultiCell para Código
                $pdf->MultiCell(40, 10, $producto["codigo"], 1, 'C');

                // Calcular altura alcanzada por Código
                $y_fin_codigo = $pdf->GetY();

                // Volver a la posición inicial para la descripción
                $pdf->SetXY($x + 40, $y);

                // MultiCell para Descripción
                $pdf->MultiCell(70, 10, $producto["descripcion"], 1, 'L');

                // Calcular altura alcanzada por Descripción
                $y_fin_descripcion = $pdf->GetY();

                // Determinar la mayor altura alcanzada
                $altura_max = max($y_fin_codigo, $y_fin_descripcion);

                // Ajustar la posición para las demás celdas
                $pdf->SetXY($x + 110, $y);

                $pdf->Cell(40, $altura_max - $y, $categoria["categoria"], 1, 0, 'C');
                $pdf->Cell(20, $altura_max - $y, $producto["stock"], 1, 0, 'C');
                $pdf->Cell(20, $altura_max - $y, number_format($producto["precio_compra"], 2), 1, 1, 'C');
            }

            // Línea de total
            $pdf->SetFont('helvetica', 'B', 12);
            $pdf->Cell(150, 10, 'TOTAL:', 1, 0, 'L', true);
            $pdf->Cell(40, 10, '$' . number_format($totalPrecio, 2), 1, 1, 'C', true);

            $pdf->Output('reporte_productos.pdf', 'I');

        } elseif ($tipo == "excel") {
            header("Content-Type: application/vnd.ms-excel");
            header("Content-Disposition: attachment; filename=reporte_productos.xls");

            echo "Codigo\tDescripcion\tCategoria\tStock\tPrecio Compra\tSubtotal\n";

            $totalPrecio = 0;

            foreach ($productos as $producto) {
                $categoria = ModeloCategorias::mdlMostrarCategorias("categorias", "id", $producto["id_categoria"]);
                $subtotal = $producto["stock"] * $producto["precio_compra"];
                $totalPrecio += $subtotal;

                echo "{$producto["codigo"]}\t{$producto["descripcion"]}\t{$categoria["categoria"]}\t{$producto["stock"]}\t" . 
                     number_format($producto["precio_compra"], 2) . "\t" . number_format($subtotal, 2) . "\n";
            }

            echo "\t\t\tTOTAL\t" . number_format($totalPrecio, 2) . "\n";
        }
    }
}
