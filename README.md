# Procesador monociclo RISC-V RV32I

**Diseño, implementación y simulación en VHDL-2008**

Universidad Tecnológica de Pereira · Ingeniería de Sistemas y Computación · Arquitectura de Computadores · 2026-2

| Recurso | Acceso |
|---|---|
| Laboratorio interactivo y arquitectura técnica | [🚀 Abrir laboratorio](https://sebasamadorest.github.io/Monociclo/) |
| Código fuente del laboratorio | [index.html](docs/index.html) |
| Informe técnico final | [Informe RV32I (PDF)](informe/Informe_RV32I.pdf) |
| Código fuente del informe | [LaTeX](informe/LaTeX/) |
| Implementación del procesador | [monociclo.vhd](integracion/monociclo.vhd) |

## Descripción

Proyecto académico de un procesador monociclo de 32 bits basado en RV32I. Integra nueve entidades VHDL y lógica auxiliar de selección de operandos, extensión de cargas, captura de almacenamientos y escritura de retorno (write-back). La verificación utiliza GHDL, GTKWave y Python.

## Arquitectura

El PC direcciona la memoria de instrucciones; la CU decodifica la instrucción y controla la ruta de datos. RU entrega los operandos, IU genera los inmediatos, ALU realiza las operaciones y BU decide las bifurcaciones. DM gestiona los accesos a memoria y el selector de retorno dirige el resultado a RU. MuxPC selecciona el siguiente contador de programa.

[Consultar el diagrama técnico vectorial](informe/LaTeX/Imagenes/Informe/datapath_v6.pdf) o explorar sus conexiones en el laboratorio web.

| Entidad | Nombre completo | Función |
|---|---|---|
| [PC](componentes/PC/) | Contador de programa | Almacena la dirección de la instrucción actual |
| [MuxPC](componentes/MuxPC/) | Multiplexor del contador de programa | Selecciona la dirección de la siguiente instrucción |
| [IM](componentes/IM/) | Memoria de instrucciones | ROM de instrucciones de 1024 bytes |
| [RU](componentes/RU/) | Unidad de registros | Banco de 32 registros de 32 bits; x0 permanece en cero |
| [IU](componentes/IU/) | Unidad de inmediatos | Extrae y extiende los valores inmediatos |
| [ALU](componentes/ALU/) | Unidad aritmético-lógica | Realiza operaciones aritméticas y lógicas |
| [BU](componentes/BU/) | Unidad de saltos | Realiza comparaciones y determina si se debe efectuar un salto |
| [DM](componentes/DM/) | Memoria de datos | Almacena y recupera datos; capacidad de 256 bytes |
| [CU](componentes/CU/) | Unidad de control | Decodifica instrucciones y genera las señales de control |

La lógica auxiliar se encuentra en `integracion/monociclo.vhd`; no requiere entidades independientes. Las etapas de búsqueda, decodificación, ejecución, memoria y escritura describen el flujo dentro de un mismo ciclo, no un pipeline.

## Instrucciones verificadas

| Familia | Instrucciones | Total |
|---|---|---:|
| R | ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU | 10 |
| I | ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI, SLTIU | 9 |
| Load | LB, LH, LW, LBU, LHU | 5 |
| Store | SB, SH, SW | 3 |
| Branch | BEQ, BNE, BLT, BGE, BLTU, BGEU | 6 |
| U | LUI | 1 |
| J | JAL | 1 |
| **Total** | | **35** |

## Laboratorio web

El proyecto dispone de un laboratorio web autónomo con dos vistas sincronizadas: laboratorio interactivo y arquitectura técnica.

Sus principales funcionalidades son:

- Exploración interactiva de la arquitectura y sus conexiones.
- Selección de los tres programas de validación.
- Reproducción y análisis de los ciclos de ejecución.
- Inspección de componentes, señales, registros y memoria.
- Visualización de cronogramas reales obtenidos de archivos VCD.
- Consulta de la matriz de control y cobertura de instrucciones.
- Exploración del código VHDL y de la lógica auxiliar.
- Temas claro y oscuro.
- Modo de sustentación.

### 🌐 Acceso en línea

El laboratorio está disponible mediante GitHub Pages y puede utilizarse directamente desde el navegador, sin necesidad de instalar software adicional.

**[🚀 Acceder al laboratorio interactivo RV32I](https://sebasamadorest.github.io/Monociclo/)**

### Ejecución local

El archivo `docs/index.html` es autónomo y puede utilizarse sin conexión a Internet.

Para abrirlo en Ubuntu:

```bash
xdg-open docs/index.html
```

El laboratorio utiliza las trazas reales obtenidas durante las simulaciones en GHDL. Los estados reconstruidos y las rutas funcionales resaltadas facilitan la comprensión del funcionamiento del procesador, sin representar mediciones eléctricas.

Esta herramienta complementa las simulaciones originales y la documentación técnica del proyecto; no sustituye GHDL ni ejecuta programas nuevos.

## Resultados de validación

| Prueba | Resultado |
|---|---:|
| Componentes individuales | 9/9 |
| Casos de la CU | 36/36 |
| Programa propio | 14/14 ciclos |
| Programa oficial adaptado | 14/14 ciclos |
| Validación completa | 55/55 ciclos |
| Comprobaciones PC e instrucción | 166/166 |
| Verificación de trazas | 83/83 ciclos |
| Cobertura del subconjunto exigido | 35/35 instrucciones |

Las tres ejecuciones son independientes, con periodo de reloj de 50 ns. Los resultados corresponden a los casos ensayados y no constituyen certificación exhaustiva de toda la ISA RV32I ni validación física en FPGA.

| Programa | Ensamblador | Traza VCD | Registro |
|---|---|---|---|
| Propio | [ASM](integracion/programa.asm) | [VCD](simulaciones/vcd/monociclo_tb.vcd) | [Log](simulaciones/logs/monociclo.log) |
| Oficial adaptado | [ASM](integracion/oficial/programa.asm) | [VCD](simulaciones/vcd/monociclo_oficial_tb.vcd) | [Log](simulaciones/logs/monociclo_oficial.log) |
| Completo | [ASM](integracion/validacion_completa/programa.asm) | [VCD](simulaciones/vcd/monociclo_completo_tb.vcd) | [Log](simulaciones/logs/monociclo_completo.log) |

## Evidencias de simulación

![Cronograma del programa propio](simulaciones/capturas/monociclo_general.png)

- [Capturas de los nueve componentes](simulaciones/capturas/)
- [Cronogramas anotados](simulaciones/capturas/anotadas/)
- [Capturas de la validación completa](simulaciones/capturas/validacion_completa/)
- [Configuraciones GTKWave](simulaciones/configuraciones/)

## Reproducir las pruebas en Ubuntu

```bash
sudo apt update
sudo apt install ghdl gtkwave python3
```

Desde la raíz del repositorio:

```bash
chmod +x simular*.sh
./simular_componentes.sh && \
./simular_monociclo.sh && \
python3 verificar_datapath.py propio && \
./simular_monociclo_oficial.sh && \
python3 verificar_datapath.py oficial && \
./simular_monociclo_completo.sh
```

El último script ejecuta también `verificar_instrucciones.py`. Para comprobar las trazas incluidas sin recompilar VHDL:

```bash
python3 verificar_datapath.py propio
python3 verificar_datapath.py oficial
python3 verificar_instrucciones.py
```

Para inspeccionar cronogramas:

```bash
gtkwave simulaciones/vcd/monociclo_tb.vcd simulaciones/configuraciones/monociclo.gtkw
gtkwave simulaciones/vcd/monociclo_oficial_tb.vcd simulaciones/configuraciones/monociclo_oficial.gtkw
gtkwave simulaciones/vcd/monociclo_completo_tb.vcd simulaciones/configuraciones/completo_general.gtkw
```

Las configuraciones GTKWave pueden contener rutas locales originales; se proporciona explícitamente el VCD al abrirlas.

## Estructura del repositorio

```text
├── componentes/                 # Nueve entidades y testbenches
├── integracion/                 # Monociclo y programa propio
│   ├── oficial/                 # Programa docente adaptado
│   └── validacion_completa/      # Prueba de 35 instrucciones
├── simulaciones/
│   ├── capturas/
│   ├── configuraciones/
│   ├── logs/
│   └── vcd/
├── docs/index.html              # Laboratorio web autónomo
├── informe/
│   ├── Informe_RV32I.pdf
│   └── LaTeX/                   # Fuentes y figuras para Overleaf
├── tb_helpers_pkg.vhd
├── simular_componentes.sh
├── simular_monociclo.sh
├── simular_monociclo_oficial.sh
├── simular_monociclo_completo.sh
├── verificar_datapath.py
├── verificar_instrucciones.py
├── .gitignore
└── README.md
```

## Autores

- Juan Sebastián Amador Martínez
- Camilo Giraldo Montoya

**Docente:** Martha Ascencio Mendoza.

**Nota académica:** se utilizó inteligencia artificial como apoyo en la revisión de código, automatización, visualización y documentación. Los resultados se contrastaron con las evidencias de simulación y los verificadores del proyecto.
