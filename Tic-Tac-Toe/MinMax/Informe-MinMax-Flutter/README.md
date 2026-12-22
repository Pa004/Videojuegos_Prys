# Informe de Minimax en Flutter

[Abrir el informe PDF](Grupo8_Altamirano%20Cordero%20Dominguez%20Murillo_Tres%20en%20Raya%20MinMax%20Flutter.pdf). Tras recompilar, copiar `main.pdf` sobre ese archivo.

## Compilación

Requiere LuaLaTeX, Times New Roman y Consolas. El preámbulo utiliza las fuentes de `C:/Windows/Fonts/`.

Desde este directorio:

```powershell
lualatex -interaction=nonstopmode -halt-on-error main.tex
lualatex -interaction=nonstopmode -halt-on-error main.tex
```

También se puede ejecutar `latexmk`, que usa LuaLaTeX mediante `.latexmkrc`.

## Organización

- `main.tex`: documento principal con las secciones incluidas mediante `\input`.
- `preambulo.tex`: mismo formato que el informe MAUI, con un estilo de código adicional para Dart.
- `secciones/`: portada, desarrollo y referencias.
- `anexos/`: evidencias del juego en el emulador.
- `diagramas_mermaid/`: fuentes editables de los diagramas.
- `figuras/`: diagramas renderizados, logo y capturas del emulador.

Los diagramas se renderizan localmente con mermaid-cli:

```powershell
npx -y @mermaid-js/mermaid-cli@11 -i diagramas_mermaid/01_arquitectura.mmd -o figuras/diagramas_mermaid/01_arquitectura.png -s 3 -b white
```

Autores (Grupo 8): Xavier Altamirano, Martín Cordero, Gabriel Murillo y Pablo Domínguez; se editan en `secciones/00_portada.tex`.
La aplicación documentada está en `../Flutter_Mobile`; las capturas del anexo provienen de `../Flutter_Mobile/evidencias_emulador/`.
