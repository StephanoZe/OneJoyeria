package pe.onejoyeria.servicio;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;
import pe.onejoyeria.dto.MovimientoRequest;
import pe.onejoyeria.excepcion.ApiException;
import pe.onejoyeria.modelo.Categoria;
import pe.onejoyeria.modelo.MovimientoStock;
import pe.onejoyeria.modelo.Producto;
import pe.onejoyeria.repositorio.*;

import java.math.BigDecimal;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

/**
 * Pruebas unitarias del registro de movimientos (RN-06 y RN-07).
 * Los repositorios son simulados con Mockito: no se usa base de datos.
 */
@ExtendWith(MockitoExtension.class)
class InventarioServicioTest {

    @Mock private ProductoRepositorio productos;
    @Mock private CategoriaRepositorio categorias;
    @Mock private MaterialRepositorio materiales;
    @Mock private ProveedorRepositorio proveedores;
    @Mock private MovimientoRepositorio movimientos;

    @InjectMocks private InventarioServicio servicio;

    private Producto anillo;

    @BeforeEach
    void prepararPieza() {
        Categoria categoria = new Categoria();
        categoria.setNombre("Anillos");

        anillo = new Producto();
        anillo.setCodigo("JOY-001");
        anillo.setNombre("Alianza clásica");
        anillo.setCategoria(categoria);
        anillo.setPrecio(new BigDecimal("890.00"));
        anillo.setStockActual(5);
        anillo.setStockMinimo(2);
    }

    @Test
    @DisplayName("Una entrada suma unidades al stock y se registra el movimiento")
    void entradaSumaAlStock() {
        when(productos.findByCodigoAndActivoTrue("JOY-001")).thenReturn(Optional.of(anillo));
        when(movimientos.save(any(MovimientoStock.class))).thenAnswer(i -> i.getArgument(0));

        servicio.registrarMovimiento("JOY-001", new MovimientoRequest("Entrada", 3, "Admin", null));

        assertEquals(8, anillo.getStockActual());
        System.out.println("Entrada de 3 unidades | Stock antes: 5 | Stock después: " + anillo.getStockActual());
        verify(productos).save(anillo);

        ArgumentCaptor<MovimientoStock> captor = ArgumentCaptor.forClass(MovimientoStock.class);
        verify(movimientos).save(captor.capture());
        assertEquals(5, captor.getValue().getStockAnterior());
        assertEquals(8, captor.getValue().getStockNuevo());
        System.out.println("Movimiento guardado: Entrada, de " + captor.getValue().getStockAnterior()
                + " a " + captor.getValue().getStockNuevo() + " unidades");
    }

    @Test
    @DisplayName("Una salida resta unidades al stock")
    void salidaRestaAlStock() {
        when(productos.findByCodigoAndActivoTrue("JOY-001")).thenReturn(Optional.of(anillo));
        when(movimientos.save(any(MovimientoStock.class))).thenAnswer(i -> i.getArgument(0));

        servicio.registrarMovimiento("JOY-001", new MovimientoRequest("Salida", 2, "Admin", "Venta"));

        assertEquals(3, anillo.getStockActual());
        System.out.println("Salida de 2 unidades | Stock antes: 5 | Stock después: " + anillo.getStockActual());
    }

    @Test
    @DisplayName("RN-06: una salida mayor al stock se rechaza con 400 y no cambia nada")
    void salidaMayorAlStockSeRechaza() {
        when(productos.findByCodigoAndActivoTrue("JOY-001")).thenReturn(Optional.of(anillo));

        ApiException error = assertThrows(ApiException.class, () ->
                servicio.registrarMovimiento("JOY-001", new MovimientoRequest("Salida", 10, "Admin", null)));

        assertEquals(HttpStatus.BAD_REQUEST, error.getEstado());
        assertEquals(5, anillo.getStockActual());
        System.out.println("Salida de 10 unidades con stock 5 -> rechazada (" + error.getEstado().value() + ")");
        System.out.println("Mensaje: " + error.getMessage());
        System.out.println("Stock después: " + anillo.getStockActual() + " (no cambió)");
        verify(productos, never()).save(any());
        verify(movimientos, never()).save(any());
    }

    @Test
    @DisplayName("Una cantidad de 0 se rechaza con 400")
    void cantidadCeroSeRechaza() {
        ApiException error = assertThrows(ApiException.class, () ->
                servicio.registrarMovimiento("JOY-001", new MovimientoRequest("Entrada", 0, "Admin", null)));

        assertEquals(HttpStatus.BAD_REQUEST, error.getEstado());
        System.out.println("Cantidad 0 -> rechazada (" + error.getEstado().value() + ")");
        System.out.println("Mensaje: " + error.getMessage());
    }

    @Test
    @DisplayName("Una pieza que no existe da 404")
    void piezaInexistenteDa404() {
        when(productos.findByCodigoAndActivoTrue("JOY-999")).thenReturn(Optional.empty());

        ApiException error = assertThrows(ApiException.class, () ->
                servicio.registrarMovimiento("JOY-999", new MovimientoRequest("Entrada", 1, "Admin", null)));

        assertEquals(HttpStatus.NOT_FOUND, error.getEstado());
        System.out.println("Pieza JOY-999 -> no encontrada (" + error.getEstado().value() + ")");
        System.out.println("Mensaje: " + error.getMessage());
    }
}
