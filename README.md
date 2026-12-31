# Las llaves de papá

Juego de plataformas y sigilo hecho con Godot 4.8. Se juega en el navegador, en ordenador, móvil o tablet:
https://nandomunoz.github.io/babakey/

## Controles

| Acción | Teclado | Mando | Táctil |
|---|---|---|---|
| Moverse | ← → / A D | Stick o cruceta | Palanca izquierda |
| De puntillas | C | B | Empujar poco la palanca |
| Correr | Shift / X | X | Botón » |
| Saltar | Espacio | A | Botón ▲ |
| Agacharse | ↓ / S | Stick abajo | Palanca abajo |
| Coger / usar | E | Y | Botón ● |
| Habilidad | Q | RB | Botón ★ |
| Pausa | Esc | Start | Botón de pausa |

El juego cambia de modo según lo último que uses.

## Idioma por URL

`?lang=es`, `?lang=en` o `?lang=ar` fuerza el idioma al cargar, por encima del guardado y del del navegador. No se guarda.
Con otro valor se ignora y sale un aviso en la consola.

## Compilar la versión web

Con Godot 4.8 y sus plantillas de exportación web:

```sh
mkdir -p build/web && touch build/.gdignore
godot --headless --import
godot --headless --export-release Web build/web/index.html
cp web/head.js build/web/
```

`web/head.js` contiene la pantalla completa y los ajustes de rendimiento para navegadores lentos.
Al fusionar en `main`, GitHub Actions compila, prueba y publica en GitHub Pages.
