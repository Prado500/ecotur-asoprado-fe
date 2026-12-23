---
name: flutter-test-sanitizer

description: Estándares de las pruebas del cliente Flutter de Ecotur-ASOPRADO (ViewModels y widgets). Úsala al crear, cambiar o revisar cualquier archivo de test/, y como checklist al terminar una fase.
---

# Ecotur-ASOPRADO · Pruebas del cliente

> **Si te invoca `fase-ejecutor` con un plan aprobado:** aplica solo los estándares de abajo como checklist
> sobre las pruebas de la fase y no reescribas pruebas que ya los cumplen. Las pruebas las definió el plan.

## Estándares

1. **Dobles con la forma real.** Los dobles se generan con `@GenerateMocks([...])` de `mockito`; nunca una
   clase falsa escrita a mano que pueda quedarse atrás. Tras cambiar la firma de un servicio se regeneran
   (`dart run build_runner build`) y el archivo `*.mocks.dart` va en el mismo commit.
2. **Se dobla el borde, no el sujeto.** Se doblan los servicios (lo que sale del proceso). El ViewModel o la
   pantalla que se prueba es el real.
3. **Un ViewModel se prueba sin widgets.** Se construye con sus dobles, se llama al método y se afirma su
   estado público (`isLoading`, `errorMessage`, datos) y las llamadas al doble con sus argumentos
   (`verify(...).called(1)`).
4. **Por cada camino feliz, sus fallos.** Al menos: la API responde error (el ViewModel expone el mensaje y
   deja de cargar) y un borde (lista vacía, campo ausente, sesión vencida).
5. **Una pantalla, cuando lleva prueba (AGENTS §6), se prueba montada.** `pumpWidget` con `MaterialApp` y el
   tema real de la aplicación, sus servicios doblados, y afirmaciones sobre lo que el usuario puede hacer:
   tocar, escribir, ver cada estado.
6. **Buscar por `Key`, tipo o semántica.** `find.byKey(const Key('login_submit'))` antes que
   `find.text('INICIAR SESIÓN')`. Un texto se afirma solo cuando es el contrato (un mensaje de la API que la
   pantalla debe mostrar tal cual).
7. **Nada de esperas a ciegas.** `pump()` y `pumpAndSettle()` con intención; ningún `Future.delayed` real.
8. **Preparación sin duplicar.** Lo que se repite (montar la aplicación con el tema, fabricar un modelo de
   prueba) vive en un ayudante de `test/`, una vez.
9. **Nombres que dicen el caso.** `'shows the retry button when the catalog fails to load'`, no `'test 3'`.
10. **Cero teatro.** Una prueba que no puede fallar se borra: ni `expect(true, isTrue)`, ni "no lanza" como
    única afirmación.
