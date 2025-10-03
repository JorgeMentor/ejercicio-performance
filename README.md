README — Ejercicio Performance (NTT DATA)
================================================

Objetivo
--------
Ejecutar una prueba de carga del endpoint de login de FakeStore API:
POST https://fakestoreapi.com/auth/login, parametrizando usuarios desde un CSV
y sosteniendo 20 TPS durante 120 segundos.

Versiones utilizadas (recomendadas)
-----------------------------------
- SO: Windows 10/11
- Java JDK: 17 (cualquier Java 11+ funciona)
- Apache JMeter: 5.6.3
- Navegador (opcional para verificación manual): Chrome
- curl (opcional): incluido en Windows 10/11

Estructura de carpetas
----------------------
Ejercicio Performance/
├─ jmeter/
│  └─ jmeter_login_20tps.jmx      ← plan de prueba
├─ users.csv                       ← datos de entrada
├─ results/
│  ├─ results.jtl                  ← resultados crudos
│  └─ html-report/                 ← dashboard HTML (tras generarlo)
└─ README.txt / conclusiones.txt

Archivo CSV (datos de entrada)
------------------------------
Guardar como UTF-8. Primera línea es el encabezado:
user,passwd
donero,ewedon
kevinyan,kev02937@
johnd,m38rmF$
derek,jklg*_56
mor_2314,83r5^_

Configuración del plan (resumen)
--------------------------------
1) CSV Data Set Config
   - Filename: ../users.csv  (o ruta absoluta)
   - Variable Names:  (vacío; usa el encabezado del CSV)
   - Delimiter: ,
   - Recycle on EOF: True
   - Stop thread on EOF: False
   - Sharing mode: All threads

2) HTTP Header Manager
   - Content-Type = application/json

3) HTTP Request Defaults
   - Protocol: https
   - Server Name or IP: fakestoreapi.com

4) Sampler: POST /auth/login
   - Method: POST
   - Path: /auth/login
   - Body Data (raw):
     {"username":"${user}","password":"${passwd}"}

5) Response Assertion
   - Field to test: Response Code
   - Pattern Matching Rules: Matches
   - Patterns: ^20(0|1)$

6) Constant Throughput Timer
   - Target throughput (samples/min): 1200   (equivale a 20 req/s)
   - Calculate throughput based on: All active threads

7) Thread Group
   - Number of Threads (users): 60
   - Ramp-up period (seconds): 10
   - Loop Count: Infinite (marcado)
   - Specify Thread lifetime: marcado
     - Duration (seconds): 120
     - Startup delay (seconds): 1 (opcional)
   - Same user on each iteration: marcado

8) Resultados
   - Agregar Simple Data Writer
   - Filename: .\results\results.jtl
   - Deshabilitar View Results Tree antes de la corrida final (clic derecho → Disable).

Ejecución en modo gráfico (GUI)
-------------------------------
1) Abrir JMeter (bin\jmeter.bat) y cargar jmeter\jmeter_login_20tps.jmx.
2) Verificar que el CSV apunte a users.csv y que el Constant Throughput Timer esté habilitado.
3) Hacer una prueba corta (5–10 s) con View Results Tree habilitado para ver respuestas 201 con token.
4) Deshabilitar View Results Tree.
5) Ejecutar la corrida final (120 s). Se generará results\results.jtl.

Generar dashboard HTML (CLI)
----------------------------
jmeter -g "RUTA\results\results.jtl" -o "RUTA\results\html-report"
Abrir "RUTA\results\html-report\index.html" en el navegador.

Ejecución 100% por línea de comando (sin GUI)
---------------------------------------------
jmeter -n -t "RUTA\jmeter\jmeter_login_20tps.jmx" -l "RUTA\results\results.jtl"
jmeter -g "RUTA\results\results.jtl" -o "RUTA\results\html-report"

Solución de problemas
---------------------
- Throughput < 20 TPS: verificar que el Constant Throughput Timer esté habilitado (All active threads) y
  que View Results Tree esté deshabilitado en la corrida final.
- CSV no leído: si el sampler muestra ${user} literal, corregir la ruta del CSV o el delimitador.
- results.jtl ya existe: elegir Overwrite existing file cuando JMeter lo solicite.
- APDEX bajo en el dashboard: no afecta los criterios del ejercicio; por defecto T=500 ms.
