# Herramientas de desarrollo: Linux y macOS

Estos dotfiles no fijan versiones de lenguajes ni instalan herramientas. Elige la versión que pide cada repo, empezando por su documentación, archivos de versión, CI y guías del equipo. Si no coinciden, consulta al equipo en lugar de cambiar el proyecto o imponer un default global. En una Mac corporativa, usa solo las herramientas, fuentes de instalación y cuentas autorizadas.

## Inventario por proyecto

| Stack | Dónde mirar primero | Qué validar una vez disponible |
| --- | --- | --- |
| **Node y pnpm** | En `package.json`, `engines` y `packageManager`; también `.nvmrc`, `.node-version`, `pnpm-lock.yaml`, `pnpm-workspace.yaml` y los pasos de CI. | `node --version` y `pnpm --version`. Usa el gestor del proyecto sin regenerar el lockfile. Confirma aparte el acceso a registros privados; no copies `.npmrc` personal. |
| **Go** | `go.mod` o `go.work`: directivas `go` y `toolchain`, si existen; compara con CI. Si hay `.golangci.yml`, revisa cómo configura lint y formato. | `go version` y, para Neovim, `gopls version`. Comprueba si el proyecto usa `goimports` o `golangci-lint`; `gofmt` viene con Go. No copies cachés ni configuración de módulos privados. |
| **Java y Maven** | `pom.xml`, `.mvn/`, archivos de versión del JDK y CI. Si existe `mvnw`, revisa la versión fijada por el wrapper antes de ejecutarlo. El JDK del proyecto y el requerido por JDT LS pueden ser distintos. | `java -version`, `mvn -version` si se usa Maven del sistema, y `command -v jdtls` para el flujo de Neovim. El wrapper puede descargar Maven; ejecútalo solo en un proyecto de confianza y con autorización. No copies `~/.m2/settings.xml` ni repositorios locales. |
| **Python y uv** | `pyproject.toml` (`requires-python`), `.python-version`, `uv.lock` y CI. | `python3 --version` y `uv --version` como inventario inicial; la versión de Python del sistema no tiene por qué ser la del proyecto. No importes `.venv` de Linux. Crear o sincronizar un entorno puede descargar Python o paquetes. |

En Linux, comprueba la distribución antes de elegir un método de instalación. En macOS comprueba la arquitectura y si hay Rosetta antes de usar binarios o compilar extensiones. En ambos, confirma el `PATH` en la terminal que usarás de verdad (incluido Kitty lanzado desde Finder) y dentro de Neovim si un LSP no aparece. No registres tokens, URLs privadas ni variables de cuenta en los dotfiles.

## Orden de prueba

1. Identifica un proyecto real o de ejemplo y anota los requisitos **sin instalar nada**; marca qué falta y qué requiere aprobación.
2. Una vez autorizadas, valida primero las versiones y luego el LSP o formateador que necesitas, usando archivos de prueba.
3. Antes de ejecutar wrappers, builds o comandos de sincronización de dependencias, confirma que la descarga y ejecución de código de terceros están permitidas. Si no lo están, conserva el inventario y deja la prueba pendiente.
