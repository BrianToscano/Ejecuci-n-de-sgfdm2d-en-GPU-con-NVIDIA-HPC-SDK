#!/bin/bash
mkdir -p resultados_pc/logs OUTPUT
CSV=resultados_pc/pc.csv
echo "tecnologia,hilos,malla,repeticion,NT,tiempo_s,fecha" > $CSV
for n in 401 801 1201 1601; do
  for t in 1 4 8 16; do
    for r in 1 2 3; do
      export OMP_NUM_THREADS=$t
      LOG=resultados_pc/logs/cpu_n${n}_t${t}_r${r}.out
      ./sgfdm2d_omp $n $n > $LOG 2>&1
      NT=$(grep -o "NT = [0-9]*" $LOG | awk '{print $3}')
      T=$(grep "Ellapsed time" $LOG | awk '{print $4}')
      if [ $t -eq 1 ]; then TEC=secuencial; else TEC=openmp; fi
      echo "$TEC,$t,$n,$r,$NT,$T,$(date +%F)" >> $CSV
    done
  done
  for r in 1 2 3; do
    LOG=resultados_pc/logs/gpu_n${n}_r${r}.out
    ./sgfdm2d_gpu $n $n > $LOG 2>&1
    NT=$(grep -o "NT = [0-9]*" $LOG | awk '{print $3}')
    T=$(grep "Ellapsed time" $LOG | awk '{print $4}')
    echo "openacc,1,$n,$r,$NT,$T,$(date +%F)" >> $CSV
  done
done
