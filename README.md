# Ejecucion-en-GPU-con-NVIDIA
# Paralelismo de algoritmos para la propagación numérica de ondas

Programa `sgfdm2d`: simulación de la propagación de ondas elásticas en 2D con diferencias finitas en malla intercalada, paralelizado para CPU (OpenMP) y GPU NVIDIA (OpenACC).

## Archivos principales (carpeta `sgfd2d-main`)

| Archivo | Descripción |
|---|---|
| `sgfdm2d.cpp` | Versión GPU (OpenACC) |
| `sgfdm2d_cpu.cpp` | Versión CPU (OpenMP; secuencial con 1 hilo) |
| `main.cpp` | Programa principal, común a las dos versiones |
| `cmatrix.h`, `cvector.h`, `macros.h` | Clases de matrices y funciones auxiliares |
| `pruebas_pc.sh` | Script que mide el tiempo de todas las versiones |
| `resultados_pc/pc.csv` | Tiempos medidos en la laptop |

## Requisitos

- Linux (probado en Pop!_OS)
- `g++` con soporte OpenMP
- NVIDIA HPC SDK (`nvc++`, probado con la versión 26.9)
- GPU NVIDIA con su controlador (probado con RTX 4060 Laptop)

## 1. Descargar el código

```bash
git clone https://github.com/BrianToscano/Ejecuci-n-de-sgfdm2d-en-GPU-con-NVIDIA-HPC-SDK.git
cd Ejecuci-n-de-sgfdm2d-en-GPU-con-NVIDIA-HPC-SDK/sgfd2d-main
```

## 2. Verificar los compiladores y la GPU

```bash
which g++ nvc++
nproc
nvidia-smi --query-gpu=name,compute_cap --format=csv
```

Si `nvc++` no aparece, agrégalo al PATH:

```bash
export PATH=$(ls -d /opt/nvidia/hpc_sdk/Linux_x86_64/*/compilers/bin | tail -1):$PATH
```

`compute_cap` indica la arquitectura de la GPU: por ejemplo, `8.9` se escribe `cc89` al compilar.

## 3. Compilar

Versión CPU (secuencial y OpenMP):

```bash
g++ -O3 -fopenmp main.cpp sgfdm2d_cpu.cpp -o sgfdm2d_omp
```

Versión GPU (OpenACC):

```bash
nvc++ -O2 -acc -gpu=cc89,mem:managed -Minfo=accel main.cpp sgfdm2d.cpp -o sgfdm2d_gpu
```

- Cambia `cc89` por la arquitectura de tu GPU.
- Con versiones antiguas del HPC SDK (como la 22.11) usa `-gpu=cc89,managed`.
- La advertencia `variable "i" was declared but never referenced` de `cvector.h` es inofensiva.

## 4. Ejecutar

El programa recibe el tamaño de la malla (puntos por lado):

```bash
mkdir -p OUTPUT

# Secuencial
OMP_NUM_THREADS=1 ./sgfdm2d_omp 801 801

# OpenMP con 4 hilos
OMP_NUM_THREADS=4 ./sgfdm2d_omp 801 801

# GPU
./sgfdm2d_gpu 801 801
```

Al terminar imprime `End of time-stepping loop` y `Ellapsed time = ...` (tiempo en segundos). Los desplazamientos `ux` y `uz` se guardan cada 200 pasos en la carpeta `OUTPUT`.

## 5. Medir todas las versiones

```bash
chmod +x pruebas_pc.sh
./pruebas_pc.sh
cat resultados_pc/pc.csv
```

Ejecuta cada versión 3 veces con mallas de 401 a 1601 y guarda los tiempos en `resultados_pc/pc.csv`. Puede tardar de 2 a 3 horas. Para tiempos confiables, conecta la laptop a la corriente y no la uses mientras corre.

## Resultados de referencia (malla 801 × 801, mediana de 3 corridas)

| Versión | Tiempo | Speedup |
|---|---|---|
| Secuencial | 104.4 s | 1.0× |
| OpenMP 4 hilos | 32.1 s | 3.3× |
| GPU RTX 4060 (OpenACC) | 4.5 s | 23.3× |

## Problemas comunes

| Mensaje | Solución |
|---|---|
| `Permiso denegado` | `chmod +x sgfdm2d_gpu sgfdm2d_omp` |
| `nvc++: no se encontró la orden` | Agregar el HPC SDK al PATH (paso 2) |
| `-gpu=[no]managed option is deprecated` | Usar `-gpu=ccXX,mem:managed` |
| `undefined reference to omp_get_wtime` | Agregar `-fopenmp` al compilar |
| OpenMP con 8 o 16 hilos es más lento que con 4 | El procesador mezcla núcleos rápidos y lentos; usar 4 hilos |
