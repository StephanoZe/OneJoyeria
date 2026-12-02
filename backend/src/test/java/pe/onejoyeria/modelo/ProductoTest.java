package pe.onejoyeria.modelo;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.*;

/** Pruebas unitarias de las reglas de estado de una pieza (RN-04 y RN-05). */
class ProductoTest {

    private Producto pieza(int stockActual, int stockMinimo) {
        Producto p = new Producto();
        p.setStockActual(stockActual);
        p.setStockMinimo(stockMinimo);
        return p;
    }

    @Test
    @DisplayName("RN-04: una pieza con 0 unidades está agotada")
    void piezaSinStockEstaAgotada() {
        Producto p = pieza(0, 3);

        assertTrue(p.estaAgotado());
        assertFalse(p.tieneStockBajo());
        assertEquals("Agotado", p.estado());
        System.out.println("Stock: 0 | Mínimo: 3 | Estado: " + p.estado());
    }

    @Test
    @DisplayName("RN-05: una pieza en su stock mínimo tiene stock bajo")
    void piezaEnSuMinimoTieneStockBajo() {
        Producto p = pieza(3, 3);

        assertFalse(p.estaAgotado());
        assertTrue(p.tieneStockBajo());
        assertEquals("Stock bajo", p.estado());
        System.out.println("Stock: 3 | Mínimo: 3 | Estado: " + p.estado());
    }

    @Test
    @DisplayName("Una pieza con más unidades que su mínimo está disponible")
    void piezaConStockSuficienteEstaDisponible() {
        Producto p = pieza(10, 3);

        assertFalse(p.estaAgotado());
        assertFalse(p.tieneStockBajo());
        assertEquals("Disponible", p.estado());
        System.out.println("Stock: 10 | Mínimo: 3 | Estado: " + p.estado());
    }

    @Test
    @DisplayName("El valor total es precio por stock")
    void valorTotalEsPrecioPorStock() {
        Producto p = pieza(4, 2);
        p.setPrecio(new BigDecimal("250.00"));

        assertEquals(0, new BigDecimal("1000.00").compareTo(p.valorTotal()));
        System.out.println("Precio: S/ 250.00 | Stock: 4 | Valor total: S/ " + p.valorTotal());
    }
}
