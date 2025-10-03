#!/usr/bin/env bash
cd "$(dirname "$0")"
jmeter -n -t jmeter_login_20tps_fixed3.jmx -l ../results/results.jtl -e -o ../results/html-report
echo
echo "Abre ../results/html-report/index.html"
