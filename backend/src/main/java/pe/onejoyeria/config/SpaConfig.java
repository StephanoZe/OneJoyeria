package pe.onejoyeria.config;

import java.io.IOException;

import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.Resource;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;
import org.springframework.web.servlet.resource.PathResourceResolver;

/**
 * Entrega el frontend Angular compilado (carpeta static) desde el mismo servidor que la API.
 *
 * Angular maneja sus propias rutas (/panel, /inventario, /reportes...). Si el usuario
 * recarga la página o abre un enlace directo, esa ruta no existe como archivo, así que
 * se responde con index.html y Angular muestra la pantalla correcta.
 * Las rutas /api/** no pasan por aquí: las atienden los controladores REST.
 */
@Configuration
public class SpaConfig implements WebMvcConfigurer {

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        registry.addResourceHandler("/**")
                .addResourceLocations("classpath:/static/")
                .resourceChain(true)
                .addResolver(new PathResourceResolver() {
                    @Override
                    protected Resource getResource(String ruta, Resource carpeta) throws IOException {
                        Resource archivo = carpeta.createRelative(ruta);
                        if (archivo.exists() && archivo.isReadable()) {
                            return archivo;
                        }
                        // Una ruta de la API que no existe debe dar 404, no la página
                        if (ruta.startsWith("api/") || ruta.contains(".")) {
                            return null;
                        }
                        Resource index = carpeta.createRelative("index.html");
                        return index.exists() ? index : null;
                    }
                });
    }
}
